import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:permission_handler/permission_handler.dart' hide ServiceStatus;
import 'package:property/core/constants/app_colors.dart';
import 'package:property/data/api_client.dart';

class LocationService extends GetxService with WidgetsBindingObserver {
  static const String _offlineQueueKey = 'offline_gps_queue';
  static const String _batteryOptRequestedKey = 'battery_opt_requested';
  static const int _maxQueueSize = 2000;
  static const int _maxBatchSize = 100;
  static const double _maxAccuracyMeters = 80.0;

  final ApiClient api = Get.find<ApiClient>();
  final storage = const FlutterSecureStorage();
  final GetStorage _box = GetStorage();

  final isActive = false.obs;
  final totalKm = 0.0.obs;
  final perKmRate = 3.0.obs;
  final conveyanceAmount = 0.0.obs;
  final lastPosition = Rxn<Position>();
  Timer? _fallbackTimer;
  StreamSubscription<Position>? _positionStreamSub;
  StreamSubscription<ServiceStatus>? _serviceStatusSub;
  DateTime? _lastStreamEventTime;
  bool _isFlushing = false;

  // ---- "Location Required" dialog state ----
  bool _gpsDialogVisible = false;
  bool _gpsCheckInProgress = false;
  Timer? _gpsPollTimer;
  final _isRechecking = false.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);

    _serviceStatusSub = Geolocator.getServiceStatusStream().listen((
      ServiceStatus status,
    ) {
      if (status == ServiceStatus.enabled) {
        _onGpsEnabled();
      } else {
        _handleLocationDisabled();
      }
    });

    // Flush any queued offline points and auto-start tracking if logged in
    unawaited(flushOfflineQueue());
    ensureAutoTrackingStarted(silent: true);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _serviceStatusSub?.cancel();
    _gpsPollTimer?.cancel();
    _stopSyncTimer();
    super.onClose();
  }

  /// When the user comes back from the Settings screen, re-check GPS right away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _recheckGps();
      unawaited(flushOfflineQueue());
    }
  }

  /// Automatically starts or resumes today's date-wise KM tracking whenever app is active after login
  Future<void> ensureAutoTrackingStarted({bool silent = true}) async {
    try {
      String? token = await storage.read(key: 'token');
      if (token == null || token.isEmpty) return;
      if (isActive.value && _positionStreamSub != null) return;

      await startActivity(silent: silent);
    } catch (e) {
      debugPrint('Auto tracking start check failed: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // GPS ON / OFF handling
  // ---------------------------------------------------------------------------

  Future<bool> _isGpsOn() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      return false;
    }
  }

  Future<void> _recheckGps() async {
    final on = await _isGpsOn();
    if (on) {
      // Only act if we were actually showing the GPS-off dialog, so that an
      // activity the user ended manually is NOT restarted on every app resume.
      if (_gpsDialogVisible) _onGpsEnabled();
    } else if (isActive.value) {
      _handleLocationDisabled();
    }
  }

  void _onGpsEnabled() {
    _closeGpsDialog();
    // Resume tracking automatically once GPS is back
    ensureAutoTrackingStarted(silent: true);
  }

  Future<void> _handleLocationDisabled() async {
    if (_gpsDialogVisible || _gpsCheckInProgress) return;
    _gpsCheckInProgress = true;
    try {
      // Debounce: some devices briefly report "disabled" during start-up or
      // while switching providers. Confirm before alarming the user.
      await Future.delayed(const Duration(milliseconds: 1200));
      if (await _isGpsOn()) return;

      // Only bother logged-in users
      final token = await storage.read(key: 'token');
      if (token == null || token.isEmpty) return;

      if (_gpsDialogVisible) return;
      _showGpsDialog();
    } finally {
      _gpsCheckInProgress = false;
    }
  }

  void _showGpsDialog() {
    _gpsDialogVisible = true;
    HapticFeedback.heavyImpact();
    _sendLocationOffAlert();

    // Poll every 2s so the dialog closes itself as soon as GPS is ON,
    // even if the OS doesn't fire the service-status stream.
    _gpsPollTimer?.cancel();
    _gpsPollTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (await _isGpsOn()) _onGpsEnabled();
    });

    Get.dialog(
      PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_off_rounded,
                    size: 40,
                    color: Colors.red.shade600,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Location is Turned Off',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your daily KM tracking is active. Please turn on GPS so your travel and attendance are recorded correctly.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Geolocator.openLocationSettings(),
                    icon: const Icon(Icons.my_location_rounded, size: 20),
                    label: const Text(
                      'Turn On Location',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => TextButton(
                    onPressed: _isRechecking.value
                        ? null
                        : () async {
                            _isRechecking.value = true;
                            final on = await _isGpsOn();
                            _isRechecking.value = false;
                            if (on) {
                              _onGpsEnabled();
                            } else {
                              Get.snackbar(
                                'Still Off',
                                'GPS is still disabled. Please turn it on.',
                                backgroundColor: Colors.red.shade700,
                                colorText: Colors.white,
                                snackPosition: SnackPosition.BOTTOM,
                              );
                            }
                          },
                    child: _isRechecking.value
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            "I've turned it on",
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    ).whenComplete(() {
      // Dialog is gone (closed by us or otherwise) – reset state
      _gpsDialogVisible = false;
      _gpsPollTimer?.cancel();
      _gpsPollTimer = null;
    });
  }

  void _closeGpsDialog() {
    _gpsPollTimer?.cancel();
    _gpsPollTimer = null;
    if (!_gpsDialogVisible) return;
    _gpsDialogVisible = false;
    // Close only our dialog; never pop a regular page.
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }

  void _sendLocationOffAlert() async {
    try {
      await api.reportLocationOff();
    } catch (e) {
      debugPrint('Error reporting location off: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Activity (daily KM) tracking
  // ---------------------------------------------------------------------------

  Future<void> startActivity({bool silent = false}) async {
    // Check if location service is enabled
    bool isServiceEnabled = await _isGpsOn();
    if (!isServiceEnabled) {
      if (!silent) {
        Get.snackbar(
          'Location Disabled',
          'Please enable GPS/Location in settings to start activity',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      _handleLocationDisabled();
      return;
    }

    // Check permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!silent) {
          Get.snackbar(
            'Permission Denied',
            'Please grant location permission to start activity',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!silent) {
        Get.snackbar(
          'Permission Denied Permanently',
          'Please allow location access in App Settings.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await Geolocator.openAppSettings();
      }
      return;
    }

    // Request Android background tracking permissions before starting activity
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _ensureAndroidBackgroundPermissions(silent: silent);
    }

    try {
      final response = await api.startActivity();
      if (response.statusCode == 200) {
        final respData = response.data['data'] ?? {};
        final serverKm =
            double.tryParse(
              (respData['today_km'] ?? respData['activity']?['total_km'] ?? '0')
                  .toString(),
            ) ??
            0.0;
        final serverRate =
            double.tryParse((respData['per_km_rate'] ?? '3').toString()) ?? 3.0;

        totalKm.value = serverKm;
        perKmRate.value = serverRate;
        conveyanceAmount.value = serverKm * serverRate;
        lastPosition.value = null;
        isActive.value = true;
        _startSyncTimer();
        if (!silent) {
          Get.snackbar(
            'Daily KM Tracking Active',
            'Your travel distance is being saved date-wise',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    } catch (e) {
      if (!silent) {
        Get.snackbar('Error', 'Failed to start activity: $e');
      }
    }
  }

  Future<void> endActivity() async {
    try {
      final response = await api.endActivity();
      if (response.statusCode == 200) {
        isActive.value = false;
        _stopSyncTimer();
        _closeGpsDialog();
        Get.snackbar('Activity Ended', 'Session closed successfully');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to end activity');
    }
  }

  Future<void> _ensureAndroidBackgroundPermissions({
    required bool silent,
  }) async {
    try {
      final notifStatus = await Permission.notification.status;
      if (notifStatus.isDenied) {
        await Permission.notification.request();
      }
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }

    try {
      final bgStatus = await Permission.locationAlways.status;
      if (!bgStatus.isGranted) {
        await Permission.locationAlways.request();
      }
    } catch (e) {
      debugPrint('Background location permission request failed: $e');
    }

    if (!silent) {
      try {
        final alreadyAsked = _box.read<bool>(_batteryOptRequestedKey) ?? false;
        if (!alreadyAsked) {
          final batteryStatus =
              await Permission.ignoreBatteryOptimizations.status;
          await _box.write(_batteryOptRequestedKey, true);
          if (!batteryStatus.isGranted) {
            await Permission.ignoreBatteryOptimizations.request();
          }
        }
      } catch (e) {
        debugPrint('Battery optimization prompt failed: $e');
      }
    }
  }

  LocationSettings _buildLocationSettings() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
        intervalDuration: const Duration(seconds: 5),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'Prime Tech Live Tracking',
          notificationText: 'Recording daily travel KM in background',
          notificationChannelName: 'Live Location Tracking',
          notificationIcon: AndroidResource(
            name: 'launcher_icon',
            defType: 'mipmap',
          ),
          enableWakeLock: true,
          setOngoing: true,
        ),
      );
    }

    return const LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 5,
    );
  }

  void _startSyncTimer() {
    _stopSyncTimer();

    // Flush any remaining points saved from a previous session
    unawaited(flushOfflineQueue());

    // Request an initial fix immediately
    unawaited(_syncNow());

    // Single source of truth: foreground location stream
    try {
      _positionStreamSub = Geolocator.getPositionStream(
        locationSettings: _buildLocationSettings(),
      ).listen(
        (Position pos) {
          if (!isActive.value) return;
          _lastStreamEventTime = DateTime.now();
          unawaited(_handlePosition(pos));
        },
        onError: (e) {
          debugPrint('Position stream error: $e');
        },
      );
    } catch (e) {
      debugPrint('Position stream subscription error: $e');
    }

    // 30s fallback timer: poll only if no stream event arrived in the last 25s,
    // otherwise flush any pending offline queue.
    _fallbackTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      if (!isActive.value) return;
      final lastEvent = _lastStreamEventTime;
      final isStreamStale = lastEvent == null ||
          DateTime.now().difference(lastEvent).inSeconds >= 25;
      if (isStreamStale) {
        await _syncNow();
      } else {
        await flushOfflineQueue();
      }
    });
  }

  void _stopSyncTimer() {
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    _positionStreamSub?.cancel();
    _positionStreamSub = null;
    _lastStreamEventTime = null;
  }

  List<Map<String, dynamic>> _readQueue() {
    final raw = _box.read<List>(_offlineQueueKey);
    if (raw == null) return [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> _writeQueue(List<Map<String, dynamic>> queue) async {
    await _box.write(_offlineQueueKey, queue);
  }

  Future<void> _enqueuePoint(Position pos) async {
    final point = <String, dynamic>{
      'lat': pos.latitude,
      'long': pos.longitude,
      'accuracy': pos.accuracy,
      'recorded_at': pos.timestamp.toUtc().toIso8601String(),
    };
    final queue = _readQueue();
    queue.add(point);
    if (queue.length > _maxQueueSize) {
      queue.removeRange(0, queue.length - _maxQueueSize);
    }
    await _writeQueue(queue);
  }

  Future<void> _handlePosition(Position pos) async {
    if (pos.accuracy > _maxAccuracyMeters) {
      debugPrint('Skipping inaccurate GPS fix: ${pos.accuracy}m');
      return;
    }
    lastPosition.value = pos;
    await _enqueuePoint(pos);
    await flushOfflineQueue();
  }

  void _applySyncResponseData(dynamic rawData) {
    if (rawData is! Map) return;
    final d = rawData;
    if (d['total_km'] != null) {
      totalKm.value =
          double.tryParse(d['total_km'].toString()) ?? totalKm.value;
    }
    if (d['per_km_rate'] != null) {
      perKmRate.value =
          double.tryParse(d['per_km_rate'].toString()) ?? perKmRate.value;
    }
    if (d['conveyance_amount'] != null) {
      conveyanceAmount.value =
          double.tryParse(d['conveyance_amount'].toString()) ??
          (totalKm.value * perKmRate.value);
    } else {
      conveyanceAmount.value = totalKm.value * perKmRate.value;
    }
  }

  String _pointKey(Map<String, dynamic> p) =>
      '${p['recorded_at']}|${p['lat']}|${p['long']}';

  Future<void> flushOfflineQueue() async {
    if (_isFlushing) return;
    _isFlushing = true;
    try {
      final token = await storage.read(key: 'token');
      if (token == null || token.isEmpty) return;

      while (true) {
        final snapshot = _readQueue();
        if (snapshot.isEmpty) break;

        final batchEnd = snapshot.length < _maxBatchSize
            ? snapshot.length
            : _maxBatchSize;
        final batch = snapshot.sublist(0, batchEnd);

        final response = batch.length == 1
            ? await api.syncLocation(
                (batch.first['lat'] as num).toDouble(),
                (batch.first['long'] as num).toDouble(),
                accuracy: (batch.first['accuracy'] as num?)?.toDouble(),
                recordedAt: batch.first['recorded_at']?.toString(),
              )
            : await api.syncLocationsBatch(batch);

        if (response.statusCode == 200 &&
            response.data is Map &&
            response.data['is_success'] == true) {
          _applySyncResponseData(response.data['data']);

          // Re-read storage so any points added while the request was in
          // flight are preserved.
          final latest = _readQueue();
          int removeCount = 0;
          while (removeCount < latest.length &&
              removeCount < batch.length &&
              _pointKey(latest[removeCount]) == _pointKey(batch[removeCount])) {
            removeCount++;
          }
          if (removeCount > 0) {
            latest.removeRange(0, removeCount);
          } else {
            final syncedKeys = batch.map(_pointKey).toSet();
            latest.removeWhere((p) => syncedKeys.contains(_pointKey(p)));
          }
          await _writeQueue(latest);
        } else {
          break;
        }
      }
    } catch (e) {
      debugPrint('Offline GPS queue flush failed: $e');
    } finally {
      _isFlushing = false;
    }
  }

  Future<void> _syncNow() async {
    try {
      if (!await _isGpsOn()) {
        _handleLocationDisabled();
        return;
      }
      // GPS is ON – make sure no stale dialog is left on screen
      if (_gpsDialogVisible) _closeGpsDialog();

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          timeLimit: Duration(seconds: 12),
        ),
      );

      await _handlePosition(position);
    } catch (e) {
      debugPrint('Location sync failed: $e');
      await flushOfflineQueue();
    }
  }
}

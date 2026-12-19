import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:property/core/constants/app_colors.dart';
import 'package:property/data/api_client.dart';

class LocationService extends GetxService with WidgetsBindingObserver {
  final ApiClient api = Get.find<ApiClient>();
  final storage = const FlutterSecureStorage();

  final isActive = false.obs;
  final totalKm = 0.0.obs;
  final perKmRate = 3.0.obs;
  final conveyanceAmount = 0.0.obs;
  final lastPosition = Rxn<Position>();
  Timer? _timer;
  StreamSubscription<Position>? _positionStreamSub;
  StreamSubscription<ServiceStatus>? _serviceStatusSub;
  DateTime? _lastApiSyncTime;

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

    // Auto-start tracking if employee is already logged in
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
    }
  }

  /// Automatically starts or resumes today's date-wise KM tracking whenever app is active after login
  Future<void> ensureAutoTrackingStarted({bool silent = true}) async {
    try {
      String? token = await storage.read(key: 'token');
      if (token == null || token.isEmpty) return;
      if (isActive.value && _timer != null && _timer!.isActive) return;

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

  void _startSyncTimer() {
    _stopSyncTimer();
    // Request location once immediately
    _syncNow();

    // Real-time stream listener (triggers every 5 meters)
    try {
      _positionStreamSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.bestForNavigation,
              distanceFilter: 5,
            ),
          ).listen(
            (Position pos) {
              if (!isActive.value) return;
              lastPosition.value = pos;
              final now = DateTime.now();
              if (_lastApiSyncTime == null ||
                  now.difference(_lastApiSyncTime!).inSeconds >= 3) {
                _lastApiSyncTime = now;
                _pushCoordinatesToServer(pos.latitude, pos.longitude);
              }
            },
            onError: (e) {
              debugPrint('Position stream error: $e');
            },
          );
    } catch (e) {
      debugPrint('Position stream subscription error: $e');
    }

    // Periodic heartbeat every 5 seconds even if stationary
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      if (isActive.value) {
        await _syncNow();
      }
    });
  }

  void _stopSyncTimer() {
    _timer?.cancel();
    _timer = null;
    _positionStreamSub?.cancel();
    _positionStreamSub = null;
  }

  Future<void> _pushCoordinatesToServer(double lat, double lng) async {
    try {
      final response = await api.syncLocation(lat, lng);
      if (response.statusCode == 200 && response.data['is_success'] == true) {
        final d = response.data['data'] ?? {};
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
    } catch (e) {
      debugPrint('Coordinate push failed: $e');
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

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
        ),
      );

      lastPosition.value = position;
      _lastApiSyncTime = DateTime.now();
      await _pushCoordinatesToServer(position.latitude, position.longitude);
    } catch (e) {
      debugPrint('Location sync failed: $e');
    }
  }
}

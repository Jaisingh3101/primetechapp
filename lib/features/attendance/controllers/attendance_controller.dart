import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:property/data/api_client.dart';
import 'package:property/core/services/location_service.dart';
import 'package:property/core/utils/time_utils.dart';

class AttendanceController extends GetxController {
  final ApiClient api = Get.find<ApiClient>();

  final isLoading = false.obs;
  final isActionLoading = false.obs;

  final todayAttendance = Rxn<Map<String, dynamic>>();
  final activeBreak = Rxn<Map<String, dynamic>>();
  final attendanceHistory = <Map<String, dynamic>>[].obs;

  final currentTime = DateTime.now().obs;
  Timer? _clockTimer;

  bool get isClockedIn =>
      todayAttendance.value != null &&
      todayAttendance.value!['clock_in'] != null;
  bool get isClockedOut =>
      todayAttendance.value != null &&
      todayAttendance.value!['clock_out'] != null;
  bool get isOnBreak => activeBreak.value != null;

  String get clockInTime => TimeUtils.formatTime(
    todayAttendance.value?['date'],
    todayAttendance.value?['clock_in'],
  );
  String get clockOutTime => TimeUtils.formatTime(
    todayAttendance.value?['date'],
    todayAttendance.value?['clock_out'],
  );
  String get kmTravelled =>
      todayAttendance.value?['km_travelled']?.toString() ?? '0.00';

  /// Live worked duration since punch-in (stops at punch-out).
  String get workedDuration {
    final start = TimeUtils.serverDateTime(
      todayAttendance.value?['date'],
      todayAttendance.value?['clock_in'],
    );
    if (start == null) return '0m';
    final end =
        TimeUtils.serverDateTime(
          todayAttendance.value?['date'],
          todayAttendance.value?['clock_out'],
        ) ??
        currentTime.value;
    return TimeUtils.formatDuration(end.difference(start));
  }

  @override
  void onInit() {
    super.onInit();
    _startClockTimer();
    loadAll();
  }

  @override
  void onClose() {
    _clockTimer?.cancel();
    super.onClose();
  }

  void _startClockTimer() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      currentTime.value = DateTime.now();
    });
  }

  Future<void> loadAll() async {
    isLoading.value = true;
    try {
      await Future.wait([fetchTodayState(), fetchHistory()]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchTodayState() async {
    try {
      final response = await api.getTodayAttendance();
      if (response.statusCode == 200 && response.data['is_success'] == true) {
        final data = response.data['data'];
        todayAttendance.value = data['attendance'] != null
            ? Map<String, dynamic>.from(data['attendance'])
            : null;
        activeBreak.value = data['active_break'] != null
            ? Map<String, dynamic>.from(data['active_break'])
            : null;
      }
    } catch (e) {
      debugPrint('Error fetching today attendance: $e');
    }
  }

  Future<void> fetchHistory() async {
    try {
      final response = await api.getAttendanceHistory();
      if (response.statusCode == 200 && response.data['is_success'] == true) {
        final List list = response.data['data']['attendance'] ?? [];
        attendanceHistory.assignAll(
          list.map((item) => Map<String, dynamic>.from(item)).toList(),
        );
      }
    } catch (e) {
      debugPrint('Error fetching attendance history: $e');
    }
  }

  Future<Position?> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar(
        'Location Disabled',
        'Please turn on GPS/Location in settings.',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      await Geolocator.openLocationSettings();
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar(
          'Permission Denied',
          'Location permission is required for attendance.',
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar(
        'Permission Denied Permanently',
        'Please allow location access in App Settings.',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      await Geolocator.openAppSettings();
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<void> clockIn() async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      final position = await _determinePosition();
      if (position == null) return;

      final response = await api.clockIn(
        lat: position.latitude,
        long: position.longitude,
      );

      if (response.statusCode == 200 && response.data['is_success'] == true) {
        Get.snackbar(
          'Clock In Successful',
          'Attendance recorded at ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
        await fetchTodayState();
        await fetchHistory();
        final locService = Get.isRegistered<LocationService>()
            ? Get.find<LocationService>()
            : Get.put(LocationService(), permanent: true);
        await locService.ensureAutoTrackingStarted(silent: false);
      } else {
        Get.snackbar(
          'Clock In Failed',
          response.data['message'] ?? 'Could not clock in.',
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Clock in request failed: $e',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> clockOut() async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      if (Get.isRegistered<LocationService>()) {
        await Get.find<LocationService>().flushOfflineQueue();
      }
      final position = await _determinePosition();
      final response = await api.clockOut(
        lat: position?.latitude,
        long: position?.longitude,
      );

      if (response.statusCode == 200 && response.data['is_success'] == true) {
        Get.snackbar(
          'Clock Out Successful',
          'Shift completed for today.',
          backgroundColor: Colors.blue.shade700,
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
        await fetchTodayState();
        await fetchHistory();
      } else {
        Get.snackbar(
          'Clock Out Failed',
          response.data['message'] ?? 'Could not clock out.',
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Clock out request failed: $e',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> startBreak(String breakType) async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      final response = await api.startBreak(breakType: breakType);
      if (response.statusCode == 200 && response.data['is_success'] == true) {
        Get.snackbar(
          'Break Started',
          '$breakType started.',
          backgroundColor: Colors.orange.shade800,
          colorText: Colors.white,
        );
        await fetchTodayState();
      } else {
        Get.snackbar(
          'Failed',
          response.data['message'] ?? 'Could not start break.',
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to start break: $e',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> endBreak() async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      final response = await api.endBreak();
      if (response.statusCode == 200 && response.data['is_success'] == true) {
        Get.snackbar(
          'Break Ended',
          'Welcome back to work!',
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
        await fetchTodayState();
      } else {
        Get.snackbar(
          'Failed',
          response.data['message'] ?? 'Could not end break.',
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to end break: $e',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isActionLoading.value = false;
    }
  }
}

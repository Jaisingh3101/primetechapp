import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:property/core/services/location_service.dart';
import 'package:property/data/api_client.dart';

class TrackingController extends GetxController {
  final ApiClient api = Get.find<ApiClient>();
  late LocationService locationService;

  final isLoading = false.obs;
  final trackingHistory = <Map<String, dynamic>>[].obs;
  final petrolRate = 3.0.obs; // Dynamic Rate per KM from backend settings
  final monthTotalKm = 0.0.obs;
  final monthTotalConveyance = 0.0.obs;

  double get currentKm => locationService.totalKm.value;
  bool get isTrackingActive => locationService.isActive.value;

  String get estimatedReimbursement =>
      (currentKm * petrolRate.value).toStringAsFixed(2);

  @override
  void onInit() {
    super.onInit();
    locationService = Get.isRegistered<LocationService>()
        ? Get.find<LocationService>()
        : Get.put(LocationService(), permanent: true);
    locationService.ensureAutoTrackingStarted(silent: true);
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    isLoading.value = true;
    try {
      final response = await api.getTrackingReport();
      if (response.statusCode == 200 && response.data['is_success'] == true) {
        final data = response.data['data'] ?? {};
        final List list = data['activities'] ?? [];
        trackingHistory.assignAll(
          list.map((item) => Map<String, dynamic>.from(item)).toList(),
        );
        if (data['per_km_rate'] != null) {
          final rate = double.tryParse(data['per_km_rate'].toString()) ?? 3.0;
          petrolRate.value = rate;
          locationService.perKmRate.value = rate;
        }
        if (data['today_km'] != null) {
          final tKm = double.tryParse(data['today_km'].toString()) ?? 0.0;
          if (tKm > locationService.totalKm.value) {
            locationService.totalKm.value = tKm;
          }
        }
        if (data['month_km'] != null) {
          monthTotalKm.value = double.tryParse(data['month_km'].toString()) ?? 0.0;
        }
        if (data['month_conveyance'] != null) {
          monthTotalConveyance.value = double.tryParse(data['month_conveyance'].toString()) ?? 0.0;
        }
      }
    } catch (e) {
      debugPrint('Error fetching tracking report: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> startTracking({String? sessionName}) async {
    await locationService.startActivity();
    await fetchHistory();
  }

  Future<void> stopTracking() async {
    await locationService.endActivity();
    await fetchHistory();
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/api_client.dart';

class BoundaryData {
  final TextEditingController asPerSite = TextEditingController();
  final TextEditingController length = TextEditingController();
  final Rx<File?> photo = Rx<File?>(null);
}

class ReportController extends GetxController {
  final ApiClient api = Get.find<ApiClient>();
  
  final historyList = <dynamic>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    isLoading.value = true;
    try {
      final response = await api.getHistory();
      if (response.statusCode == 200) {
        historyList.assignAll(response.data['data']['history']);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED': return '0xFF4CAF50';
      case 'VERIFIED': return '0xFF00C853';
      case 'SURVEYED': return '0xFF2196F3';
      case 'PENDING': return '0xFFFF9800';
      default: return '0xFF9E9E9E';
    }
  }
}

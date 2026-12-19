import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:property/data/api_client.dart';

class SalaryController extends GetxController {
  final ApiClient api = Get.find<ApiClient>();

  final isLoading = false.obs;
  final downloadingPayslipId = RxnInt();
  final salarySlips = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchSalarySlips();
  }

  Future<void> fetchSalarySlips() async {
    isLoading.value = true;
    try {
      final response = await api.getSalary();
      if (response.statusCode == 200 && response.data['is_success'] == true) {
        final List list = response.data['data']['salary_slips'] ?? [];
        salarySlips.assignAll(
          list.map((item) => Map<String, dynamic>.from(item)).toList(),
        );
      }
    } catch (e) {
      debugPrint('Error fetching salary slips: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> downloadAndOpenPayslip(Map<String, dynamic> payslip) async {
    final int id = payslip['id'] ?? 0;
    final String? relativePath = payslip['file_path'];

    if (relativePath == null || relativePath.isEmpty) {
      Get.snackbar(
        'PDF Unavailable',
        'Payslip PDF file is not attached yet.',
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
      );
      return;
    }

    downloadingPayslipId.value = id;
    try {
      final downloadUrl = relativePath.startsWith('http')
          ? relativePath
          : 'https://primetechservice.in/storage/$relativePath';

      final dir = await getTemporaryDirectory();
      final filename = relativePath.split('/').last;
      final savePath = '${dir.path}/$filename';

      final file = File(savePath);
      if (!await file.exists()) {
        final dio = Dio();
        await dio.download(downloadUrl, savePath);
      }

      await OpenFilex.open(savePath);
    } catch (e) {
      Get.snackbar(
        'Download Failed',
        'Could not download payslip PDF: $e',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      downloadingPayslipId.value = null;
    }
  }
}

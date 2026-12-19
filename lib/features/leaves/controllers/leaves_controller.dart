import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:property/data/api_client.dart';

class LeavesController extends GetxController {
  final ApiClient api = Get.find<ApiClient>();

  final isLoading = false.obs;
  final isSubmitting = false.obs;

  final leaveTypes = <Map<String, dynamic>>[].obs;
  final leaveApplications = <Map<String, dynamic>>[].obs;

  final selectedLeaveType = Rxn<Map<String, dynamic>>();
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  final reasonController = TextEditingController();

  int get calculatedDays {
    if (startDate.value == null || endDate.value == null) return 0;
    if (endDate.value!.isBefore(startDate.value!)) return 0;
    return endDate.value!.difference(startDate.value!).inDays + 1;
  }

  @override
  void onInit() {
    super.onInit();
    loadLeaveData();
  }

  @override
  void onClose() {
    reasonController.dispose();
    super.onClose();
  }

  Future<void> loadLeaveData() async {
    isLoading.value = true;
    try {
      await Future.wait([
        fetchLeaveTypes(),
        fetchLeaveApplications(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchLeaveTypes() async {
    try {
      final response = await api.getLeaveTypes();
      if (response.statusCode == 200 && response.data['is_success'] == true) {
        final List list = response.data['data']['leave_types'] ?? [];
        leaveTypes.assignAll(
          list.map((item) => Map<String, dynamic>.from(item)).toList(),
        );
        if (leaveTypes.isNotEmpty && selectedLeaveType.value == null) {
          selectedLeaveType.value = leaveTypes.first;
        }
      }
    } catch (e) {
      debugPrint('Error fetching leave types: $e');
    }
  }

  Future<void> fetchLeaveApplications() async {
    try {
      final response = await api.getLeaveApplications();
      if (response.statusCode == 200 && response.data['is_success'] == true) {
        final List list = response.data['data']['leave_applications'] ?? [];
        leaveApplications.assignAll(
          list.map((item) => Map<String, dynamic>.from(item)).toList(),
        );
      }
    } catch (e) {
      debugPrint('Error fetching leave applications: $e');
    }
  }

  void resetForm() {
    startDate.value = null;
    endDate.value = null;
    reasonController.clear();
    if (leaveTypes.isNotEmpty) {
      selectedLeaveType.value = leaveTypes.first;
    }
  }

  Future<bool> submitLeave() async {
    if (selectedLeaveType.value == null) {
      Get.snackbar('Validation Error', 'Please select a leave category.',
          backgroundColor: Colors.red.shade700, colorText: Colors.white);
      return false;
    }

    if (startDate.value == null || endDate.value == null) {
      Get.snackbar('Validation Error', 'Please choose start and end dates.',
          backgroundColor: Colors.red.shade700, colorText: Colors.white);
      return false;
    }

    if (endDate.value!.isBefore(startDate.value!)) {
      Get.snackbar('Validation Error', 'End date cannot be before start date.',
          backgroundColor: Colors.red.shade700, colorText: Colors.white);
      return false;
    }

    if (reasonController.text.trim().isEmpty) {
      Get.snackbar('Validation Error', 'Please specify a reason for leave.',
          backgroundColor: Colors.red.shade700, colorText: Colors.white);
      return false;
    }

    isSubmitting.value = true;
    try {
      final startStr = DateFormat('yyyy-MM-dd').format(startDate.value!);
      final endStr = DateFormat('yyyy-MM-dd').format(endDate.value!);
      final leaveTypeId = selectedLeaveType.value!['id'];

      final response = await api.submitLeaveApplication(
        leaveTypeId: leaveTypeId,
        startDate: startStr,
        endDate: endStr,
        reason: reasonController.text.trim(),
      );

      if (response.statusCode == 200 && response.data['is_success'] == true) {
        Get.snackbar(
          'Leave Submitted',
          'Your leave application has been submitted for approval.',
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
        resetForm();
        await fetchLeaveApplications();
        return true;
      } else {
        Get.snackbar(
          'Submission Failed',
          response.data['message'] ?? 'Could not submit leave.',
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to submit leave: $e',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}

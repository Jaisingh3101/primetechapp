import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:property/data/api_client.dart';
import 'package:property/core/services/location_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ProfileController extends GetxController {
  static const String _storageBase = 'https://primetechservice.in/storage';

  // User Data (filled from /profile API — no static values)
  final name = ''.obs;
  final email = ''.obs;
  final phone = ''.obs;
  final avatarUrl = ''.obs;

  final qualification = ''.obs;
  final regNo = ''.obs; // employee_id
  final userType = ''.obs; // designation
  final department = ''.obs;
  final employmentType = ''.obs;
  final dateOfJoining = ''.obs;
  final address = ''.obs;

  final organization = ''.obs; // branch name
  final officeAddress = ''.obs;
  final officePhone = ''.obs;

  String get initials {
    final parts = name.value.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  String _str(dynamic v) => v == null ? '' : v.toString();

  int _int(dynamic v) => v is int ? v : int.tryParse(_str(v)) ?? 0;

  String _join(List<dynamic> parts) =>
      parts.map(_str).where((s) => s.trim().isNotEmpty).join(', ');

  // App Settings
  final isNotificationsEnabled = true.obs;
  final isDarkMode = false.obs;

  // Statistics
  final totalReports = 0.obs;
  final pendingReports = 0.obs;
  final completedReports = 0.obs;

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    isLoading.value = true;
    try {
      final response = await Get.find<ApiClient>().getProfile();
      if (response.statusCode == 200) {
        final data = response.data['data'] ?? {};
        final user = data['user'] ?? {};
        name.value = _str(user['name']);
        email.value = _str(user['email']);

        final avatar = _str(user['avatar']);
        if (avatar.isEmpty) {
          avatarUrl.value = '';
        } else if (avatar.startsWith('http')) {
          avatarUrl.value = avatar;
        } else if (avatar.contains('/')) {
          avatarUrl.value = '$_storageBase/$avatar';
        } else {
          avatarUrl.value = '$_storageBase/uploads/users-avatar/$avatar';
        }

        final emp = data['employee'];
        if (emp != null) {
          phone.value = _str(emp['phone']);
          regNo.value = _str(emp['employee_id']);
          userType.value = _str(emp['designation']?['name']);
          if (userType.value.isEmpty) userType.value = _str(user['type']);
          department.value = _str(emp['department']?['name']);
          employmentType.value = _str(emp['employment_type']);
          dateOfJoining.value = _str(emp['date_of_joining']);
          address.value = _join([
            emp['address_line_1'],
            emp['city'],
            emp['state'],
            emp['postal_code'],
          ]);

          final branch = emp['branch'];
          if (branch != null) {
            organization.value = _str(branch['name']);
            officeAddress.value = _join([
              branch['address'],
              branch['city'],
              branch['state'],
              branch['zip_code'],
            ]);
            officePhone.value = _str(branch['phone']);
          }
        } else {
          userType.value = _str(user['type']);
        }

        final stats = data['stats'];
        if (stats != null) {
          totalReports.value = _int(stats['total']);
          pendingReports.value = _int(stats['pending']);
          completedReports.value = _int(stats['completed']);
        }
      }
    } catch (e) {
      print('Error fetching profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void toggleNotifications(bool value) {
    isNotificationsEnabled.value = value;
  }

  void toggleDarkMode(bool value) {
    isDarkMode.value = value;
  }

  void updatePersonalDetails(String newName, String newEmail, String newPhone) {
    name.value = newName;
    email.value = newEmail;
    phone.value = newPhone;
    Get.snackbar('Success', 'Personal details updated', backgroundColor: Colors.green, colorText: Colors.white);
  }

  void updateProfessionalDetails(String newQual, String newReg, String newType) {
    qualification.value = newQual;
    regNo.value = newReg;
    userType.value = newType;
    Get.snackbar('Success', 'Professional details updated', backgroundColor: Colors.green, colorText: Colors.white);
  }

  void updateOrgDetails(String newOrg, String newAddress, String newOfficePhone) {
    organization.value = newOrg;
    officeAddress.value = newAddress;
    officePhone.value = newOfficePhone;
    Get.snackbar('Success', 'Organization details updated', backgroundColor: Colors.green, colorText: Colors.white);
  }

  void logout() {
    Get.defaultDialog(
      title: 'Logout',
      middleText: 'Are you sure you want to logout?',
      textConfirm: 'Yes',
      textCancel: 'No',
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xFF8B1E1E),
      onConfirm: () async {
        try {
          if (Get.isRegistered<LocationService>()) {
            await Get.find<LocationService>().endActivity();
          }
        } catch (_) {}
        const storage = FlutterSecureStorage();
        await storage.delete(key: 'token');
        await storage.delete(key: 'user_id');
        Get.offAllNamed('/login');
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_pages.dart';
import '../controllers/profile_controller.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.put(ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.fetchProfile,
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            _buildHeader(controller),
            _buildStatistics(controller),
            _buildInfoCard(controller),
            _buildProfileMenu(context, controller),
            const SizedBox(height: 30),
            _buildLogoutButton(controller),
            const SizedBox(height: 50),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildInfoCard(ProfileController controller) {
    return Obx(() {
      String v(String s) => s.trim().isEmpty ? '-' : s;
      final rows = <MapEntry<IconData, MapEntry<String, String>>>[
        MapEntry(Icons.email_outlined, MapEntry('Email', v(controller.email.value))),
        MapEntry(Icons.phone_outlined, MapEntry('Phone', v(controller.phone.value))),
        MapEntry(Icons.apartment_outlined, MapEntry('Department', v(controller.department.value))),
        MapEntry(Icons.work_outline, MapEntry('Employment', v(controller.employmentType.value))),
        MapEntry(Icons.event_outlined, MapEntry('Joined On', v(controller.dateOfJoining.value))),
        MapEntry(Icons.business_outlined, MapEntry('Branch', v(controller.organization.value))),
        MapEntry(Icons.home_outlined, MapEntry('Address', v(controller.address.value))),
      ];
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: rows
              .map((r) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(r.key, size: 18, color: AppColors.primary),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 90,
                          child: Text(r.value.key,
                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ),
                        Expanded(
                          child: Text(r.value.value,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87)),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      );
    });
  }

  Widget _buildHeader(ProfileController controller) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.only(top: 60, bottom: 30, left: 24, right: 24),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Obx(() {
                  final url = controller.avatarUrl.value;
                  final fallback = Center(
                    child: Text(
                      controller.initials,
                      style: const TextStyle(
                          fontSize: 34, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  );
                  return CircleAvatar(
                    radius: 50,
                    backgroundColor: const Color(0xFFE5E7EB),
                    child: ClipOval(
                      child: SizedBox(
                        width: 100,
                        height: 100,
                        child: url.isEmpty
                            ? fallback
                            : Image.network(url,
                                fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback),
                      ),
                    ),
                  );
                }),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, size: 18, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() => Text(
                controller.name.value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              )),
          const SizedBox(height: 4),
          Obx(() => Text(
                controller.userType.value,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              )),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Obx(() => Text(
                  'Emp ID: ${controller.regNo.value.isEmpty ? '-' : controller.regNo.value}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(ProfileController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Obx(() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard('Reports', controller.totalReports.value.toString(), Icons.article_outlined),
          _buildStatCard('Pending', controller.pendingReports.value.toString(), Icons.pending_actions),
          _buildStatCard('Completed', controller.completedReports.value.toString(), Icons.assignment_turned_in),
        ],
      )),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      width: Get.width * 0.28,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileMenu(BuildContext context, ProfileController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 12),
            child: Text(
              'Profile Settings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
          ),
          _buildMenuItem(
            icon: Icons.person_outline,
            title: 'Personal Details',
            subtitle: 'Name, Email, Mobile Number',
            onTap: () => _showEditPersonalDialog(context, controller),
          ),
          _buildMenuItem(
            icon: Icons.school_outlined,
            title: 'Professional Details',
            subtitle: 'Qualification, Designation, Reg No',
            onTap: () => _showEditProfessionalDialog(context, controller),
          ),
          _buildMenuItem(
            icon: Icons.business_outlined,
            title: 'Organization Details',
            subtitle: 'Company Name, Address, Contact',
            onTap: () => _showEditOrgDialog(context, controller),
          ),
          const SizedBox(height: 10),
          _buildMenuItem(
            icon: Icons.calendar_today_outlined,
            title: 'My Attendance',
            subtitle: 'Check punch in/out & 30 days presence',
            onTap: () => Get.toNamed(Routes.attendance),
          ),
          _buildMenuItem(
            icon: Icons.map_outlined,
            title: 'Travel Log',
            subtitle: 'Real-time GPS & daily KM tracking report',
            onTap: () => Get.toNamed(Routes.travelLog),
          ),
          _buildMenuItem(
            icon: Icons.time_to_leave_outlined,
            title: 'Leave Management',
            subtitle: 'Apply for leaves & track approval status',
            onTap: () => Get.toNamed(Routes.leaves),
          ),
          _buildMenuItem(
            icon: Icons.payments_outlined,
            title: 'Salary Slips',
            subtitle: 'Download monthly payslips & view breakdown',
            onTap: () => Get.toNamed(Routes.salarySlips),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 12),
            child: Text(
              'Application Settings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
          ),
          _buildSwitchMenuItem(
            icon: Icons.notifications_none,
            title: 'Push Notifications',
            value: controller.isNotificationsEnabled,
            onChanged: controller.toggleNotifications,
          ),
          _buildMenuItem(
            icon: Icons.help_outline,
            title: 'Support & Help',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                )
              : null,
          trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildSwitchMenuItem({
    required IconData icon,
    required String title,
    required RxBool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          trailing: Obx(() => Switch(
                value: value.value,
                onChanged: onChanged,
                activeThumbColor: AppColors.primary,
                activeTrackColor: AppColors.primary.withValues(alpha: 0.3),
              )),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(ProfileController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton.icon(
        onPressed: () => controller.logout(),
        icon: const Icon(Icons.logout),
        label: const Text(
          'Logout Account',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.red,
          minimumSize: const Size(double.infinity, 54),
          side: const BorderSide(color: Colors.red, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }

  // --- Edit Dialogs ---

  void _showEditPersonalDialog(BuildContext context, ProfileController controller) {
    final nameCtrl = TextEditingController(text: controller.name.value);
    final emailCtrl = TextEditingController(text: controller.email.value);
    final phoneCtrl = TextEditingController(text: controller.phone.value);

    Get.bottomSheet(
      _buildEditSheet(
        title: 'Edit Personal Details',
        children: [
          _buildTextField('Full Name', nameCtrl),
          const SizedBox(height: 16),
          _buildTextField('Email Address', emailCtrl),
          const SizedBox(height: 16),
          _buildTextField('Phone Number', phoneCtrl),
          const SizedBox(height: 24),
          _buildSaveButton(() {
            controller.updatePersonalDetails(nameCtrl.text, emailCtrl.text, phoneCtrl.text);
            Get.back();
          }),
        ],
      ),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
    );
  }

  void _showEditProfessionalDialog(BuildContext context, ProfileController controller) {
    final qualCtrl = TextEditingController(text: controller.qualification.value);
    final regCtrl = TextEditingController(text: controller.regNo.value);
    final typeCtrl = TextEditingController(text: controller.userType.value);

    Get.bottomSheet(
      _buildEditSheet(
        title: 'Edit Professional Details',
        children: [
          _buildTextField('Qualification', qualCtrl),
          const SizedBox(height: 16),
          _buildTextField('Registration No.', regCtrl),
          const SizedBox(height: 16),
          _buildTextField('User Type / Designation', typeCtrl),
          const SizedBox(height: 24),
          _buildSaveButton(() {
            controller.updateProfessionalDetails(qualCtrl.text, regCtrl.text, typeCtrl.text);
            Get.back();
          }),
        ],
      ),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
    );
  }

  void _showEditOrgDialog(BuildContext context, ProfileController controller) {
    final orgCtrl = TextEditingController(text: controller.organization.value);
    final addressCtrl = TextEditingController(text: controller.officeAddress.value);
    final phoneCtrl = TextEditingController(text: controller.officePhone.value);

    Get.bottomSheet(
      _buildEditSheet(
        title: 'Edit Organization Details',
        children: [
          _buildTextField('Company Name', orgCtrl),
          const SizedBox(height: 16),
          _buildTextField('Office Address', addressCtrl, maxLines: 3),
          const SizedBox(height: 16),
          _buildTextField('Office Contact', phoneCtrl),
          const SizedBox(height: 24),
          _buildSaveButton(() {
            controller.updateOrgDetails(orgCtrl.text, addressCtrl.text, phoneCtrl.text);
            Get.back();
          }),
        ],
      ),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
    );
  }

  Widget _buildEditSheet({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 24),
          ...children,
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 0,
      ),
      child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }
}

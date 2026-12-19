import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../attendance/screens/attendance_screen.dart';
import '../controllers/dashboard_controller.dart';
import 'home_tab.dart';
import 'report_tab.dart';
import 'services_tab.dart';
import 'profile_tab.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize DashboardController
    final DashboardController controller = Get.put(DashboardController());

    final List<Widget> pages = [
      const HomeTab(),
      const AttendanceScreen(),
      const ReportTab(),
      const ServicesTab(), // Placeholder for Estimator
      const ProfileTab(), // Placeholder for Books
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() => pages[controller.selectedIndex.value]),
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: controller.selectedIndex.value,
            onTap: controller.changeTabIndex,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.white,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.secondary,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.domain_outlined),
                activeIcon: Icon(Icons.domain),
                label: 'Site Visit',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.fingerprint_outlined),
                activeIcon: Icon(Icons.fingerprint_rounded),
                label: 'Attendance',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.description_outlined),
                activeIcon: Icon(Icons.description),
                label: 'Report',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calculate_outlined),
                activeIcon: Icon(Icons.calculate),
                label: 'Estimator',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:get/get.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/inspection/screens/new_inspection_screen.dart';
import '../../features/inspection/screens/inspection_preview_screen.dart';
import '../../features/dashboard/screens/land_tool_screen.dart';
import '../../features/dashboard/controllers/land_tool_controller.dart';
import '../../features/attendance/screens/attendance_screen.dart';
import '../../features/attendance/controllers/attendance_controller.dart';
import '../../features/tracking/screens/tracking_screen.dart';
import '../../features/tracking/controllers/tracking_controller.dart';
import '../../features/leaves/screens/leaves_screen.dart';
import '../../features/leaves/controllers/leaves_controller.dart';
import '../../features/salary/screens/salary_screen.dart';
import '../../features/salary/controllers/salary_controller.dart';

part 'app_routes.dart';

class AppPages {
  static const initial = Routes.splash;

  static final routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.dashboard,
      page: () => const DashboardScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.newInspection,
      page: () => const NewInspectionScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.inspectionPreview,
      page: () => const InspectionPreviewScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.landTool,
      page: () => const LandToolScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LandToolController>(() => LandToolController());
      }),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: Routes.attendance,
      page: () => const AttendanceScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AttendanceController>(() => AttendanceController());
      }),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: Routes.travelLog,
      page: () => const TrackingScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<TrackingController>(() => TrackingController());
      }),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: Routes.leaves,
      page: () => const LeavesScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LeavesController>(() => LeavesController());
      }),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: Routes.salarySlips,
      page: () => const SalaryScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SalaryController>(() => SalaryController());
      }),
      transition: Transition.cupertino,
    ),
  ];
}

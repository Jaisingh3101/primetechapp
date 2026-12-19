import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_pages.dart';
import '../../inspection/screens/assigned_leads_screen.dart';
import '../../../core/services/location_service.dart';
import '../../attendance/controllers/attendance_controller.dart';
import '../controllers/profile_controller.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with SingleTickerProviderStateMixin {
  late AnimationController _annimationController;
  final locationService = Get.isRegistered<LocationService>()
      ? Get.find<LocationService>()
      : Get.put(LocationService(), permanent: true);
  late ProfileController profileController;
  late AttendanceController attendanceController;

  @override
  void initState() {
    super.initState();
    profileController = Get.put(ProfileController());
    attendanceController = Get.isRegistered<AttendanceController>()
        ? Get.find<AttendanceController>()
        : Get.put(AttendanceController());
    locationService.ensureAutoTrackingStarted(silent: true);
    _annimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _annimationController.forward();
  }

  @override
  void dispose() {
    _annimationController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedItem(Widget child, int index, {bool slideUp = false}) {
    final delay = index * 0.15;
    final start = delay;
    final end = (delay + 0.5).clamp(0.0, 1.0);

    return AnimatedBuilder(
      animation: _annimationController,
      builder: (context, child) {
        final animationValue = CurvedAnimation(
          parent: _annimationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ).value;

        return Opacity(
          opacity: animationValue,
          child: Transform.translate(
            offset: slideUp
                ? Offset(0, 50 * (1 - animationValue))
                : Offset(50 * (1 - animationValue), 0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await Future.wait([
              profileController.fetchProfile(),
              attendanceController.loadAll(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 24.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAnimatedItem(_buildHeader(context), 0, slideUp: true),
                const SizedBox(height: 20),
                _buildAnimatedItem(
                  _buildTodayAttendanceCard(context),
                  1,
                  slideUp: true,
                ),
                const SizedBox(height: 24),
                _buildAnimatedItem(_buildStatsRow(), 2, slideUp: true),
                const SizedBox(height: 24),
                _buildAnimatedItem(_buildNewInspectionCard(), 3, slideUp: true),
                const SizedBox(height: 24),
                _buildAnimatedItem(_buildHrmShortcuts(), 4, slideUp: true),
                const SizedBox(height: 32),
                _buildAnimatedItem(
                  _buildRecentInspectionsHeader(),
                  5,
                  slideUp: true,
                ),
                const SizedBox(height: 24),
                _buildAnimatedItem(
                  _buildEmptyRecentInspections(),
                  6,
                  slideUp: true,
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(
                    () => Text(
                      profileController.name.value.isEmpty
                          ? 'Welcome Back'
                          : 'Welcome Back, ${profileController.name.value}',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Let's complete your inspections today.",
                    style: TextStyle(color: AppColors.secondary, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Obx(() {
              final initialsWidget = Center(
                child: Text(
                  profileController.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
              return Container(
                width: 52,
                height: 52,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
                child: profileController.avatarUrl.value.isEmpty
                    ? initialsWidget
                    : Image.network(
                        profileController.avatarUrl.value,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => initialsWidget,
                      ),
              );
            }),
          ],
        ),
        const SizedBox(height: 20),
        Obx(
          () => InkWell(
            onTap: () => Get.toNamed(Routes.travelLog),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: locationService.isActive.value
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: locationService.isActive.value
                      ? Colors.green
                      : Colors.orange,
                  width: 0.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    locationService.isActive.value
                        ? Icons.play_circle_fill
                        : Icons.pause_circle_filled,
                    color: locationService.isActive.value
                        ? Colors.green
                        : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          locationService.isActive.value
                              ? 'Activity is Active'
                              : 'Activity is Paused',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: locationService.isActive.value
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                        if (locationService.isActive.value)
                          Text(
                            '${locationService.totalKm.value.toStringAsFixed(2)} KM Travelled',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.withValues(alpha: 0.8),
                            ),
                          ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => locationService.isActive.value
                        ? locationService.endActivity()
                        : locationService.startActivity(),
                    style: TextButton.styleFrom(
                      backgroundColor: locationService.isActive.value
                          ? Colors.red
                          : Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      locationService.isActive.value ? 'End' : 'Start',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTodayAttendanceCard(BuildContext context) {
    return Obx(() {
      Color statusColor;
      String statusText;
      IconData statusIcon;

      if (attendanceController.isClockedOut) {
        statusColor = Colors.blue.shade700;
        statusText = 'Shift Finished';
        statusIcon = Icons.task_alt;
      } else if (attendanceController.isOnBreak) {
        statusColor = Colors.orange.shade800;
        statusText =
            'On ${attendanceController.activeBreak.value?['break_type'] ?? 'Break'}';
        statusIcon = Icons.coffee_rounded;
      } else if (attendanceController.isClockedIn) {
        statusColor = Colors.green.shade700;
        statusText = 'Clocked In';
        statusIcon = Icons.radio_button_checked;
      } else {
        statusColor = Colors.grey.shade600;
        statusText = 'Not Clocked In';
        statusIcon = Icons.schedule;
      }

      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: attendanceController.isClockedIn
                ? Colors.green.shade200
                : Colors.grey.shade200,
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 16,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top row: Title + Status Pill + View More
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.fingerprint_rounded,
                          size: 20,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Today\'s Attendance',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.text,
                              ),
                            ),
                            Text(
                              DateFormat(
                                'dd MMMM, EEEE',
                              ).format(attendanceController.currentTime.value),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => Get.toNamed(Routes.attendance),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 12, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Middle: Punch times summary
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Punch In',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          attendanceController.clockInTime,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: attendanceController.isClockedIn
                                ? Colors.green.shade800
                                : AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 28, color: Colors.grey.shade300),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Punch Out',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          attendanceController.clockOutTime,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: attendanceController.isClockedOut
                                ? Colors.blue.shade800
                                : AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 28, color: Colors.grey.shade300),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Travel KM',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${attendanceController.kmTravelled} KM',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (attendanceController.isClockedIn) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.timer_outlined, size: 14, color: statusColor),
                  const SizedBox(width: 5),
                  Text(
                    attendanceController.isClockedOut
                        ? 'Total worked: ${attendanceController.workedDuration}'
                        : 'Working for ${attendanceController.workedDuration}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),

            // Bottom Action Button: Direct 1-Tap Action from Dashboard!
            if (attendanceController.isActionLoading.value)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              )
            else if (!attendanceController.isClockedIn)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => attendanceController.clockIn(),
                  icon: const Icon(Icons.fingerprint_rounded, size: 20),
                  label: const Text(
                    'Punch In Now',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              )
            else if (!attendanceController.isClockedOut)
              Row(
                children: [
                  Expanded(
                    child: attendanceController.isOnBreak
                        ? ElevatedButton.icon(
                            onPressed: () => attendanceController.endBreak(),
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 18,
                            ),
                            label: const Text(
                              'Resume',
                              style: TextStyle(fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          )
                        : OutlinedButton.icon(
                            onPressed: () => Get.toNamed(Routes.attendance),
                            icon: const Icon(Icons.coffee_rounded, size: 18),
                            label: const Text(
                              'Break',
                              style: TextStyle(fontSize: 13),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.orange.shade900,
                              side: BorderSide(color: Colors.orange.shade400),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => attendanceController.clockOut(),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text(
                        'Clock Out',
                        style: TextStyle(fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Colors.blue.shade700,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Shift Completed for Today',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
    });
  }

  Widget _buildStatsRow() {
    return Obx(
      () => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStatCard(
            title: 'Total',
            count: profileController.totalReports.value.toString(),
            icon: Icons.list_alt_rounded,
            iconColor: const Color(0xFF4A90E2),
            bgColor: const Color(0xFFE3F2FD),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            title: 'Pending',
            count: profileController.pendingReports.value.toString(),
            icon: Icons.pending_actions_rounded,
            iconColor: const Color(0xFFF5A623),
            bgColor: const Color(0xFFFFF8E1),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            title: 'Completed',
            count: profileController.completedReports.value.toString(),
            icon: Icons.check_circle_outline,
            iconColor: const Color(0xFF7ED321),
            bgColor: const Color(0xFFF1F8E9),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              count,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewInspectionCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withAlpha(200)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3), // 0.3 opacity
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative background shapes
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1), // 0.1 opacity
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1), // 0.1 opacity
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Main Content
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(
                      alpha: 0.2,
                    ), // 0.2 opacity
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_home_work_rounded,
                    size: 40,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Start New Site Inspection',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Tap below to start capturing property\ninspection details with ease.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.white.withValues(
                      alpha: 0.8,
                    ), // 0.8 opacity
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton.icon(
                  onPressed: () {
                    Get.to(() => const AssignedLeadsScreen());
                  },
                  icon: const Icon(Icons.add_circle, size: 22),
                  label: const Text(
                    'New Inspection',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.primary,
                    elevation: 5,
                    shadowColor: Colors.black.withValues(alpha: 0.2),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHrmShortcuts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Employee Services',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildShortcutTile(
                title: 'Attendance',
                subtitle: 'Clock In / Out',
                icon: Icons.fingerprint_rounded,
                iconColor: Colors.green.shade700,
                bgColor: Colors.green.shade50,
                onTap: () => Get.toNamed(Routes.attendance),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildShortcutTile(
                title: 'Travel Log',
                subtitle: 'KM Tracker',
                icon: Icons.map_outlined,
                iconColor: Colors.blue.shade700,
                bgColor: Colors.blue.shade50,
                onTap: () => Get.toNamed(Routes.travelLog),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildShortcutTile(
                title: 'Leaves',
                subtitle: 'Apply & Status',
                icon: Icons.time_to_leave_outlined,
                iconColor: Colors.orange.shade800,
                bgColor: Colors.orange.shade50,
                onTap: () => Get.toNamed(Routes.leaves),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildShortcutTile(
                title: 'Salary Slips',
                subtitle: 'Payslips & PDF',
                icon: Icons.receipt_long_outlined,
                iconColor: Colors.purple.shade700,
                bgColor: Colors.purple.shade50,
                onTap: () => Get.toNamed(Routes.salarySlips),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildShortcutTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentInspectionsHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1), // 0.1 opacity
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.history_edu_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent Site\nInspections',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your latest inspections at a glance',
                  style: TextStyle(fontSize: 12, color: AppColors.secondary),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.1),
              ),
            ),
            child: Obx(() {
              return Text(
                '${profileController.totalReports.value} Total',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyRecentInspections() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.2),
                  AppColors.primary.withValues(alpha: 0.02),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.folder_open_rounded,
                size: 44,
                color: AppColors.primary.withValues(alpha: 0.8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No Inspections Yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first inspection to\nget started.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.secondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:property/core/constants/app_colors.dart';
import '../controllers/salary_controller.dart';

class SalaryScreen extends StatelessWidget {
  const SalaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SalaryController());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Salary Slips',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh',
            onPressed: () => controller.fetchSalarySlips(),
          ),
        ],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.salarySlips.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => controller.fetchSalarySlips(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Monthly Payslips',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    Obx(() => Text(
                          '${controller.salarySlips.length} Statements',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondary,
                          ),
                        )),
                  ],
                ),
                const SizedBox(height: 14),
                _buildPayslipsList(controller),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPayslipsList(SalaryController controller) {
    return Obx(() {
      if (controller.salarySlips.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(32),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            children: [
              Icon(Icons.receipt_long_outlined, size: 40, color: Colors.grey),
              SizedBox(height: 8),
              Text(
                'No salary slips generated yet.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.salarySlips.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final payslip = controller.salarySlips[index];
          return _buildPayslipCard(context, payslip, controller);
        },
      );
    });
  }

  Widget _buildPayslipCard(
      BuildContext context, Map<String, dynamic> payslip, SalaryController controller) {
    final payslipNo = payslip['payslip_number']?.toString() ?? 'PAYSLIP';
    final payPeriodStart = payslip['pay_period_start']?.toString() ?? '';
    final payDate = payslip['pay_date']?.toString() ?? '';
    final entry = payslip['payroll_entry'] is Map ? Map<String, dynamic>.from(payslip['payroll_entry']) : {};

    DateTime? startDate;
    try {
      startDate = DateTime.parse(payPeriodStart);
    } catch (_) {}

    final monthTitle = startDate != null
        ? DateFormat('MMMM yyyy').format(startDate)
        : payPeriodStart;

    final netPay = entry['net_pay']?.toString() ?? '0.00';
    final grossPay = entry['gross_pay']?.toString() ?? '0.00';
    final basicSalary = entry['basic_salary']?.toString() ?? '0.00';
    final totalDeductions = entry['total_deductions']?.toString() ?? '0.00';
    final presentDays = entry['present_days']?.toString() ?? '0';
    final workingDays = entry['working_days']?.toString() ?? '0';

    final int id = payslip['id'] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.account_balance_wallet_rounded,
                color: Colors.green.shade700, size: 24),
          ),
          title: Text(
            monthTitle,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.text,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                '$payslipNo • Paid: $payDate',
                style: const TextStyle(fontSize: 11, color: AppColors.secondary),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text(
                    'Net Pay: ',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    '₹$netPay',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.green.shade800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          children: [
            const Divider(color: Color(0xFFEEEEEE)),
            const SizedBox(height: 6),
            // Attendance row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSubBadge('Working Days', workingDays),
                _buildSubBadge('Present Days', presentDays),
                _buildSubBadge('Gross Pay', '₹$grossPay'),
              ],
            ),
            const SizedBox(height: 14),

            // Earnings breakdown
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildRow('Basic Salary', '₹$basicSalary'),
                  const SizedBox(height: 4),
                  _buildRow('Total Deductions', '-₹$totalDeductions', isNegative: true),
                  const Divider(height: 12),
                  _buildRow('Net Pay Received', '₹$netPay', isBold: true),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Download PDF Button
            Obx(() {
              final isDownloadingThis = controller.downloadingPayslipId.value == id;
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isDownloadingThis
                      ? null
                      : () => controller.downloadAndOpenPayslip(payslip),
                  icon: isDownloadingThis
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.picture_as_pdf_rounded, size: 20),
                  label: Text(
                    isDownloadingThis ? 'Downloading...' : 'Download Payslip PDF',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildSubBadge(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.text),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: const TextStyle(fontSize: 10, color: AppColors.secondary),
        ),
      ],
    );
  }

  Widget _buildRow(String label, String value, {bool isNegative = false, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: AppColors.text,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: isNegative
                ? Colors.red.shade700
                : (isBold ? Colors.green.shade800 : AppColors.text),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../inspection/widgets/custom_form_widgets.dart';
import '../controllers/estimator_controller.dart';

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EstimatorController());
    final numberFormat = NumberFormat("#,##0.00");

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Quick Unit Converter',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primary.withAlpha(200)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Icon(Icons.calculate_rounded, color: Colors.white, size: 40),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Property Calculator',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Fast unit conversion for evaluation',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Calculator Input Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Calculation Mode',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.text),
                      ),
                      Obx(() => Row(
                        children: [
                          const Text('Dimensions', style: TextStyle(fontSize: 12, color: AppColors.secondary)),
                          const SizedBox(width: 4),
                          Switch(
                            value: controller.useDimensions.value,
                            onChanged: controller.toggleDimensions,
                            activeThumbColor: AppColors.primary,
                          ),
                        ],
                      )),
                    ],
                  ),
                  const Divider(height: 32),
                  
                  Obx(() => controller.useDimensions.value 
                    ? Row(
                        children: [
                          Expanded(
                            child: InspectionTextField(
                              label: 'Length',
                              controller: controller.lengthController,
                              prefixIcon: Icons.straighten,
                              hintText: '0.0',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InspectionTextField(
                              label: 'Width',
                              controller: controller.widthController,
                              prefixIcon: Icons.straighten,
                              hintText: '0.0',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: InspectionTextField(
                              label: 'Enter Area',
                              controller: controller.areaInputController,
                              prefixIcon: Icons.area_chart_rounded,
                              hintText: '0.0',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 100,
                            child: SelectionDropdownWithAction(
                              label: 'Unit',
                              value: controller.inputUnit.value,
                              items: controller.units,
                              onChanged: controller.setUnit,
                            ),
                          ),
                        ],
                      )),
                  const SizedBox(height: 10),
                  const Text(
                    '* Values automatically convert as you type',
                    style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Results Grid
            const Text(
              'Conversion Results',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text),
            ),
            const SizedBox(height: 16),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                _buildResultCard('Square Feet', controller.sqFeet, Icons.grid_view_rounded, AppColors.primary, numberFormat),
                _buildResultCard('Square Meter', controller.sqMeter, Icons.square_foot_rounded, Colors.blue, numberFormat),
                _buildResultCard('Square Yard', controller.sqYard, Icons.layers_rounded, Colors.orange, numberFormat),
                _buildResultCard('Acre', controller.acre, Icons.landscape_rounded, Colors.green, numberFormat),
                _buildResultCard('Hectare', controller.hectare, Icons.terrain_rounded, Colors.teal, numberFormat),
                _buildResultCard('Guntha', controller.guntha, Icons.calendar_view_day_rounded, Colors.purple, numberFormat),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(String title, RxDouble value, IconData icon, Color color, NumberFormat format) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: color.withValues(alpha: 0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          Obx(() => Text(
            format.format(value.value),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color),
          )),
          const Text(
            'Total Area',
            style: TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

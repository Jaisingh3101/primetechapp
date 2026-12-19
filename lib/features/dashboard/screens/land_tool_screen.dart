import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:property/core/constants/app_colors.dart';
import 'package:property/features/dashboard/controllers/land_tool_controller.dart';
import 'package:property/features/dashboard/screens/state_selection_sheet.dart';
import 'package:intl/intl.dart';

class LandToolScreen extends GetView<LandToolController> {
  const LandToolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFB),
      appBar: AppBar(
        title: const Text(
          'Land Unit Converter',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            // Custom Premium TabBar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.primary.withValues(alpha: 0.05),
                ),
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.blueGrey.shade300,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'Valuation', icon: Icon(Icons.assessment_outlined, size: 18)),
                  Tab(text: 'Calculator', icon: Icon(Icons.calculate_outlined, size: 18)),
                  Tab(text: 'Conversion', icon: Icon(Icons.sync_alt, size: 18)),
                ],
              ),
            ),
            
            Expanded(
              child: TabBarView(
                children: [
                   _buildValuationTab(context),
                   _buildCalculatorTab(context),
                   _buildConversionTab(),
                ],
              ),
            ),
            
            // Bottom Action Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -2))],
              ),
              child: Row(
                children: [
                  _buildActionBarItem(Icons.table_view, 'Excel', const Color(0xFF1D6F42), controller.exportToExcel),
                  const SizedBox(width: 12),
                  _buildActionBarItem(Icons.description, 'Word', const Color(0xFF2B579A), controller.exportToWord),
                  const SizedBox(width: 12),
                  _buildActionBarItem(Icons.picture_as_pdf, 'PDF', AppColors.primary, controller.exportToPdf),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Valuation Tab ---

  Widget _buildValuationTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBanner('Calculate land + building valuation with depreciation and export reports.'),
          const SizedBox(height: 16),
          _buildValuationSummaryHeader('Valuation Summary', 'Land + Building valuation with\ndepreciation and export.'),
          const SizedBox(height: 24),
          
          _buildSectionTitle('Client Details'),
          _buildInputField('Client Name', controller.clientName),
          const SizedBox(height: 12),
          _buildInputField('Property Address', controller.propertyAddress, maxLines: 2),
          Align(
            alignment: Alignment.centerRight,
            child: Obx(() => TextButton.icon(
              onPressed: controller.isFetchingLocation.value ? null : controller.fetchLocation,
              icon: controller.isFetchingLocation.value 
                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                : const Icon(Icons.gps_fixed, size: 14, color: AppColors.primary),
              label: const Text('Fetch Location', style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold)),
            )),
          ),
          Obx(() => _buildDatePickerField(context, 'Date', controller.valuationDate.value)),
          
          const SizedBox(height: 24),
          _buildSectionTitle('Land Details'),
          _buildLandDetailsPanel(),

          const SizedBox(height: 24),
          _buildSectionTitle('Building Floors'),
          _buildBuildingFloorsSection(),

          const SizedBox(height: 24),
          _buildSectionTitle('Summary'),
          _buildSummaryPanel(),
          
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // --- Calculator Tab ---

  Widget _buildCalculatorTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildValuationSummaryHeader('Land Calculator', 'Fast unit conversion with area\nsummaries.'),
          const SizedBox(height: 24),

          _buildSectionTitle('State Selection'),
          _buildStateSelector(),
          const SizedBox(height: 24),

          Obx(() => _buildSectionTitle('Unit Reference (${controller.selectedState.value})')),
          _buildUnitReferenceList(),
          const SizedBox(height: 24),

          _buildSectionTitle('Calculation Inputs'),
          _buildCalculatorInputs(),
          const SizedBox(height: 24),

          _buildSectionTitle('Converted Results'),
          _buildStandardResultsGrid(),
          const SizedBox(height: 16),
          const Text('State Units', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 12),
          _buildRegionalResultsGrid(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildStateSelector() {
    return InkWell(
      onTap: () => Get.bottomSheet(const StateSelectionSheet(), isScrollControlled: true),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.primary, size: 20),
            const SizedBox(width: 12),
            Obx(() => Text(controller.selectedState.value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitReferenceList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Obx(() {
        final state = controller.selectedState.value;
        final factors = controller.stateFactors[state] ?? controller.stateFactors['Haryana']!;
        return Column(
          children: factors.entries.map((e) => _buildUnitRefRow(e.key, e.value)).toList(),
        );
      }),
    );
  }

  Widget _buildUnitRefRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 14, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          const Spacer(),
          Text('1 = ${NumberFormat("#,##0.00").format(value)} sq ft', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCalculatorInputs() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Use Dimensions (Length × Width)', style: TextStyle(fontSize: 13, color: Colors.blueGrey)),
              Obx(() => _buildTinySwitch(controller.useDimensions.value, (v) => controller.useDimensions.value = v)),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() => controller.useDimensions.value 
            ? Row(
                children: [
                  Expanded(child: _buildInputField('Length', controller.inputLength, keyboardType: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildInputField('Width', controller.inputWidth, keyboardType: TextInputType.number)),
                ],
              )
            : Row(
                children: [
                  Expanded(flex: 2, child: _buildInputField('Area', controller.inputArea, keyboardType: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(flex: 1, child: _buildDropdown('Input Unit', controller.inputUnit.value, ['sq ft', 'sq m', 'sq yard', 'acre', 'hectare', 'guntha'], (v) => controller.inputUnit.value = v!)),
                ],
              )),
          const SizedBox(height: 12),
          _buildInfoBanner('Tip: Enter area with the correct input unit. It will auto-convert below.'),
        ],
      ),
    );
  }

  Widget _buildStandardResultsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: [
        _buildResultCardCompact('Square Meter', controller.sqMeter, icon: Icons.straighten),
        _buildResultCardCompact('Square Yard', controller.sqYard, icon: Icons.straighten),
        _buildResultCardCompact('Acre', controller.acre, icon: Icons.landscape),
        _buildResultCardCompact('Hectare', controller.hectare, icon: Icons.landscape),
        _buildResultCardCompact('Guntas', controller.guntha, icon: Icons.grid_view),
        _buildResultCardCompact('Square Feet', controller.sqFeet, highlight: true, icon: Icons.grid_view),
      ],
    );
  }

  Widget _buildRegionalResultsGrid() {
    return Obx(() {
      final state = controller.selectedState.value;
      final factors = controller.stateFactors[state] ?? controller.stateFactors['Haryana']!;
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.2,
        children: factors.keys.map((key) {
          RxDouble val;
          if (key.contains('Bigha Pucca')) {
            val = controller.bighaPucca;
          } else if (key.contains('Bigha Kachha')) {
            val = controller.bighaKachha;
          } else if (key.contains('Biswa Pucca')) {
            val = controller.biswaPucca;
          } else if (key.contains('Biswa Kachha')) {
            val = controller.biswaKachha;
          } else if (key.contains('Bigha')) {
            val = controller.bighaPucca;
          } else if (key.contains('Biswa')) {
            val = controller.biswaPucca;
          } else if (key.contains('Kanal')) {
            val = controller.kanal;
          } else if (key.contains('Marla')) {
            val = controller.marla;
          } else {
            val = controller.sarsai;
          }
          
          return _buildResultCardCompact(key, val, icon: Icons.layers);
        }).toList(),
      );
    });
  }

  // --- Common Helpers ---

  Widget _buildInfoBanner(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 16, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 11, color: Colors.blueGrey))),
          const Icon(Icons.info_outline, size: 16, color: Colors.blueGrey),
        ],
      ),
    );
  }

  Widget _buildValuationSummaryHeader(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryLight]),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black)),
          const Spacer(),
          const Icon(Icons.info_outline, size: 16, color: AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, {int maxLines = 1, TextInputType? keyboardType, Widget? suffix}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.blueGrey)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: suffix,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickerField(BuildContext context, String label, DateTime date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.blueGrey)),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            DateTime? picked = await showDatePicker(
              context: context, 
              initialDate: date, 
              firstDate: DateTime(2000), 
              lastDate: DateTime(2101),
              builder: (context, child) => Theme(
                data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
                child: child!,
              ),
            );
            if (picked != null) controller.valuationDate.value = picked;
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
            child: Row(
              children: [
                Text(DateFormat('dd MMM yyyy').format(date), style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLandDetailsPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Enter area manually', style: TextStyle(fontSize: 13, color: Colors.blueGrey)),
              Obx(() => _buildTinySwitch(controller.isLandManual.value, (v) => controller.isLandManual.value = v)),
            ],
          ),
          const SizedBox(height: 12),
          Obx(() => !controller.isLandManual.value ? Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildInputField('Length', controller.landLength, keyboardType: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildInputField('Width', controller.landWidth, keyboardType: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 12),
              Obx(() => _buildDropdown('Dimension Unit', controller.landDimensionUnit.value, ['Feet', 'Meter', 'Yard'], (v) => controller.landDimensionUnit.value = v!)),
            ],
          ) : _buildInputField('Land Area', TextEditingController())),
          const SizedBox(height: 12),
          Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
               const Expanded(child: Text('Treat decimal as inches (10.3 = 10 ft 3 in)', style: TextStyle(fontSize: 11, color: Colors.blueGrey))),
               Obx(() => _buildTinySwitch(controller.treatLandDecimalAsInches.value, (v) => controller.treatLandDecimalAsInches.value = v)),
             ],
          ),
          const SizedBox(height: 12),
          _buildInputField('Land Rate (₹/unit)', controller.landRate, keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          Obx(() => _buildDropdown('Rate Unit', controller.landRateUnit.value, ['Sq ft', 'Sq m', 'Sq yard', 'Acre', 'Hectare'], (v) => controller.landRateUnit.value = v!)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Area (Sq ft)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
              Obx(() => Text(controller.calculatedLandArea.value.toStringAsFixed(0), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBuildingFloorsSection() {
    return Column(
      children: [
        Obx(() => Column(
          children: controller.buildingFloors.mapIndexed((index, floor) => _buildFloorCard(index, floor)).toList(),
        )),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: controller.addBuildingFloor,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Floor', style: TextStyle(fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFloorCard(int index, Map<String, dynamic> floor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade100)),
      child: Column(
        children: [
          Row(
            children: [
              Text('Floor Name', style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade300)),
              const Spacer(),
              IconButton(onPressed: () => controller.removeBuildingFloor(index), icon: const Icon(Icons.delete_outline, color: Colors.blueGrey, size: 18)),
            ],
          ),
          _buildMinimalField(floor['name'] as TextEditingController),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildInputField('Area (${floor['unit']})', floor['area'], keyboardType: TextInputType.number)),
              const SizedBox(width: 8),
              Expanded(child: _buildDropdown('Area Unit', floor['unit'], ['sq ft', 'sq m', 'sq yd'], (v) => floor['unit'] = v)),
            ],
          ),
          const SizedBox(height: 12),
          _buildInputField('Rate (per ${floor['unit']})', floor['rate'], keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildInputField('Age (years)', floor['age'], keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: _buildInputField('Dep %/year', floor['depPercent'], keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 16),
          _buildFloorResultRow('Value', floor['value'], isMain: true),
          _buildFloorResultRow('Dep Amount', floor['depAmount']),
          _buildFloorResultRow('Dep Value', floor['depValue'], isPrimary: true),
        ],
      ),
    );
  }

  Widget _buildFloorResultRow(String label, RxDouble value, {bool isMain = false, bool isPrimary = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: isPrimary ? AppColors.primary : Colors.blueGrey)),
          Obx(() => Text('₹ ${NumberFormat("#,##0").format(value.value)}', 
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isPrimary ? AppColors.primary : Colors.black))),
        ],
      ),
    );
  }

  Widget _buildSummaryPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(15), 
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          _buildSummaryLine('Land Area (Sq ft)', controller.calculatedLandArea.value.toStringAsFixed(0), isUnit: true),
          _buildSummaryLine('Land Value', controller.totalLandValue.value, isCurrency: true),
          _buildSummaryLine('Building Value', controller.totalBuildingValue.value, isCurrency: true),
          _buildSummaryLine('Depreciation Amount', controller.totalDepreciationAmount.value, isCurrency: true),
          _buildSummaryLine('Depreciated Building Value', controller.totalDepreciatedBuildingValue.value, isCurrency: true),
          const Divider(height: 32),
          _buildSummaryLine('Total Property Value', controller.netValue.value, isCurrency: true, isBold: true, color: AppColors.primary),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildInputField('Realized % of MV', controller.realizedPercent, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: _buildInputField('Distressed % of MV', controller.distressedPercent, keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() => _buildMarketResultRow('Realized Value (${controller.realizedPercent.text}% of MV)', controller.realizedValue.value)),
          Obx(() => _buildMarketResultRow('Distressed Value (${controller.distressedPercent.text}% of MV)', controller.distressedValue.value)),
        ],
      ),
    );
  }

  Widget _buildSummaryLine(String label, dynamic value, {bool isCurrency = false, bool isUnit = false, bool isBold = false, Color? color}) {
    String displayValue = value.toString();
    if (isCurrency) displayValue = '₹ ${NumberFormat("#,##0").format(value)}';
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: isBold ? Colors.black : Colors.blueGrey, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(displayValue, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color ?? Colors.black)),
        ],
      ),
    );
  }

  Widget _buildMarketResultRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500)),
          Text('₹ ${NumberFormat("#,##0").format(value)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildTinySwitch(bool value, Function(bool) onChanged) {
    return Transform.scale(
      scale: 0.7,
      child: Switch(
        value: value, 
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              style: const TextStyle(fontSize: 13, color: Colors.black),
              items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMinimalField(TextEditingController controller) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
      ),
    );
  }

  Widget _buildActionBarItem(IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCardCompact(String label, RxDouble value, {bool highlight = false, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primary.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: highlight ? AppColors.primary.withValues(alpha: 0.2) : Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: highlight ? AppColors.primary : Colors.blueGrey),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: highlight ? AppColors.primary : Colors.blueGrey)),
            ],
          ),
          const SizedBox(height: 4),
          Obx(() => Text(NumberFormat("#,##0.00").format(value.value), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  // --- Master Conversion Matrix ---

  Widget _buildConversionTab() {
     return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBanner('State-wise land unit conversions using authentic valuation data.'),
          const SizedBox(height: 16),
          _buildValuationSummaryHeader('Master Conversion Matrix', 'All units converted using Square Feet (Sq Ft)'),
          const SizedBox(height: 24),
          
          ...controller.unitFactors.keys.map((unit) => _buildExpandableConversionCard(unit)),
          
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildExpandableConversionCard(String unitName) {
    final double factor = controller.unitFactors[unitName] ?? 1.0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: ThemeData().copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.grid_view_outlined, color: AppColors.primary, size: 18),
            ),
            title: Text('1 $unitName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFE8F2F1), borderRadius: BorderRadius.circular(20)),
              child: Text('${NumberFormat("#,##0.00").format(factor)} Sq Ft', 
                style: const TextStyle(color: Color(0xFF42928F), fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _buildConversionGrid(unitName),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConversionGrid(String unitName) {
    final converted = controller.getConvertedValuesFor(unitName);
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.8,
      children: converted.entries.where((e) => e.key != unitName).map((e) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Expanded(child: Text(e.key, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
              Text(NumberFormat("#,##0.0000").format(e.value), 
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

extension ListExtensions<E> on List<E> {
  List<T> mapIndexed<T>(T Function(int index, E item) f) {
    return asMap().entries.map((entry) => f(entry.key, entry.value)).toList();
  }
}

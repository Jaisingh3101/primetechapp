import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:property/core/constants/app_colors.dart';
import 'package:property/features/inspection/controllers/new_inspection_controller.dart';
import 'package:property/features/inspection/widgets/custom_form_widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class NewInspectionScreen extends StatefulWidget {
  const NewInspectionScreen({super.key});

  @override
  State<NewInspectionScreen> createState() => _NewInspectionScreenState();
}

class _NewInspectionScreenState extends State<NewInspectionScreen> {
  final controller = Get.put(NewInspectionController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'New Inspection',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          children: [
            // Bank Details
            _CustomExpansionTile(
              title: 'Bank Details',
              initialExpanded: true,
              children: [
                InspectionTextField(
                  label: 'Client / Bank / Branch',
                  controller: controller.bankNameController,
                  prefixIcon: Icons.account_balance_outlined,
                  hintText: 'Enter bank name and branch',
                ),
                const SizedBox(height: 20),
                Obx(() => InspectionTextField(
                  label: 'Date Of Inspection',
                  hintText: controller.formattedDate,
                  readOnly: true,
                  prefixIcon: Icons.calendar_today_outlined,
                  onTap: () => controller.pickDate(context),
                )),
                const SizedBox(height: 16),
                const Divider(),
                _buildAdditionalFieldsSection('Additional Fields', controller.bankAdditionalFields),
              ],
            ),
            const SizedBox(height: 16),
            
            // Owner / Borrower
            _CustomExpansionTile(
              title: 'Owner / Borrower',
              children: [
                InspectionTextField(
                  label: 'Owner Name',
                  controller: controller.ownerNameController,
                  prefixIcon: Icons.badge_outlined,
                ),
                const SizedBox(height: 16),
                InspectionTextField(
                  label: 'Owner Phone',
                  controller: controller.ownerPhoneController,
                  prefixIcon: Icons.phone_outlined,
                ),
                const SizedBox(height: 16),
                InspectionTextField(
                  label: 'Person Met at Site',
                  controller: controller.personMetController,
                  prefixIcon: Icons.person_search_outlined,
                ),
                const SizedBox(height: 16),
                const Divider(),
                _buildAdditionalFieldsSection('Additional Fields', controller.ownerAdditionalFields),
              ],
            ),
            const SizedBox(height: 16),

            // Property Details
            _CustomExpansionTile(
              title: 'Property Details',
              hasInfo: true,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: InspectionTextField(
                        label: 'Address',
                        maxLines: 3,
                        controller: controller.addressController,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: controller.getCurrentLocation,
                      child: Container(
                        margin: const EdgeInsets.only(top: 25),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: const Icon(Icons.my_location, color: AppColors.primary, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Nature of the Property', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Obx(() => PrimaryToggleButton(
                  value: controller.natureOfProperty.value,
                  options: controller.natureOptions,
                  onSelected: (val) => controller.natureOfProperty.value = val,
                )),
                const SizedBox(height: 16),
                const Text('Vacant Plot', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Obx(() => PrimaryToggleButton(
                  value: controller.vacantPlot.value,
                  options: controller.vacantPlotOptions,
                  onSelected: (val) => controller.vacantPlot.value = val,
                )),
                const SizedBox(height: 16),
                Obx(() => SelectionDropdownWithAction(
                  label: 'Width of Road',
                  value: controller.widthOfRoad.value,
                  items: controller.widthOfRoadOptions,
                  onChanged: (val) => controller.widthOfRoad.value = val!,
                )),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: InspectionTextField(label: 'Latitude', controller: controller.latitudeController)),
                    const SizedBox(width: 12),
                    Expanded(child: InspectionTextField(label: 'Longitude', controller: controller.longitudeController)),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Map Preview
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Obx(() => GoogleMap(
                      initialCameraPosition: controller.currentMapPosition.value,
                      markers: controller.markers,
                      onMapCreated: (mapCtrl) => controller.mapController = mapCtrl,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                    )),
                  ),
                ),
                const SizedBox(height: 16),
                Obx(() => SelectionDropdownWithAction(
                  label: 'Plot Shape',
                  value: controller.plotShape.value,
                  items: controller.plotShapeOptions,
                  onChanged: (val) => controller.plotShape.value = val!,
                )),
                const SizedBox(height: 16),
                Obx(() => SelectionDropdownWithAction(
                  label: 'Dimension Unit',
                  value: controller.dimensionUnit.value,
                  items: controller.dimensionUnitOptions,
                  onChanged: (val) => controller.dimensionUnit.value = val!,
                )),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text('Treat decimal as inches\n(10.3 = 10 ft 3 in)', 
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.blueGrey)),
                    ),
                    Obx(() => Switch(
                      value: controller.treatDecimalAsInches.value,
                      onChanged: (val) => controller.treatDecimalAsInches.value = val,
                      activeThumbColor: AppColors.primary,
                    )),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Dimensions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                InspectionTextField(label: 'Length', controller: controller.lengthController),
                const SizedBox(height: 12),
                InspectionTextField(label: 'Width', controller: controller.widthController),
                const SizedBox(height: 16),
                Obx(() => SelectionDropdownWithAction(
                  label: 'Conversion Unit',
                  value: controller.conversionUnit.value,
                  items: controller.conversionUnitOptions,
                  onChanged: (val) => controller.conversionUnit.value = val!,
                )),
                const SizedBox(height: 16),
                InspectionTextField(
                  label: 'Calculated Area :',
                  controller: controller.calculatedAreaController,
                  prefixIcon: Icons.calculate_outlined,
                  suffixIcon: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Obx(() => Text(controller.dimensionUnit.value, 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  ),
                ),
                const SizedBox(height: 16),
                _buildAdditionalFieldsSection('Additional Fields', controller.propertyAdditionalFields),
              ],
            ),
            const SizedBox(height: 16),

            // Boundaries (Fixed types)
            _CustomExpansionTile(
              title: 'Boundaries',
              hasInfo: true,
              children: [
                ...['North', 'South', 'East', 'West'].map((side) {
                  final data = controller.boundaryData[side]!;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(side, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  InspectionTextField(
                                    label: 'As per Site', 
                                    controller: data.asPerSite,
                                  ),
                                  const SizedBox(height: 12),
                                  InspectionTextField(
                                    label: 'Length', 
                                    controller: data.length,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => controller.captureBoundaryPhoto(side),
                                child: Obx(() {
                                  final photo = data.photo.value;
                                  return Container(
                                    height: 120,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(15),
                                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                                    ),
                                    child: photo == null 
                                      ? const Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.add_a_photo_outlined, color: AppColors.primary, size: 32),
                                            SizedBox(height: 8),
                                            Text('Add Photo', 
                                              style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                                          ],
                                        )
                                      : ClipRRect(
                                          borderRadius: BorderRadius.circular(15),
                                          child: Image.file(photo, fit: BoxFit.cover),
                                        ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(),
                _buildAdditionalFieldsSection('Boundary Details', controller.boundaryAdditionalFields),
              ],
            ),
            const SizedBox(height: 16),

            // Building Details
            _CustomExpansionTile(
              title: 'Building Details',
              hasInfo: true,
              children: [
                Obx(() => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...List.generate(controller.floors.length, (index) {
                      final isSelected = controller.selectedFloorIndex.value == index;
                      return GestureDetector(
                        onTap: () => controller.selectFloor(index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            controller.floors[index],
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                )),
                const SizedBox(height: 12),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => controller.isMultiStory.toggle(),
                      child: Obx(() => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: controller.isMultiStory.value ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: controller.isMultiStory.value ? AppColors.primary : Colors.grey.shade300),
                        ),
                        child: Text(
                          'MultiStories/floors',
                          style: TextStyle(
                            fontSize: 12, 
                            fontWeight: FontWeight.bold,
                            color: controller.isMultiStory.value ? Colors.white : Colors.black87,
                          ),
                        ),
                      )),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: controller.addFloor,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, size: 14),
                            SizedBox(width: 4),
                            Text('Add Floor', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Obx(() {
                  final floorName = controller.floors[controller.selectedFloorIndex.value];
                  final details = controller.floorDetails[floorName]!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(width: 4, height: 20, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(floorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Possession with', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Obx(() => PrimaryToggleButton(
                        value: details['possession'].value,
                        options: controller.possessionOptions,
                        onSelected: (val) => details['possession'].value = val,
                        onAddOption: () => controller.addOption(controller.possessionOptions),
                      )),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: InspectionTextField(label: 'Length', controller: details['length'])),
                          const SizedBox(width: 12),
                          Expanded(child: InspectionTextField(label: 'Breadth', controller: details['breadth'])),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Obx(() => SelectionDropdownWithAction(
                        label: 'Length/Breadth Unit',
                        value: details['unit'].value,
                        items: const ['ft', 'm', 'yard'],
                        onChanged: (val) => details['unit'].value = val!,
                      )),
                      const SizedBox(height: 16),
                      InspectionTextField(label: 'Covered Area', controller: details['coveredArea']),
                      const SizedBox(height: 16),
                      Obx(() => SelectionDropdownWithAction(
                        label: 'Conversion Unit',
                        value: details['conversionUnit'].value,
                        items: const ['sq ft', 'sq m', 'sq yard'],
                        onChanged: (val) => details['conversionUnit'].value = val!,
                      )),
                      const SizedBox(height: 16),
                      const Text('Condition', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Obx(() => PrimaryToggleButton(
                        value: details['condition'].value,
                        options: controller.conditionOptions,
                        onSelected: (val) => details['condition'].value = val,
                        onAddOption: () => controller.addOption(controller.conditionOptions),
                      )),
                      const SizedBox(height: 16),
                      Obx(() => SelectionDropdownWithAction(
                        label: 'Structure',
                        value: details['structure'].value,
                        items: controller.structureOptions,
                        onChanged: (val) => details['structure'].value = val!,
                      )),
                      const SizedBox(height: 16),
                      const Text('Flooring', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Obx(() => PrimaryToggleButton(
                        value: details['flooring'].value,
                        options: controller.flooringOptions,
                        onSelected: (val) => details['flooring'].value = val,
                        onAddOption: () => controller.addOption(controller.flooringOptions),
                      )),
                      const SizedBox(height: 16),
                      Obx(() => SelectionDropdownWithAction(
                        label: 'Accommodation',
                        value: details['accommodation'].value,
                        items: controller.accommodationOptions,
                        onChanged: (val) => details['accommodation'].value = val!,
                      )),
                      const SizedBox(height: 16),
                      const Text('Door / Window', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Obx(() => PrimaryToggleButton(
                        value: details['doorWindow'].value,
                        options: controller.doorWindowOptions,
                        onSelected: (val) => details['doorWindow'].value = val,
                        onAddOption: () => controller.addOption(controller.doorWindowOptions),
                      )),
                      const SizedBox(height: 16),
                      InspectionTextField(label: 'Floor Remarks / Comments', controller: details['remarks'], maxLines: 2),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () => Get.snackbar('Saved', 'Floor data preserved', backgroundColor: AppColors.primary, colorText: Colors.white),
                        icon: const Icon(Icons.save_outlined, size: 20),
                        label: const Text('Save Floor'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        children: [
                          Icon(Icons.info_outline, size: 14, color: Colors.grey),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Select a floor above to view/edit its details. Data is preserved per floor.',
                              style: TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }),
              ],
            ),
            const SizedBox(height: 16),

            // Site Photos
            _CustomExpansionTile(
              title: 'Site Photos',
              children: [
                Obx(() => GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: controller.sitePhotos.length + 1,
                  itemBuilder: (context, index) {
                    if (index == controller.sitePhotos.length) {
                      return GestureDetector(
                        onTap: controller.takePhoto,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: const Icon(Icons.add_a_photo_outlined, color: AppColors.primary),
                        ),
                      );
                    }
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.file(controller.sitePhotos[index], fit: BoxFit.cover),
                    );
                  },
                )),
              ],
            ),
            const SizedBox(height: 16),

            // Building - Shared / Market
            _CustomExpansionTile(
              title: 'Building — Shared / Market',
              hasInfo: true,
              children: [
                InspectionTextField(label: 'Year of Construction', controller: controller.sharedYearOfConstruction),
                const SizedBox(height: 16),
                const Text('Renovation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Obx(() => PrimaryToggleButton(
                  value: controller.sharedRenovation.value,
                  options: const ['Yes', 'No', 'N/A'],
                  onSelected: (val) => controller.sharedRenovation.value = val,
                )),
                const SizedBox(height: 16),
                const Text('Parking', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Obx(() => PrimaryToggleButton(
                  value: controller.sharedParking.value,
                  options: controller.sharedParkingOptions,
                  onSelected: (val) => controller.sharedParking.value = val,
                  onAddOption: () => controller.addOption(controller.sharedParkingOptions),
                )),
                const SizedBox(height: 16),
                const Text('Lift', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Obx(() => PrimaryToggleButton(
                  value: controller.sharedLift.value,
                  options: const ['Yes', 'No', 'N/A'],
                  onSelected: (val) => controller.sharedLift.value = val,
                )),
                const SizedBox(height: 20),
                Obx(() => FinancialInputRow(
                  label: 'Rental Income',
                  unitValue: controller.sharedRentalUnit.value,
                  unitOptions: const ['Hundred', 'Thousand', 'Lakh'],
                  onUnitChanged: (v) => controller.sharedRentalUnit.value = v!,
                  minController: controller.sharedRentalMin,
                  maxController: controller.sharedRentalMax,
                )),
                const SizedBox(height: 16),
                const Text('Kitchen Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Obx(() => PrimaryToggleButton(
                  value: controller.sharedKitchenType.value,
                  options: controller.sharedKitchenOptions,
                  onSelected: (val) => controller.sharedKitchenType.value = val,
                  onAddOption: () => controller.addOption(controller.sharedKitchenOptions),
                )),
                const SizedBox(height: 20),
                Obx(() => FinancialInputRow(
                  label: 'Market Rate (As Per Client)',
                  unitValue: controller.sharedMarketRateClientUnit.value,
                  unitOptions: const ['Hundred', 'Thousand', 'Lakh'],
                  onUnitChanged: (v) => controller.sharedMarketRateClientUnit.value = v!,
                  minController: controller.sharedMarketRateClientMin,
                  maxController: controller.sharedMarketRateClientMax,
                )),
                const SizedBox(height: 16),
                Obx(() => FinancialInputRow(
                  label: 'Market Rate (As Per Dealer)',
                  unitValue: controller.sharedMarketRateDealerUnit.value,
                  unitOptions: const ['Hundred', 'Thousand', 'Lakh'],
                  onUnitChanged: (v) => controller.sharedMarketRateDealerUnit.value = v!,
                  minController: controller.sharedMarketRateDealerMin,
                  maxController: controller.sharedMarketRateDealerMax,
                )),
                const SizedBox(height: 16),
                Obx(() => FinancialInputRow(
                  label: 'Market Rate (As Per Market)',
                  unitValue: controller.sharedMarketRateMarketUnit.value,
                  unitOptions: const ['Hundred', 'Thousand', 'Lakh'],
                  onUnitChanged: (v) => controller.sharedMarketRateMarketUnit.value = v!,
                  minController: controller.sharedMarketRateMarketMin,
                  maxController: controller.sharedMarketRateMarketMax,
                )),
                const SizedBox(height: 20),
                const Text('Dealer Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Obx(() => Column(
                  children: List.generate(controller.sharedDealers.length, (index) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: InspectionTextField(label: 'Dealer Name', controller: controller.sharedDealers[index]['name'], backgroundColor: Colors.grey.shade50)),
                          const SizedBox(width: 8),
                          Expanded(child: InspectionTextField(label: 'Mobile', controller: controller.sharedDealers[index]['mobile'], backgroundColor: Colors.grey.shade50)),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => controller.removeDealer(index),
                            icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }),
                )),
                TextButton.icon(
                  onPressed: controller.addDealer,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Add Dealer', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                ),
                const SizedBox(height: 20),
                _buildAdditionalFieldsSection('Additional Fields', controller.sharedAdditionalFields),
                const SizedBox(height: 20),
                Center(
                  child: TextButton.icon(
                    onPressed: controller.clearShared,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Clear shared', style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(foregroundColor: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            const SizedBox(height: 30),
            
            // Final Buttons
            ElevatedButton.icon(
              onPressed: controller.saveInspection,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Inspection', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: controller.saveAndPreview,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text('Create Inspection', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.takePhoto,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_a_photo_outlined, color: Colors.white),
      ),
    );
  }

  Widget _buildAdditionalFieldsSection(String title, RxList<Map<String, TextEditingController>> list) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            TextButton.icon(
              onPressed: () => controller.addAdditionalField(list),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Add Field', style: TextStyle(fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Obx(() => Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: list.isEmpty 
          ? const Center(child: Text('No extra fields. Tap Add.', style: TextStyle(fontSize: 12, color: Colors.grey)))
          : Column(
            children: List.generate(list.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: InspectionTextField(label: 'Label', controller: list[index]['label'])),
                    const SizedBox(width: 8),
                    Expanded(child: InspectionTextField(label: 'Comment', controller: list[index]['value'])),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => controller.removeAdditionalField(list, index),
                      icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                    ),
                  ],
                ),
              );
            }),
          ),
        )),
      ],
    );
  }
}

class _CustomExpansionTile extends StatefulWidget {
  final String title;
  final List<Widget> children;
  final bool hasInfo;
  final bool initialExpanded;

  const _CustomExpansionTile({
    required this.title,
    required this.children,
    this.hasInfo = false,
    this.initialExpanded = false,
  });

  @override
  State<_CustomExpansionTile> createState() => _CustomExpansionTileState();
}

class _CustomExpansionTileState extends State<_CustomExpansionTile> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: _isExpanded ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(15),
                boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _isExpanded ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
                if (widget.hasInfo)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.info_outline,
                      size: 20,
                      color: _isExpanded ? Colors.white70 : AppColors.primary,
                    ),
                  ),
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: _isExpanded ? Colors.white : AppColors.primary,
                ),
              ],
            ),
          ),
        ),
        if (_isExpanded)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 1),
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: widget.children,
            ),
          ),
      ],
    );
  }
}

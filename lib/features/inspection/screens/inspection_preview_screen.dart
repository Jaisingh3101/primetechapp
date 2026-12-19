import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:property/core/constants/app_colors.dart';
import 'package:property/features/inspection/controllers/new_inspection_controller.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class InspectionPreviewScreen extends GetView<NewInspectionController> {
  const InspectionPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: const Text(
          'Inspection Preview',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          TextButton.icon(
            onPressed: controller.finalizeSave,
            icon: const Icon(Icons.check_circle, color: Colors.white, size: 20),
            label: const Text('Confirm & Save', 
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Report Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'INSPECTION REPORT',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildReportSectionTitle('REPORT INFORMATION'),
                  _buildReportRow('Date Of Site Visit', controller.formattedDate),
                  
                  const SizedBox(height: 20),
                  _buildReportSectionTitle('PROPERTY DETAILS'),
                  _buildReportRow('Address', controller.addressController.text.isEmpty ? 'NA' : controller.addressController.text),
                  _buildReportRow('Coordinates', '${controller.latitudeController.text}, ${controller.longitudeController.text}'.replaceAll(', ', '').isEmpty ? 'NA' : '${controller.latitudeController.text}, ${controller.longitudeController.text}'),
                  _buildReportRow('Nature of the Property', controller.natureOfProperty.value),
                  _buildReportRow('Land Area', '${controller.dimensionUnit.value} sq'),
                  _buildReportRow('Width of road', controller.widthOfRoad.value),
                  _buildReportRow('Vacant Plot', controller.vacantPlot.value),
                  
                  const SizedBox(height: 12),
                  // Small Map Preview in Report
                  Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: GoogleMap(
                        initialCameraPosition: controller.currentMapPosition.value,
                        markers: controller.markers,
                        liteModeEnabled: true, // For a static-like feel in preview
                        myLocationEnabled: false,
                        zoomControlsEnabled: false,
                        mapToolbarEnabled: false,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  _buildReportSectionTitle('BOUNDARIES'),
                  _buildBoundaryRow('North', 'South'),
                  const SizedBox(height: 12),
                  _buildBoundaryRow('East', 'West'),

                  const SizedBox(height: 20),
                  _buildReportSectionTitle('BUILDING (COMMON DETAILS)'),
                  _buildReportRow('Year of Construction', controller.sharedYearOfConstruction.text.isEmpty ? 'NA' : controller.sharedYearOfConstruction.text),
                  _buildReportRow('Renovation', controller.sharedRenovation.value),
                  _buildReportRow('Parking', controller.sharedParking.value),
                  _buildReportRow('Lift', controller.sharedLift.value),
                  _buildReportRow('Kitchen Type', controller.sharedKitchenType.value),
                  _buildReportRow('Rental Income', '${controller.sharedRentalMin.text} - ${controller.sharedRentalMax.text} (${controller.sharedRentalUnit.value})'),

                  const SizedBox(height: 20),
                  _buildReportSectionTitle('BUILDING DETAILS'),
                  const Row(
                    children: [
                      Expanded(flex: 2, child: Text('Floor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                      Expanded(flex: 3, child: Text('Accommodation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                      Expanded(flex: 3, child: Text('Structure', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                      Expanded(flex: 2, child: Text('Area', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                    ],
                  ),
                  const Divider(),
                  ...controller.floors.map((floor) {
                    final details = controller.floorDetails[floor]!;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: Text(floor, style: const TextStyle(fontSize: 10))),
                          Expanded(flex: 3, child: Text(details['accommodation'].value, style: const TextStyle(fontSize: 10))),
                          Expanded(flex: 3, child: Text(details['structure'].value, style: const TextStyle(fontSize: 10))),
                          Expanded(flex: 2, child: Text(details['coveredArea'].text.isEmpty ? '0' : details['coveredArea'].text, style: const TextStyle(fontSize: 10))),
                        ],
                      ),
                    );
                  }),
                  
                  const SizedBox(height: 20),
                  _buildReportSectionTitle('Market — Extra Fields'),
                  _buildReportRow('Market Rate (Client)', '${controller.sharedMarketRateClientMin.text} - ${controller.sharedMarketRateClientMax.text}'),
                  _buildReportRow('Market Rate (Dealer)', '${controller.sharedMarketRateDealerMin.text} - ${controller.sharedMarketRateDealerMax.text}'),
                  _buildReportRow('Market Rate (Market)', '${controller.sharedMarketRateMarketMin.text} - ${controller.sharedMarketRateMarketMax.text}'),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildReportSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }

  Widget _buildReportRow(String label, String value, {MainAxisAlignment alignment = MainAxisAlignment.spaceBetween}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: alignment,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
          Text(value, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildBoundaryRow(String side1, String side2) {
    return Row(
      children: [
        Expanded(child: _buildBoundaryBox(side1)),
        const SizedBox(width: 12),
        Expanded(child: _buildBoundaryBox(side2)),
      ],
    );
  }

  Widget _buildBoundaryBox(String side) {
    final data = controller.boundaryData[side]!;
    final asPerSite = data.asPerSite.text.isEmpty ? 'NA' : data.asPerSite.text;
    final length = data.length.text.isEmpty ? 'NA' : data.length.text;
    final photo = data.photo.value;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Side: $side', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 4),
                Text('Site: $asPerSite', style: const TextStyle(fontSize: 10, color: Colors.black54)),
                Text('Len: $length', style: const TextStyle(fontSize: 10, color: Colors.black54)),
              ],
            ),
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(4),
              image: photo != null ? DecorationImage(image: FileImage(photo), fit: BoxFit.cover) : null,
            ),
            child: photo == null ? const Center(child: Icon(Icons.camera_alt, size: 16, color: Colors.grey)) : null,
          ),
        ],
      ),
    );
  }
}

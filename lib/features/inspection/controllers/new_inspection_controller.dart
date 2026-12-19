import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:property/core/utils/image_picker_helper.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:property/core/routes/app_pages.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class BoundaryData {
  final TextEditingController asPerSite = TextEditingController();
  final TextEditingController length = TextEditingController();
  final Rx<File?> photo = Rx<File?>(null);
}

class NewInspectionController extends GetxController {
  // --- Map and Location ---
  GoogleMapController? mapController;
  final markers = <Marker>{}.obs;
  final currentMapPosition = const CameraPosition(target: LatLng(20.5937, 78.9629), zoom: 5).obs;

  // --- Bank Details ---
  final bankNameController = TextEditingController();
  final inspectionDate = Rx<DateTime?>(DateTime(2026, 3, 5));
  String get formattedDate => inspectionDate.value != null 
      ? DateFormat('dd-MM-yyyy').format(inspectionDate.value!) 
      : 'Select Date';

  // --- Owner / Borrower ---
  final ownerNameController = TextEditingController();
  final ownerPhoneController = TextEditingController();
  final personMetController = TextEditingController();

  // --- Property Details ---
  final addressController = TextEditingController();
  final natureOfProperty = 'Industrial'.obs;
  final natureOptions = ['Residential', 'Commercial', 'Industrial', 'Agriculture', 'Mixed', 'Institutional', 'N/A'];
  
  final vacantPlot = 'No'.obs;
  final vacantPlotOptions = ['No', 'Yes', 'N/A'];
  
  final widthOfRoad = 'More than 20ft'.obs;
  final widthOfRoadOptions = ['More than 20ft', '10ft - 20ft', 'Less than 10ft'];
  
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  
  final plotShape = 'Rectangle'.obs;
  final plotShapeOptions = ['Rectangle', 'Square', 'Irregular', 'Circular'];
  
  final dimensionUnit = 'ft'.obs;
  final dimensionUnitOptions = ['ft', 'm', 'yard'];
  
  final treatDecimalAsInches = false.obs;
  
  final lengthController = TextEditingController();
  final widthController = TextEditingController();
  
  final conversionUnit = 'sq ft'.obs;
  final conversionUnitOptions = ['sq ft', 'sq m', 'sq yard', 'acre'];
  
  final calculatedAreaController = TextEditingController();

  // --- Dynamic Additional Fields ---
  final bankAdditionalFields = <Map<String, TextEditingController>>[].obs;
  final ownerAdditionalFields = <Map<String, TextEditingController>>[].obs;
  final propertyAdditionalFields = <Map<String, TextEditingController>>[].obs;
  final boundaryAdditionalFields = <Map<String, TextEditingController>>[].obs;

  // --- Site Photos ---
  final sitePhotos = <File>[].obs;

  // --- Boundaries Details (N, S, E, W) ---
  final boundaryData = <String, BoundaryData>{
    'North': BoundaryData(),
    'South': BoundaryData(),
    'East': BoundaryData(),
    'West': BoundaryData(),
  }.obs;

  // --- Building Details (Floor Management) ---
  final floors = <String>['Basement', 'Stilt', 'GF', 'FF', 'SF', 'TF', '4th'].obs;
  final selectedFloorIndex = 2.obs; // Default to GF
  final isMultiStory = false.obs;
  
  // Floor-specific data
  final floorDetails = <String, Map<String, dynamic>>{}.obs;

  // Options for floor details
  final possessionOptions = <String>['Owner', 'Tenant', 'N/A'].obs;
  final conditionOptions = <String>['Excellent', 'Good', 'Average', 'Poor', 'Under Construction', 'Under Finishing', 'N/A'].obs;
  final structureOptions = <String>['RCC Framed', 'Load Bearing', 'Steel Frame', 'Wooden'].obs;
  final flooringOptions = <String>['Tiles', 'Marble', 'Wood', 'Cement', 'Pending', 'N/A'].obs;
  final accommodationOptions = <String>['Storage', 'Living', 'Commercial', 'Mixed'].obs;
  final doorWindowOptions = <String>['Wooden', 'Aluminium', 'Glass', 'UPVC', 'Pending', 'N/A'].obs;

  // --- Building - Shared / Market Section ---
  final sharedYearOfConstruction = TextEditingController();
  final sharedRenovation = 'No'.obs;
  final sharedParking = 'Covered'.obs;
  final sharedParkingOptions = <String>['Covered', 'Open', 'Not Present', 'N/A'].obs;
  final sharedLift = 'No'.obs;
  
  final sharedRentalUnit = 'Hundred'.obs;
  final sharedRentalMin = TextEditingController();
  final sharedRentalMax = TextEditingController();
  
  final sharedKitchenType = 'Modular'.obs;
  final sharedKitchenOptions = <String>['Modular', 'Semi Modular', 'Ordinary', 'N/A'].obs;
  
  final sharedMarketRateClientUnit = 'Hundred'.obs;
  final sharedMarketRateClientMin = TextEditingController();
  final sharedMarketRateClientMax = TextEditingController();
  
  final sharedMarketRateDealerUnit = 'Hundred'.obs;
  final sharedMarketRateDealerMin = TextEditingController();
  final sharedMarketRateDealerMax = TextEditingController();
  
  final sharedMarketRateMarketUnit = 'Hundred'.obs;
  final sharedMarketRateMarketMin = TextEditingController();
  final sharedMarketRateMarketMax = TextEditingController();

  final sharedDealers = <Map<String, TextEditingController>>[].obs;
  final sharedAdditionalFields = <Map<String, TextEditingController>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _checkLostData();
    _initializeFloors();
    addAdditionalField(propertyAdditionalFields);
    addDealer();
  }

  Future<void> _checkLostData() async {
    final XFile? lostFile = await ImagePickerHelper.handleLostData();
    if (lostFile != null) {
      sitePhotos.add(File(lostFile.path));
      Get.snackbar(
        'Photo Recovered', 
        'A photo was recovered from your last session',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _initializeFloors() {
    for (var floor in floors) {
      floorDetails[floor] = {
        'possession': 'Owner'.obs,
        'condition': 'Excellent'.obs,
        'structure': 'RCC Framed'.obs,
        'flooring': 'Tiles'.obs,
        'accommodation': 'Storage'.obs,
        'doorWindow': 'Wooden'.obs,
        'length': TextEditingController(),
        'breadth': TextEditingController(),
        'coveredArea': TextEditingController(),
        'unit': 'ft'.obs,
        'conversionUnit': 'sq ft'.obs,
        'remarks': TextEditingController(),
      };
    }
  }

  // --- Actions ---

  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar('Error', 'Location services are disabled.');
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar('Error', 'Location permissions are denied.');
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      Get.snackbar('Error', 'Location permissions are permanently denied.');
      return;
    } 

    try {
      Position position = await Geolocator.getCurrentPosition();
      latitudeController.text = position.latitude.toString();
      longitudeController.text = position.longitude.toString();
      
      final latLng = LatLng(position.latitude, position.longitude);
      
      // Update markers and camera
      markers.clear();
      markers.add(Marker(
        markerId: const MarkerId('current_location'),
        position: latLng,
        infoWindow: const InfoWindow(title: 'Property Location'),
      ));
      
      currentMapPosition.value = CameraPosition(target: latLng, zoom: 15);
      mapController?.animateCamera(CameraUpdate.newCameraPosition(currentMapPosition.value));
      
      Get.snackbar('Success', 'Coordinates updated');
    } catch (e) {
      Get.snackbar('Error', 'Failed to get location: $e');
    }
  }

  Future<void> pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: inspectionDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF8B1E1E), 
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      inspectionDate.value = picked;
    }
  }

  Future<void> takePhoto() async {
    try {
      final XFile? photo = await ImagePickerHelper.pickImageWithSourceSelection();
      if (photo != null) {
        sitePhotos.add(File(photo.path));
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to capture photo');
      print('Take photo error: $e');
    }
  }

  Future<void> captureBoundaryPhoto(String side) async {
    try {
      final XFile? photo = await ImagePickerHelper.pickImageWithSourceSelection();
      if (photo != null) {
        boundaryData[side]!.photo.value = File(photo.path);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to capture boundary photo');
      print('Capture boundary photo error: $e');
    }
  }

  void addAdditionalField(RxList<Map<String, TextEditingController>> list) {
    list.add({
      'label': TextEditingController(),
      'value': TextEditingController(),
    });
  }

  void removeAdditionalField(RxList<Map<String, TextEditingController>> list, int index) {
    list.removeAt(index);
  }

  void addFloor() {
    Get.defaultDialog(
      title: 'Add Floor',
      content: TextField(
        onSubmitted: (val) {
          if (val.isNotEmpty && !floors.contains(val)) {
            floors.add(val);
            floorDetails[val] = {
              'possession': 'Owner'.obs,
              'condition': 'Excellent'.obs,
              'structure': 'RCC Framed'.obs,
              'flooring': 'Tiles'.obs,
              'accommodation': 'Storage'.obs,
              'doorWindow': 'Wooden'.obs,
              'length': TextEditingController(),
              'breadth': TextEditingController(),
              'coveredArea': TextEditingController(),
              'unit': 'ft'.obs,
              'conversionUnit': 'sq ft'.obs,
              'remarks': TextEditingController(),
            };
            Get.back();
          }
        },
        decoration: const InputDecoration(hintText: 'Enter floor name (e.g. 5th)'),
      ),
    );
  }

  void selectFloor(int index) {
    selectedFloorIndex.value = index;
  }

  void addOption(RxList<String> options) {
    Get.defaultDialog(
      title: 'Add Option',
      content: TextField(
        onSubmitted: (val) {
          if (val.isNotEmpty && !options.contains(val)) {
            options.add(val);
            Get.back();
          }
        },
        decoration: const InputDecoration(hintText: 'Enter new option'),
      ),
    );
  }

  void addDealer() {
    sharedDealers.add({
      'name': TextEditingController(),
      'mobile': TextEditingController(),
    });
  }

  void removeDealer(int index) {
    sharedDealers.removeAt(index);
  }

  void clearShared() {
    sharedYearOfConstruction.clear();
    sharedRentalMin.clear();
    sharedRentalMax.clear();
    sharedMarketRateClientMin.clear();
    sharedMarketRateClientMax.clear();
    sharedMarketRateDealerMin.clear();
    sharedMarketRateDealerMax.clear();
    sharedMarketRateMarketMin.clear();
    sharedMarketRateMarketMax.clear();
    sharedDealers.clear();
    addDealer();
  }

  void saveInspection() {
    Get.snackbar(
      'Saved',
      'Inspection draft saved successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF8B1E1E),
      colorText: Colors.white,
    );
  }

  void saveAndPreview() {
    Get.toNamed(Routes.inspectionPreview);
  }

  void finalizeSave() {
    Get.snackbar(
      'Success',
      'Inspection report saved and finalized',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF8B1E1E),
      colorText: Colors.white,
    );
    Get.offAllNamed(Routes.dashboard);
  }
}

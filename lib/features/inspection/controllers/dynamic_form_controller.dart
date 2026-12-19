import 'dart:convert';
import 'package:get/get.dart';
import 'package:property/data/api_client.dart';
import 'package:image_picker/image_picker.dart';
import 'package:property/core/utils/image_picker_helper.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart' as dio;

class DynamicFormController extends GetxController {
  final int leadId;
  final ApiClient api = Get.find<ApiClient>();
  
  DynamicFormController({required this.leadId});

  final formFields = [].obs;
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  
  // To store field values: {field_name: value}
  final formData = <String, dynamic>{}.obs;
  // To store picked images: {field_name: XFile}
  final pickedImages = <String, XFile>{}.obs;

  final currentPosition = Rxn<Position>();

  @override
  void onInit() {
    super.onInit();
    _checkLostData();
    fetchFormStructure();
    _getCurrentLocation();
  }

  Future<void> _checkLostData() async {
    final XFile? lostFile = await ImagePickerHelper.handleLostData();
    if (lostFile != null) {
      // In dynamic forms, we don't know the field, so we just log it
      // or we could show a snackbar.
      print('Recovered lost photo: ${lostFile.path}');
      Get.snackbar(
        'Photo Recovered',
        'A photo was recovered. Please re-select the field to attach it.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> fetchFormStructure() async {
    isLoading.value = true;
    try {
      final response = await api.getLeadDetails(leadId);
      if (response.statusCode == 200) {
        formFields.value = response.data['data']['form_fields'];
        // Pre-fill if needed
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch form structure');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      currentPosition.value = position;
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> pickImage(String fieldName) async {
    try {
      final XFile? image = await ImagePickerHelper.pickImageWithSourceSelection();
      if (image != null) {
        pickedImages[fieldName] = image;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick image');
      print('Pick image error: $e');
    }
  }

  Future<void> submit() async {
    isSubmitting.value = true;
    try {
      // 🖼️ Convert XFiles to MultipartFiles for Dio
      List<dio.MultipartFile> imageFiles = [];
      for (var entry in pickedImages.entries) {
        imageFiles.add(await dio.MultipartFile.fromFile(
          entry.value.path, 
          filename: entry.value.name
        ));
        // Also add to formData to tell backend which field this image belongs to
        formData[entry.key] = entry.value.name; 
      }
      
      final response = await api.submitLead(
        leadId, 
        jsonEncode(formData), 
        lat: currentPosition.value?.latitude.toString(),
        long: currentPosition.value?.longitude.toString(),
        files: imageFiles.isNotEmpty ? imageFiles : null,
      );
      
      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Survey submitted successfully');
        Get.back();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to submit survey: $e');
    } finally {
      isSubmitting.value = false;
    }
  }
}

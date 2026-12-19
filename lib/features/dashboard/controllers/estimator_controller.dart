import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EstimatorController extends GetxController {
  // Unit Converter State
  final areaInputController = TextEditingController();
  final inputUnit = 'Sq ft'.obs;
  final List<String> units = ['Sq ft', 'Sq m', 'Sq yard', 'Acre', 'Hectare', 'Guntha'];

  // Dimensions mode
  final useDimensions = false.obs;
  final lengthController = TextEditingController();
  final widthController = TextEditingController();

  // Results
  final sqFeet = 0.0.obs;
  final sqMeter = 0.0.obs;
  final sqYard = 0.0.obs;
  final acre = 0.0.obs;
  final hectare = 0.0.obs;
  final guntha = 0.0.obs;

  // Conversion Factors (1 Unit = X Sq Ft)
  final Map<String, double> factors = {
    'Sq ft': 1.0,
    'Sq m': 10.7639,
    'Sq yard': 9.0,
    'Acre': 43560.0,
    'Hectare': 107639.1,
    'Guntha': 1089.0,
  };

  @override
  void onInit() {
    super.onInit();
    areaInputController.addListener(calculateConversion);
    lengthController.addListener(_calculateFromDimensions);
    widthController.addListener(_calculateFromDimensions);
  }

  void _calculateFromDimensions() {
    if (!useDimensions.value) return;
    double l = double.tryParse(lengthController.text) ?? 0.0;
    double w = double.tryParse(widthController.text) ?? 0.0;
    
    // Assume dimensions are in Sq Ft for the input area
    areaInputController.text = (l * w).toStringAsFixed(2);
    // Note: This triggers calculateConversion
  }

  void calculateConversion() {
    double input = double.tryParse(areaInputController.text) ?? 0.0;
    double inputInSqFt = input * (factors[inputUnit.value] ?? 1.0);

    sqFeet.value = inputInSqFt;
    sqMeter.value = inputInSqFt / factors['Sq m']!;
    sqYard.value = inputInSqFt / factors['Sq yard']!;
    acre.value = inputInSqFt / factors['Acre']!;
    hectare.value = inputInSqFt / factors['Hectare']!;
    guntha.value = inputInSqFt / factors['Guntha']!;
  }

  void setUnit(String? unit) {
    if (unit != null) {
      inputUnit.value = unit;
      calculateConversion();
    }
  }

  void toggleDimensions(bool value) {
    useDimensions.value = value;
    if (value) {
      _calculateFromDimensions();
    }
  }

  @override
  void onClose() {
    areaInputController.dispose();
    lengthController.dispose();
    widthController.dispose();
    super.onClose();
  }
}

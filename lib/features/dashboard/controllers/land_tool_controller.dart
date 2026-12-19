import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';

class LandToolController extends GetxController {
  // Tab Management
  final tabIndex = 0.obs;

  // --- Calculator Tab State ---
  final selectedState = 'Haryana'.obs;
  final states = [
    'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar', 'Chhattisgarh', 
    'Delhi', 'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh', 
    'Jammu & Kashmir', 'Jharkhand', 'Karnataka', 'Kerala', 'Madhya Pradesh', 
    'Maharashtra', 'Manipur', 'Meghalaya', 'Mizoram', 'Nagaland', 
    'Odisha', 'Punjab', 'Rajasthan', 'Sikkim', 'Tamil Nadu', 
    'Telangana', 'Tripura', 'Uttar Pradesh', 'Uttarakhand', 'West Bengal'
  ].obs;
  
  final searchController = TextEditingController();
  final filteredStates = <String>[].obs;

  final inputArea = TextEditingController();
  final inputUnit = 'sq ft'.obs;
  
  // Calculator Dimensions toggle
  final useDimensions = false.obs;
  final inputLength = TextEditingController();
  final inputWidth = TextEditingController();

  final sqMeter = 0.0.obs;
  final sqYard = 0.0.obs;
  final acre = 0.0.obs;
  final hectare = 0.0.obs;
  final guntha = 0.0.obs;
  final sqFeet = 0.0.obs;

  final bighaPucca = 0.0.obs;
  final bighaKachha = 0.0.obs;
  final biswaPucca = 0.0.obs;
  final biswaKachha = 0.0.obs;
  final kanal = 0.0.obs;
  final marla = 0.0.obs;
  final sarsai = 0.0.obs;

  // --- Valuation Tab State ---
  final clientName = TextEditingController();
  final propertyAddress = TextEditingController();
  final valuationDate = DateTime.now().obs;
  final isFetchingLocation = false.obs;
  
  // Land Details
  final isLandManual = false.obs;
  final landLength = TextEditingController();
  final landWidth = TextEditingController();
  final landDimensionUnit = 'Feet'.obs;
  final treatLandDecimalAsInches = true.obs;
  final landRate = TextEditingController();
  final landRateUnit = 'Sq ft'.obs;
  
  final calculatedLandArea = 0.0.obs;
  final totalLandValue = 0.0.obs;

  // Building Details
  final buildingFloors = <Map<String, dynamic>>[].obs;

  // Summary
  final totalBuildingValue = 0.0.obs;
  final totalDepreciationAmount = 0.0.obs;
  final totalDepreciatedBuildingValue = 0.0.obs;
  final netValue = 0.0.obs;

  // Market Valuation
  final realizedPercent = TextEditingController(text: '95');
  final distressedPercent = TextEditingController(text: '90');
  final realizedValue = 0.0.obs;
  final distressedValue = 0.0.obs;

  // --- Master Conversion Matrix ---
  final Map<String, double> unitFactors = {
    'Square Feet': 1.0,
    'Square Meter': 10.7639,
    'Square Yard': 9.0,
    'Are': 1076.39,
    'Acre': 43560.0,
    'Hectare': 107639.1,
    'Guntha': 1089.0,
    'Cent': 435.6,
    'Ground': 2400.0,
    'Kanal': 5445.0,
    'Marla': 272.25,
    'Sarsai': 30.25,
    'Bigha (Pucca)': 27225.0,
    'Bigha (Kachha)': 9075.0,
    'Biswa (Pucca)': 1361.25,
    'Biswa (Kachha)': 453.75,
    'Kattha': 720.0,
    'Chatak': 45.0,
    'Dhur (Bihar)': 68.0625,
    'Lecha': 144.0,
    'Ankanam': 72.0,
  };

  @override
  void onInit() {
    super.onInit();
    filteredStates.value = states;
    
    inputArea.addListener(_updateConversions);
    inputLength.addListener(_updateConversionsFromDimensions);
    inputWidth.addListener(_updateConversionsFromDimensions);
    
    landLength.addListener(_updateCalculations);
    landWidth.addListener(_updateCalculations);
    landRate.addListener(_updateCalculations);
    realizedPercent.addListener(_updateCalculations);
    distressedPercent.addListener(_updateCalculations);
    
    // Initial floor
    addBuildingFloor(name: 'Ground Floor');
  }

  void filterStates(String query) {
    if (query.isEmpty) {
      filteredStates.value = states;
    } else {
      filteredStates.value = states
          .where((s) => s.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }

  Future<void> fetchLocation() async {
    isFetchingLocation.value = true;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        propertyAddress.text = "Lat: ${position.latitude.toStringAsFixed(6)}, Long: ${position.longitude.toStringAsFixed(6)}";
      }
    } catch (e) {
      Get.snackbar('Error', 'Could not fetch location: $e');
    } finally {
      isFetchingLocation.value = false;
    }
  }

  void _updateCalculations() {
    _updateLandValuation();
    _calculateNetValue();
  }

  void _updateLandValuation() {
    double len = double.tryParse(landLength.text) ?? 0.0;
    double wid = double.tryParse(landWidth.text) ?? 0.0;
    double rate = double.tryParse(landRate.text) ?? 0.0;

    if (treatLandDecimalAsInches.value) {
      len = _convertDecimalToInches(len);
      wid = _convertDecimalToInches(wid);
    }

    double area = len * wid;
    calculatedLandArea.value = area;
    totalLandValue.value = area * rate;
  }

  double _convertDecimalToInches(double value) {
    int feet = value.floor();
    double fractionalPart = value - feet;
    double inches = (fractionalPart * 10).roundToDouble(); 
    return feet + (inches / 12);
  }

  void _calculateNetValue() {
    double buildingTotalValue = 0.0;
    double buildingTotalDep = 0.0;
    double buildingTotalNet = 0.0;

    for (var floor in buildingFloors) {
      final areaCtrl = floor['area'] as TextEditingController;
      final rateCtrl = floor['rate'] as TextEditingController;
      final ageCtrl = floor['age'] as TextEditingController;
      final depPCtrl = floor['depPercent'] as TextEditingController;

      double area = double.tryParse(areaCtrl.text) ?? 0.0;
      double rate = double.tryParse(rateCtrl.text) ?? 0.0;
      double age = double.tryParse(ageCtrl.text) ?? 0.0;
      double depP = double.tryParse(depPCtrl.text) ?? 0.0;

      double baseVal = area * rate;
      double depAmt = (baseVal * (depP / 100)) * age;
      double netValFloor = baseVal - depAmt;

      (floor['value'] as RxDouble).value = baseVal;
      (floor['depAmount'] as RxDouble).value = depAmt;
      (floor['depValue'] as RxDouble).value = netValFloor;

      buildingTotalValue += baseVal;
      buildingTotalDep += depAmt;
      buildingTotalNet += netValFloor;
    }

    totalBuildingValue.value = buildingTotalValue;
    totalDepreciationAmount.value = buildingTotalDep;
    totalDepreciatedBuildingValue.value = buildingTotalNet;
    
    netValue.value = totalLandValue.value + totalDepreciatedBuildingValue.value;
    _updateMarketValues();
  }

  void _updateMarketValues() {
    double rP = double.tryParse(realizedPercent.text) ?? 0.0;
    double dP = double.tryParse(distressedPercent.text) ?? 0.0;

    realizedValue.value = netValue.value * (rP / 100);
    distressedValue.value = netValue.value * (dP / 100);
  }

  void addBuildingFloor({String name = 'New Floor'}) {
    final areaCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    final depPCtrl = TextEditingController(text: '1.0');

    areaCtrl.addListener(_calculateNetValue);
    rateCtrl.addListener(_calculateNetValue);
    ageCtrl.addListener(_calculateNetValue);
    depPCtrl.addListener(_calculateNetValue);

    buildingFloors.add({
      'name': TextEditingController(text: name),
      'area': areaCtrl,
      'unit': 'sq ft',
      'rate': rateCtrl,
      'age': ageCtrl,
      'depPercent': depPCtrl,
      'value': 0.0.obs,
      'depAmount': 0.0.obs,
      'depValue': 0.0.obs,
    });
  }

  void removeBuildingFloor(int index) {
    if (buildingFloors.length > 1) {
      final floor = buildingFloors[index];
      (floor['name'] as TextEditingController).dispose();
      (floor['area'] as TextEditingController).dispose();
      (floor['rate'] as TextEditingController).dispose();
      (floor['age'] as TextEditingController).dispose();
      (floor['depPercent'] as TextEditingController).dispose();
      
      buildingFloors.removeAt(index);
      _calculateNetValue();
    }
  }

  // --- Conversion Logic ---
  static const double factorSqMeter = 10.7639;
  static const double factorSqYard = 9.0;
  static const double factorAcre = 43560.0;
  static const double factorHectare = 107639.1;
  static const double factorGuntha = 1089.0;

  // State-specific factors
  Map<String, Map<String, double>> get stateFactors => {
    'Haryana': {
      'Bigha (Pucca)': 27225.0,
      'Bigha (Kachha)': 9075.0,
      'Biswa (Pucca)': 1361.25,
      'Biswa (Kachha)': 453.75,
      'Kanal': 5445.0,
      'Marla': 272.25,
      'Sarsai': 30.25,
    },
    'Punjab': {
      'Kanal': 5445.0,
      'Marla': 272.25,
      'Biswa': 1361.25,
      'Bigha': 27225.0,
    },
    'Rajasthan': {
      'Bigha': 27225.0,
      'Biswa': 1361.25,
    },
    'Uttar Pradesh': {
      'Bigha': 27000.0,
      'Biswa': 1350.0,
      'Kanal': 5400.0,
    },
  };

  void _updateConversionsFromDimensions() {
    if (!useDimensions.value) return;
    double l = double.tryParse(inputLength.text) ?? 0.0;
    double w = double.tryParse(inputWidth.text) ?? 0.0;
    inputArea.text = (l * w).toStringAsFixed(2);
    _updateConversions();
  }

  void _updateConversions() {
    if (inputArea.text.isEmpty) { _resetConversions(); return; }
    double area = double.tryParse(inputArea.text) ?? 0.0;
    double areaInSqFt = 0.0;
    
    switch (inputUnit.value) {
      case 'sq ft': areaInSqFt = area; break;
      case 'sq m': areaInSqFt = area * factorSqMeter; break;
      case 'sq yard': areaInSqFt = area * factorSqYard; break;
      case 'acre': areaInSqFt = area * factorAcre; break;
      case 'hectare': areaInSqFt = area * factorHectare; break;
      case 'guntha': areaInSqFt = area * factorGuntha; break;
    }

    sqFeet.value = areaInSqFt;
    sqMeter.value = areaInSqFt / factorSqMeter;
    sqYard.value = areaInSqFt / factorSqYard;
    acre.value = areaInSqFt / factorAcre;
    hectare.value = areaInSqFt / factorHectare;
    guntha.value = areaInSqFt / factorGuntha;

    // Regional
    var factors = stateFactors[selectedState.value] ?? stateFactors['Haryana']!;
    bighaPucca.value = areaInSqFt / (factors['Bigha (Pucca)'] ?? factors['Bigha'] ?? 27225.0);
    bighaKachha.value = areaInSqFt / (factors['Bigha (Kachha)'] ?? 9075.0);
    biswaPucca.value = areaInSqFt / (factors['Biswa (Pucca)'] ?? factors['Biswa'] ?? 1361.25);
    biswaKachha.value = areaInSqFt / (factors['Biswa (Kachha)'] ?? 453.75);
    kanal.value = areaInSqFt / (factors['Kanal'] ?? 5445.0);
    marla.value = areaInSqFt / (factors['Marla'] ?? 272.25);
    sarsai.value = areaInSqFt / (factors['Sarsai'] ?? 30.25);
  }

  void _resetConversions() {
    sqFeet.value = 0; sqMeter.value = 0; sqYard.value = 0;
    acre.value = 0; hectare.value = 0; guntha.value = 0;
    bighaPucca.value = 0; bighaKachha.value = 0;
    biswaPucca.value = 0; biswaKachha.value = 0;
    kanal.value = 0; marla.value = 0; sarsai.value = 0;
  }

  void changeState(String state) {
    selectedState.value = state;
    _updateConversions();
    Get.back();
  }

  // --- Master Conversion Logic ---
  Map<String, double> getConvertedValuesFor(String unitName) {
    double baseInSqFt = unitFactors[unitName] ?? 1.0;
    Map<String, double> results = {};
    unitFactors.forEach((name, factor) {
      results[name] = baseInSqFt / factor;
    });
    return results;
  }

  // --- Export Logic ---

  Future<void> exportToExcel() async {
    final xls.Workbook workbook = xls.Workbook();
    final xls.Worksheet sheet = workbook.worksheets[0];
    
    // Styling
    xls.Style headerStyle = workbook.styles.add('headerStyle');
    headerStyle.bold = true;
    headerStyle.fontSize = 14;
    headerStyle.fontColor = '#8B1E1E';

    sheet.getRangeByName('A1').setText('LAND VALUATION REPORT');
    sheet.getRangeByName('A1').cellStyle = headerStyle;

    int r = 3;
    _setExcelRow(sheet, r++, 'Client Name', clientName.text);
    _setExcelRow(sheet, r++, 'Property Address', propertyAddress.text);
    _setExcelRow(sheet, r++, 'Valuation Date', DateFormat('dd MMM yyyy').format(valuationDate.value));
    
    r++;
    sheet.getRangeByIndex(r++, 1).setText('LAND DETAILS');
    sheet.getRangeByIndex(r-1, 1).cellStyle.bold = true;
    _setExcelRow(sheet, r++, 'Length x Width', '${landLength.text} x ${landWidth.text} ${landDimensionUnit.value}');
    _setExcelRow(sheet, r++, 'Calculated Area', '${calculatedLandArea.value.toStringAsFixed(2)} Sq Ft');
    _setExcelRow(sheet, r++, 'Rate (per Sq Ft)', 'Rs ${landRate.text}');
    _setExcelRow(sheet, r++, 'Total Land Value', 'Rs ${totalLandValue.value.toStringAsFixed(2)}');

    r++;
    sheet.getRangeByIndex(r++, 1).setText('BUILDING DETAILS');
    sheet.getRangeByIndex(r-1, 1).cellStyle.bold = true;
    for (var floor in buildingFloors) {
      String fName = (floor['name'] as TextEditingController).text;
      double fVal = (floor['depValue'] as RxDouble).value;
      _setExcelRow(sheet, r++, fName, 'Rs ${fVal.toStringAsFixed(2)}');
    }
    _setExcelRow(sheet, r++, 'Total Building Value (Dep)', 'Rs ${totalDepreciatedBuildingValue.value.toStringAsFixed(2)}');

    r++;
    sheet.getRangeByIndex(r++, 1).setText('SUMMARY');
    sheet.getRangeByIndex(r-1, 1).cellStyle.bold = true;
    _setExcelRow(sheet, r++, 'Net Property Value', 'Rs ${netValue.value.toStringAsFixed(2)}');
    _setExcelRow(sheet, r++, 'Realized Value (${realizedPercent.text}%)', 'Rs ${realizedValue.value.toStringAsFixed(2)}');
    _setExcelRow(sheet, r++, 'Distressed Value (${distressedPercent.text}%)', 'Rs ${distressedValue.value.toStringAsFixed(2)}');

    final List<int> bytes = await workbook.save();
    workbook.dispose();

    final String path = (await getApplicationDocumentsDirectory()).path;
    final String fileName = '$path/Land_Valuation_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final File file = File(fileName);
    await file.writeAsBytes(bytes, flush: true);

    OpenFilex.open(fileName);
    Get.snackbar('Download Success', 'Excel file saved and opened.');
  }

  void _setExcelRow(xls.Worksheet sheet, int row, String label, String value) {
    sheet.getRangeByIndex(row, 1).setText(label);
    sheet.getRangeByIndex(row, 2).setText(value);
  }

  Future<void> exportToPdf() async {
    final pdf = pw.Document();
    final NumberFormat nf = NumberFormat("#,##0.00");
    
    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) => [
          pw.Header(level: 0, child: pw.Text('LAND VALUATION REPORT', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold))),
          pw.SizedBox(height: 20),
          pw.Text('Client: ${clientName.text}'),
          pw.Text('Address: ${propertyAddress.text}'),
          pw.Text('Date: ${DateFormat('dd MMM yyyy').format(valuationDate.value)}'),
          pw.Divider(thickness: 2),
          
          pw.Text('Land Details', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.Bullet(text: 'Dimensions: ${landLength.text} x ${landWidth.text} ${landDimensionUnit.value}'),
          pw.Bullet(text: 'Area: ${nf.format(calculatedLandArea.value)} Sq Ft'),
          pw.Bullet(text: 'Rate: Rs ${landRate.text} per Sq Ft'),
          pw.Bullet(text: 'Value: Rs ${nf.format(totalLandValue.value)}'),
          pw.SizedBox(height: 10),

          pw.Text('Building Details', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.TableHelper.fromTextArray(
            headers: ['Floor', 'Area', 'Age', 'Net Value (Dep)'],
            data: buildingFloors.map((f) => [
              (f['name'] as TextEditingController).text,
              '${(f['area'] as TextEditingController).text} ${f['unit']}',
              '${(f['age'] as TextEditingController).text} yrs',
              'Rs ${nf.format((f['depValue'] as RxDouble).value)}'
            ]).toList(),
          ),
          pw.SizedBox(height: 10),
          pw.Text('Total Building Value (Dep): Rs ${nf.format(totalDepreciatedBuildingValue.value)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          
          pw.Divider(),
          pw.Text('FINAL SUMMARY', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Text('Net Property Value: Rs ${nf.format(netValue.value)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Text('Realized Value: Rs ${nf.format(realizedValue.value)}'),
          pw.Text('Distressed Value: Rs ${nf.format(distressedValue.value)}'),
        ],
      ),
    );

    final String path = (await getApplicationDocumentsDirectory()).path;
    final String fileName = '$path/Land_Valuation_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final File file = File(fileName);
    await file.writeAsBytes(await pdf.save());

    OpenFilex.open(fileName);
    Get.snackbar('Download Success', 'PDF file saved and opened.');
  }

  Future<void> exportToWord() async {
    // Generate a simple HTML based Word document which works well for basic formatting
    final NumberFormat nf = NumberFormat("#,##0.00");
    String htmlContent = """
    <html>
    <body>
      <h1 style='color: #8B1E1E;'>LAND VALUATION REPORT</h1>
      <p><b>Client Name:</b> ${clientName.text}</p>
      <p><b>Property Address:</b> ${propertyAddress.text}</p>
      <p><b>Date:</b> ${DateFormat('dd MMM yyyy').format(valuationDate.value)}</p>
      <hr>
      <h3>LAND DETAILS</h3>
      <ul>
        <li><b>Dimensions:</b> ${landLength.text} x ${landWidth.text} ${landDimensionUnit.value}</li>
        <li><b>Area:</b> ${nf.format(calculatedLandArea.value)} Sq Ft</li>
        <li><b>Total Land Value:</b> Rs ${nf.format(totalLandValue.value)}</li>
      </ul>
      <h3>BUILDING SUMMARY</h3>
      <p><b>Total Building Value (Dep):</b> Rs ${nf.format(totalDepreciatedBuildingValue.value)}</p>
      <hr>
      <h2>TOTAL VALUATION: Rs ${nf.format(netValue.value)}</h2>
      <p><b>Realized Market Value:</b> Rs ${nf.format(realizedValue.value)}</p>
      <p><b>Distressed Market Value:</b> Rs ${nf.format(distressedValue.value)}</p>
    </body>
    </html>
    """;

    final String path = (await getApplicationDocumentsDirectory()).path;
    final String fileName = '$path/Land_Valuation_${DateTime.now().millisecondsSinceEpoch}.doc';
    final File file = File(fileName);
    await file.writeAsString(htmlContent);

    OpenFilex.open(fileName);
    Get.snackbar('Download Success', 'Word (Doc) file saved and opened.');
  }

  @override
  void onClose() {
    inputArea.dispose();
    inputLength.dispose();
    inputWidth.dispose();
    searchController.dispose();
    landLength.dispose();
    landWidth.dispose();
    landRate.dispose();
    clientName.dispose();
    propertyAddress.dispose();
    realizedPercent.dispose();
    distressedPercent.dispose();
    for (var floor in buildingFloors) {
      (floor['name'] as TextEditingController).dispose();
      (floor['area'] as TextEditingController).dispose();
      (floor['rate'] as TextEditingController).dispose();
      (floor['age'] as TextEditingController).dispose();
      (floor['depPercent'] as TextEditingController).dispose();
    }
    super.onClose();
  }
}

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:property/data/api_client.dart';
import 'package:property/core/routes/app_pages.dart';
import 'package:property/core/services/location_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LoginController extends GetxController {
  final ApiClient api = Get.find<ApiClient>();
  final storage = const FlutterSecureStorage();
  
  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  bool _isDisposed = false;
  
  final isLoading = false.obs;
  final isPasswordVisible = false.obs;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void onClose() {
    _isDisposed = true;
    // Safely dispose only if not already disposed
    try {
      emailController.dispose();
      passwordController.dispose();
    } catch (_) {}
    super.onClose();
  }

  void togglePasswordVisibility() {
    if (_isDisposed) return;
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> login() async {
    if (_isDisposed) return;
    
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter email and password',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final response = await api.login(emailController.text, passwordController.text);
      
      if (_isDisposed) return; // Guard after async gap
      
      if (response.statusCode == 200) {
        String token = response.data['data']['token'];
        
        // Handle potentially nested user object
        var userData = response.data['data']['user'];
        String userIdStr;
        if (userData is Map) {
          userIdStr = (userData['id'] ?? userData['id_user'] ?? '0').toString();
        } else {
          userIdStr = userData.toString();
        }
        
        await storage.write(key: 'token', value: token);
        await storage.write(key: 'user_id', value: userIdStr);

        // Automatically start daily GPS KM tracking on login
        final locService = Get.isRegistered<LocationService>()
            ? Get.find<LocationService>()
            : Get.put(LocationService(), permanent: true);
        locService.ensureAutoTrackingStarted(silent: true);

        Get.snackbar('Success', _apiMessage(response.data) ?? 'Login successful',
            backgroundColor: Colors.green, colorText: Colors.white);
        Get.offAllNamed(Routes.dashboard);
      } else {
        Get.snackbar('Error', _apiMessage(response.data) ?? 'Login failed',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } on DioException catch (e) {
      if (_isDisposed) return;
      // Show the exact message returned by the API (e.g. "Credentials do not match")
      String errMsg = _apiMessage(e.response?.data) ?? '';
      if (errMsg.isEmpty) {
        switch (e.type) {
          case DioExceptionType.connectionTimeout:
          case DioExceptionType.receiveTimeout:
          case DioExceptionType.sendTimeout:
            errMsg = 'Request timed out. Please try again.';
            break;
          case DioExceptionType.connectionError:
            errMsg = 'Network error. Please check your connection.';
            break;
          default:
            errMsg = 'Login failed (${e.response?.statusCode ?? 'no response'}).';
        }
      }
      Get.snackbar('Error', errMsg,
          backgroundColor: Colors.red, colorText: Colors.white);
    } catch (e) {
      if (_isDisposed) return;
      Get.snackbar('Error', 'Something went wrong: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      if (!_isDisposed) {
        isLoading.value = false;
      }
    }
  }

  /// Extracts a human readable message from an API response body.
  /// Handles `{message: ...}` and Laravel validation `{errors: {field: [msg]}}`.
  String? _apiMessage(dynamic data) {
    if (data is! Map) return null;
    final errors = data['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      if (first != null) return first.toString();
    }
    final msg = data['message'];
    if (msg != null && msg.toString().trim().isNotEmpty) return msg.toString();
    return null;
  }
}

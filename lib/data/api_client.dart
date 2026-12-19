import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' as getx;

class ApiClient extends getx.GetxService {
  late Dio dio;
  final storage = const FlutterSecureStorage();
  
  // Update this to your local machine IP if testing on a real device
  // 10.0.2.2 is usually the localhost for Android Emulator
  // For iOS emulator or real device, use the actual IP of the machine
  final String baseUrl = 'https://primetechservice.in/api'; 

  Future<ApiClient> init() async {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));

    // Add interceptor to add token and full debug logging
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        String? token = await storage.read(key: 'token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        if (kDebugMode) {
          debugPrint('┌────────────────────────────────────────────────────────');
          debugPrint('│ 🚀 API REQUEST: [${options.method}] ${options.baseUrl}${options.path}');
          debugPrint('│ 🔑 Headers: ${options.headers}');
          if (options.queryParameters.isNotEmpty) {
            debugPrint('│ 🔍 Query: ${options.queryParameters}');
          }
          if (options.data != null) {
            try {
              if (options.data is Map || options.data is List) {
                debugPrint('│ 📦 Body: ${jsonEncode(options.data)}');
              } else {
                debugPrint('│ 📦 Body: ${options.data}');
              }
            } catch (_) {
              debugPrint('│ 📦 Body: ${options.data}');
            }
          }
          debugPrint('└────────────────────────────────────────────────────────');
        }

        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (kDebugMode) {
          debugPrint('┌────────────────────────────────────────────────────────');
          debugPrint('│ 📥 API RESPONSE: [${response.statusCode}] ${response.requestOptions.method} ${response.requestOptions.baseUrl}${response.requestOptions.path}');
          try {
            if (response.data is Map || response.data is List) {
              const encoder = JsonEncoder.withIndent('  ');
              debugPrint('│ 📄 Body:\n${encoder.convert(response.data)}');
            } else {
              debugPrint('│ 📄 Body: ${response.data}');
            }
          } catch (_) {
            debugPrint('│ 📄 Body: ${response.data}');
          }
          debugPrint('└────────────────────────────────────────────────────────');
        }
        return handler.next(response);
      },
      onError: (DioException e, handler) async {
        if (kDebugMode) {
          debugPrint('┌────────────────────────────────────────────────────────');
          debugPrint('│ ❌ API ERROR: [${e.response?.statusCode ?? 'NO_STATUS'}] ${e.requestOptions.method} ${e.requestOptions.baseUrl}${e.requestOptions.path}');
          debugPrint('│ ⚠️ Type: ${e.type}');
          debugPrint('│ 💬 Message: ${e.message}');
          if (e.error != null) {
            debugPrint('│ ❗ Raw Error: ${e.error}');
          }
          if (e.response?.data != null) {
            try {
              if (e.response!.data is Map || e.response!.data is List) {
                const encoder = JsonEncoder.withIndent('  ');
                debugPrint('│ 📄 Error Body:\n${encoder.convert(e.response!.data)}');
              } else {
                debugPrint('│ 📄 Error Body: ${e.response!.data}');
              }
            } catch (_) {
              debugPrint('│ 📄 Error Body: ${e.response!.data}');
            }
          }
          debugPrint('└────────────────────────────────────────────────────────');
        }

        if (e.response?.statusCode == 401) {
          // Don't redirect if:
          // 1. Already on the login screen (prevents TextEditingController disposal crash)
          // 2. The failing request IS the login request (wrong credentials = 401, not session expiry)
          final isLoginRoute = getx.Get.currentRoute == '/login';
          final isLoginRequest = e.requestOptions.path.contains('/login');
          
          if (!isLoginRoute && !isLoginRequest) {
            debugPrint('Session expired - redirecting to login');
            await storage.delete(key: 'token');
            getx.Get.offAllNamed('/login');
          }
        }
        return handler.next(e);
      },
    ));

    return this;
  }

  // --- Authentication ---
  Future<Response> login(String email, String password) async {
    return await dio.post('/login', data: {
      'email': email,
      'password': password,
    });
  }

  Future<Response> logout() async {
    return await dio.post('/logout');
  }

  // --- Valuation & Leads ---
  Future<Response> getAssignedLeads() async {
    return await dio.get('/assigned-leads');
  }

  Future<Response> getHistory() async {
    return await dio.get('/lead-history');
  }

  Future<Response> getLeadDetails(int id) async {
    return await dio.get('/lead-details/$id');
  }

  Future<Response> submitLead(int id, dynamic data, {String? lat, String? long, List<MultipartFile>? files}) async {
    FormData formData = FormData.fromMap({
      'data': data,
      if (lat != null) 'lat': lat,
      if (long != null) 'long': long,
      if (files != null) 'files[]': files,
    });
    return await dio.post('/submit-lead/$id', data: formData);
  }

  // --- Tracking & KM (Travel Log) ---
  Future<Response> startActivity({String? name}) async {
    return await dio.post('/activity/start', data: {'name': name});
  }

  Future<Response> endActivity() async {
    return await dio.post('/activity/end');
  }

  Future<Response> syncLocation(
    double lat,
    double long, {
    double? accuracy,
    String? recordedAt,
  }) async {
    return await dio.post('/sync-location', data: {
      'lat': lat.toString(),
      'long': long.toString(),
      if (accuracy != null) 'accuracy': accuracy,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  Future<Response> syncLocationsBatch(
    List<Map<String, dynamic>> points,
  ) async {
    return await dio.post('/sync-locations-batch', data: {
      'points': points,
    });
  }

  Future<Response> reportLocationOff() async {
    return await dio.post('/location-off');
  }

  Future<Response> getTrackingReport() async {
    return await dio.get('/tracking-report');
  }

  // --- Profile ---
  Future<Response> getProfile() async {
    return await dio.get('/profile');
  }

  // --- Attendance Management ---
  Future<Response> getTodayAttendance() async {
    return await dio.get('/attendance/today');
  }

  Future<Response> clockIn({double? lat, double? long}) async {
    return await dio.post('/attendance/clock-in', data: {
      if (lat != null) 'lat': lat,
      if (long != null) 'long': long,
    });
  }

  Future<Response> clockOut({double? lat, double? long, double? kmTravelled}) async {
    return await dio.post('/attendance/clock-out', data: {
      if (lat != null) 'lat': lat,
      if (long != null) 'long': long,
      if (kmTravelled != null) 'km_travelled': kmTravelled,
    });
  }

  Future<Response> startBreak({String breakType = 'Short Break'}) async {
    return await dio.post('/attendance/start-break', data: {
      'break_type': breakType,
    });
  }

  Future<Response> endBreak() async {
    return await dio.post('/attendance/end-break');
  }

  Future<Response> getAttendanceHistory() async {
    return await dio.get('/attendance');
  }

  // --- Salary & Payslips ---
  Future<Response> getSalary() async {
    return await dio.get('/salary');
  }

  // --- Leave Management ---
  Future<Response> getLeaveTypes() async {
    return await dio.get('/leave-types');
  }

  Future<Response> getLeaveApplications() async {
    return await dio.get('/leave-applications');
  }

  Future<Response> submitLeaveApplication({
    required int leaveTypeId,
    required String startDate,
    required String endDate,
    required String reason,
    String? attachment,
  }) async {
    return await dio.post('/leave-applications', data: {
      'leave_type_id': leaveTypeId,
      'start_date': startDate,
      'end_date': endDate,
      'reason': reason,
      if (attachment != null) 'attachment': attachment,
    });
  }
}

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart'; // เช็ค path ให้ตรงกับโปรเจกต์ของคุณ
import 'package:flutter/foundation.dart';
part 'auth_repository.g.dart';

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  // ฟังก์ชันเข้าสู่ระบบ
  Future<void> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      debugPrint('✅ Login Success: ${response.data}');
    } on DioException catch (e) {
      final errorMessage = e.response?.data['message'] ?? 'การเชื่อมต่อขัดข้อง';
      debugPrint('❌ Login Error: $errorMessage');
      throw Exception(errorMessage);
    }
  }

  // ฟังก์ชันสมัครสมาชิก
  Future<void> register(String email, String username, String password) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'email': email,
        'username': username,
        'password': password,
      });
      debugPrint('✅ Register Success: ${response.data}');
    } on DioException catch (e) {
      if (e.response?.data['errors'] != null) {
        final errors = e.response!.data['errors'] as List;
        final firstError = errors.first['message'];
        throw Exception(firstError);
      }
      throw Exception(e.response?.data['message'] ?? 'สมัครสมาชิกไม่สำเร็จ');
    }
  }
}

// 📍 สร้าง Riverpod Provider ด้วย Code Generation
@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  // ดึง dioProvider มาฉีดใส่ (Dependency Injection)
  return AuthRepository(ref.watch(dioProvider));
}
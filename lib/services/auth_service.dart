import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:airo_argus/models/login_request.dart';
import 'package:airo_argus/models/login_response.dart';

class AuthService {
  // Use 10.0.2.2 for Android emulator, localhost for iOS/Web
  // For simplicity, we can use a conditional or just point to localhost for now if running on web
  // If running on android emulator, use 10.0.2.2
  // We'll use a helper or just hardcode for now based on typical dev environment
  static const String _baseUrl = 'http://localhost:8080/argus';

  final Dio _dio = Dio()
    ..interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    );
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<LoginResponse> login(String correo, String password) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/auth/login',
        data: LoginRequest(correo: correo, password: password).toJson(),
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        await _saveUser(loginResponse);
        return loginResponse;
      } else {
        throw Exception('Failed to login: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null && e.response!.data is Map) {
        final errorMessage = e.response!.data['message'] ?? 'Error desconocido';
        throw Exception(errorMessage);
      }
      throw Exception('Error de conexión o servidor no disponible');
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }

  Future<void> _saveUser(LoginResponse user) async {
    await _storage.write(key: 'jwt_token', value: user.token);
    await _storage.write(key: 'user_data', value: jsonEncode(user.toJson()));
  }

  Future<LoginResponse?> getUser() async {
    final userData = await _storage.read(key: 'user_data');
    if (userData != null) {
      return LoginResponse.fromJson(jsonDecode(userData));
    }
    return null;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
    await _storage.delete(key: 'user_data');
  }
}

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:airo_argus/models/plan.dart';

class PlanService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String _baseUrl = 'http://localhost:8080/argus/planes';

  PlanService() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'jwt_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  Future<List<Plan>> getPlanes() async {
    try {
      final response = await _dio.get(_baseUrl);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Plan.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load planes');
      }
    } catch (e) {
      throw Exception('Error loading planes: $e');
    }
  }

  Future<void> createPlan(Plan plan) async {
    try {
      await _dio.post(_baseUrl, data: plan.toJson());
    } catch (e) {
      throw Exception('Error creating plan: $e');
    }
  }

  Future<void> updatePlan(Plan plan) async {
    try {
      // Assuming the API expects the ID in the URL for updates
      // If the ID is empty or new, it might be better to check, but usually update implies ID exists.
      await _dio.put('$_baseUrl/${plan.id}', data: plan.toJson());
    } catch (e) {
      throw Exception('Error updating plan: $e');
    }
  }
}

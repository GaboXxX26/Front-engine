import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:airo_argus/models/empresa.dart';

class EmpresaService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String _baseUrl = 'http://localhost:8080/argus/empresas';

  EmpresaService() {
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

  Future<List<Empresa>> getEmpresas() async {
    try {
      final response = await _dio.get(_baseUrl);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Empresa.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load empresas');
      }
    } catch (e) {
      throw Exception('Error loading empresas: $e');
    }
  }

  Future<void> createEmpresa(Empresa empresa) async {
    try {
      await _dio.post(_baseUrl, data: empresa.toJson());
    } catch (e) {
      throw Exception('Error creating empresa: $e');
    }
  }

  Future<void> updateEmpresa(Empresa empresa) async {
    try {
      await _dio.put('$_baseUrl/${empresa.id}', data: empresa.toJson());
    } catch (e) {
      throw Exception('Error updating empresa: $e');
    }
  }

  Future<void> deleteEmpresa(String id) async {
    try {
      await _dio.delete('$_baseUrl/$id');
    } catch (e) {
      throw Exception('Error deleting empresa: $e');
    }
  }
}

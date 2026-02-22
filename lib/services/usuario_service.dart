import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:airo_argus/models/usuario.dart';

class UsuarioService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String _baseUrl = 'http://localhost:8080/argus/usuarios';

  UsuarioService() {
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

  Future<List<Usuario>> getUsuarios() async {
    try {
      final response = await _dio.get(_baseUrl);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Usuario.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load usuarios');
      }
    } catch (e) {
      throw Exception('Error loading usuarios: $e');
    }
  }

  Future<void> createUsuario(Usuario usuario) async {
    try {
      await _dio.post(_baseUrl, data: usuario.toJson());
    } catch (e) {
      throw Exception('Error creating usuario: $e');
    }
  }

  Future<void> updateUsuario(Usuario usuario) async {
    try {
      await _dio.put('$_baseUrl/${usuario.id}', data: usuario.toJson());
    } catch (e) {
      throw Exception('Error updating usuario: $e');
    }
  }

  Future<void> deleteUsuario(String id) async {
    try {
      await _dio.delete('$_baseUrl/$id');
    } catch (e) {
      throw Exception('Error deleting usuario: $e');
    }
  }
}

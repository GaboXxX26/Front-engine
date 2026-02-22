import 'package:flutter/material.dart';
import 'package:airo_argus/services/auth_service.dart';
import 'package:airo_argus/models/login_response.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  LoginResponse? _user;
  bool _isLoading = false;
  String? _errorMessage;

  LoginResponse? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? get userRole => _user?.rol;

  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _authService.getUser();
      if (user != null) {
        _user = user;
      }
    } catch (e) {
      debugPrint('Auto-login error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String correo, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.login(correo, password);
      _user = response;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _authService.logout();
    _user = null;
    notifyListeners();
  }
}

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  final ApiService _apiService;
  User? _currentUser;
  String? _token;
  bool _isLoading = true;

  AuthService(this._apiService) {
    _initialize();
  }

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null && _currentUser != null;

  Future<void> _initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedToken = prefs.getString(AppConstants.tokenKey);
      final storedUser = prefs.getString(AppConstants.userDataKey);

      if (storedToken != null && storedUser != null) {
        _token = storedToken;
        _currentUser = User.fromJson(
          jsonDecode(storedUser) as Map<String, dynamic>,
        );
        _apiService.setAuthToken(_token!);
      }
    } catch (_) {
      // Clear corrupted data
      await _clearStoredAuth();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String phone, String password) async {
    final response = await _apiService.post(
      '/auth/login',
      {'phone': phone, 'password': password},
      requiresAuth: false,
    );

    final token = response['token'] as String?;
    final userData = response['user'] as Map<String, dynamic>?;

    if (token == null || userData == null) {
      throw Exception('로그인 응답이 올바르지 않습니다');
    }

    _token = token;
    _currentUser = User.fromJson(userData);
    _apiService.setAuthToken(_token!);
    await _persistAuth();
    notifyListeners();
  }

  Future<void> register({
    required String displayName,
    required String phone,
    required String password,
  }) async {
    final response = await _apiService.post(
      '/auth/register',
      {
        'displayName': displayName,
        'phone': phone,
        'password': password,
      },
      requiresAuth: false,
    );

    final token = response['token'] as String?;
    final userData = response['user'] as Map<String, dynamic>?;

    if (token == null || userData == null) {
      throw Exception('회원가입 응답이 올바르지 않습니다');
    }

    _token = token;
    _currentUser = User.fromJson(userData);
    _apiService.setAuthToken(_token!);
    await _persistAuth();
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _apiService.post('/auth/logout', {});
    } catch (_) {
      // Ignore errors on logout
    }
    _token = null;
    _currentUser = null;
    _apiService.clearAuthToken();
    await _clearStoredAuth();
    notifyListeners();
  }

  Future<void> updateProfile({
    String? displayName,
    String? statusMessage,
    String? profileImageUrl,
  }) async {
    final data = <String, dynamic>{};
    if (displayName != null) data['displayName'] = displayName;
    if (statusMessage != null) data['statusMessage'] = statusMessage;
    if (profileImageUrl != null) data['profileImageUrl'] = profileImageUrl;

    final response = await _apiService.put('/users/me', data);
    _currentUser = User.fromJson(response['user'] as Map<String, dynamic>);
    await _persistAuth();
    notifyListeners();
  }

  Future<void> _persistAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, _token!);
    await prefs.setString(
        AppConstants.userDataKey, jsonEncode(_currentUser!.toJson()));
  }

  Future<void> _clearStoredAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userDataKey);
  }
}

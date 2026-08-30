// lib/services/auth_service.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'jwt_token';
  static const _userKey = 'user_data';

  static final _authDio = Dio(
    BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  static Future<void> login(String email, String password) async {
    try {
      final response = await _authDio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      await _persistLoginResponse(response);
      debugPrint('[AuthService] Login successful.');
    } on DioException catch (e) {
      debugPrint('[AuthService] Login DioException: ${e.response?.statusCode} - ${e.response?.data}');
      rethrow;
    } catch (e) {
      debugPrint('[AuthService] Login Error: $e');
      rethrow;
    }
  }

  static Future<void> register(String name, String email, String password) async {
    try {
      final response = await _authDio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {'name': name, 'email': email, 'password': password},
      );
      // Backend returns the token on register, so just persist it!
      await _persistLoginResponse(response);
      debugPrint('[AuthService] Registration successful.');
    } on DioException catch (e) {
      debugPrint('REGISTER ERROR DETAILS: ${e.toString()}');
      debugPrint('Status Code: ${e.response?.statusCode}');
      debugPrint('Response Data: ${e.response?.data}');
      rethrow;
    } catch (e) {
      debugPrint('REGISTER ERROR DETAILS: ${e.toString()}');
      rethrow;
    }
  }

  static Future<void> _persistLoginResponse(Response<Map<String, dynamic>> response) async {
    final body = response.data;
    if (body == null) throw Exception('Unexpected server response.');

    final token = body['token']?.toString();
    if (token == null || token.isEmpty) throw Exception('No token received.');

    await saveToken(token);
    if (body['user'] != null) {
      await saveUser(User.fromJson(body['user'] as Map<String, dynamic>));
    }
  }

  // ── Storage Fallback Helper ────────────────────────────────────────────────
  
  static Future<void> _writeSecureData(String key, String value) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } else {
      try {
        await _storage.write(key: key, value: value);
      } catch (e) {
        debugPrint('[AuthService] _storage.write failed, falling back to SharedPreferences: $e');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(key, value);
      }
    }
  }

  static Future<String?> _readSecureData(String key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } else {
      try {
        return await _storage.read(key: key);
      } catch (e) {
        debugPrint('[AuthService] _storage.read failed, falling back to SharedPreferences: $e');
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString(key);
      }
    }
  }

  static Future<void> _deleteSecureData(String key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } else {
      try {
        await _storage.delete(key: key);
      } catch (e) {
        debugPrint('[AuthService] _storage.delete failed, falling back to SharedPreferences: $e');
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(key);
      }
    }
  }

  // ── JWT Token ─────────────────────────────────────────────────────────────

  static Future<void> saveToken(String token) async {
    try {
      await _writeSecureData(_tokenKey, token);
      debugPrint('[AuthService] Token saved successfully.');
    } catch (e, stackTrace) {
      debugPrint('[AuthService] Error saving token: $e\n$stackTrace');
    }
  }

  static Future<String?> getToken() async {
    try {
      final token = await _readSecureData(_tokenKey);
      debugPrint('[AuthService] Token read: ${token != null ? 'Found' : 'Not found'}');
      return token;
    } catch (e, stackTrace) {
      debugPrint('[AuthService] Error reading token: $e\n$stackTrace');
      return null;
    }
  }

  static Future<void> deleteToken() async {
    try {
      await _deleteSecureData(_tokenKey);
      debugPrint('[AuthService] Token deleted successfully.');
    } catch (e, stackTrace) {
      debugPrint('[AuthService] Error deleting token: $e\n$stackTrace');
    }
  }

  static Future<bool> isLoggedIn() async {
    try {
      final token = await getToken();
      final loggedIn = token != null && token.trim().isNotEmpty;
      debugPrint('[AuthService] isLoggedIn: $loggedIn');
      return loggedIn;
    } catch (e, stackTrace) {
      debugPrint('[AuthService] Error checking login status: $e\n$stackTrace');
      return false;
    }
  }

  static Future<String?> getUserId() async {
    try {
      final token = await getToken();
      if (token == null || token.trim().isEmpty) return null;

      final parts = token.split('.');
      if (parts.length != 3) return null;

      final normalizedPayload = base64.normalize(parts[1]);
      final payloadString = utf8.decode(base64Url.decode(normalizedPayload));
      final Map<String, dynamic> payloadMap = jsonDecode(payloadString);

      return payloadMap['userId']?.toString() ??
          payloadMap['id']?.toString() ??
          payloadMap['sub']?.toString();
    } catch (e) {
      return null;
    }
  }

  // ── User Data ─────────────────────────────────────────────────────────────

  static Future<void> saveUser(User user) async {
    try {
      await _writeSecureData(_userKey, jsonEncode(user.toJson()));
      debugPrint('[AuthService] User saved: ${user.email}');
    } catch (e, stackTrace) {
      debugPrint('[AuthService] Error saving user: $e\n$stackTrace');
    }
  }

  static Future<User?> getUser() async {
    try {
      final data = await _readSecureData(_userKey);
      if (data == null) return null;
      return User.fromJson(jsonDecode(data) as Map<String, dynamic>);
    } catch (e, stackTrace) {
      debugPrint('[AuthService] Error reading user: $e\n$stackTrace');
      return null;
    }
  }

  static Future<void> clearUser() async {
    try {
      await _deleteSecureData(_userKey);
      debugPrint('[AuthService] User data cleared.');
    } catch (e, stackTrace) {
      debugPrint('[AuthService] Error clearing user: $e\n$stackTrace');
    }
  }

  // ── Full Sign-Out ─────────────────────────────────────────────────────────

  static Future<void> logout() async {
    await deleteToken();
    await clearUser();
    debugPrint('[AuthService] Full logout complete.');
  }
}

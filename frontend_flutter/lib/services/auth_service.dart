import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import 'api_client.dart';

const _tokenKey = 'access_token';
const _userKey = 'user_json';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(dioProvider));
});

class AuthService {
  final Dio _dio;

  AuthService(this._dio);

  Future<LoginResponse> login(String email, String password) async {
    return _dio.postData(
      '/auth/login',
      data: {'email': email, 'password': password},
      parser: (data) => LoginResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> saveSession(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode({
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'role': user.role,
      'fornecedor_id': user.fornecedorId,
    }));
  }

  Future<({String token, UserModel user})?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final userJson = prefs.getString(_userKey);
    if (token == null || userJson == null) return null;
    return (
      token: token,
      user: UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>),
    );
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}

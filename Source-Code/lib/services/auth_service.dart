import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.householdId,
    this.role = 'member',
  });

  final int id;
  final String name;
  final String email;
  final int? householdId;
  final String role;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      householdId: json['householdId'] as int?,
      role: (json['role'] as String?) ?? 'member',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'householdId': householdId,
        'role': role,
      };
}

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AuthUser user;
}

class AuthService {
  AuthService({String? baseUrl})
      : baseUrl = baseUrl ?? 'http://localhost:3000/api';

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  final String baseUrl;

  Future<AuthSession?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final rawUser = prefs.getString(_userKey);
    if (token == null || rawUser == null) return null;

    try {
      final userMap = jsonDecode(rawUser) as Map<String, dynamic>;
      return AuthSession(token: token, user: AuthUser.fromJson(userMap));
    } catch (_) {
      return null;
    }
  }

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      }),
    );

    return _handleAuthResponse(response);
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    return _handleAuthResponse(response);
  }

  Future<void> logout({String? token}) async {
    if (token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {'Authorization': 'Bearer $token'},
        );
      } catch (_) {
        // Clear local session even if backend is unreachable.
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<AuthSession> _handleAuthResponse(http.Response response) async {
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      final data = decoded['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_userKey, jsonEncode(user.toJson()));

      return AuthSession(token: token, user: user);
    }

    throw Exception((decoded['message'] as String?) ?? 'Authentication failed');
  }
}

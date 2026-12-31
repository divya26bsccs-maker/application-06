import 'dart:convert';

import 'package:http/http.dart' as http;

class SpouseInvitation {
  const SpouseInvitation({
    required this.id,
    required this.email,
    required this.token,
    required this.status,
    required this.expiresAt,
  });

  final int id;
  final String email;
  final String token;
  final String status;
  final String expiresAt;

  factory SpouseInvitation.fromJson(Map<String, dynamic> json) {
    return SpouseInvitation(
      id: (json['id'] as int?) ?? 0,
      email: (json['email'] as String?) ?? '',
      token: (json['token'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'pending',
      expiresAt: (json['expiresAt'] as String?) ?? '',
    );
  }
}

class InvitationService {
  InvitationService({String? baseUrl})
      : baseUrl = baseUrl ?? 'http://localhost:3000/api';

  final String baseUrl;

  Future<SpouseInvitation> createInvitation({
    required String token,
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/invitations'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'email': email.trim()}),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      return SpouseInvitation.fromJson(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to create invitation');
  }

  Future<List<SpouseInvitation>> listInvitations(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/invitations'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      final list = (decoded['data'] as List<dynamic>?) ?? [];
      return list
          .map((item) => SpouseInvitation.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to load invitations');
  }

  Future<String> acceptInvitation({
    required String authToken,
    required String inviteToken,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/invitations/accept'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: jsonEncode({'token': inviteToken.trim()}),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      final data = decoded['data'] as Map<String, dynamic>;
      return (data['message'] as String?) ?? 'Joined shared household budget.';
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to accept invitation');
  }
}

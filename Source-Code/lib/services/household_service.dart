import 'dart:convert';

import 'package:http/http.dart' as http;

class HouseholdProfile {
  const HouseholdProfile({
    required this.id,
    required this.name,
    required this.currency,
    required this.membersCount,
    required this.monthlyIncome,
    required this.preferences,
  });

  final int id;
  final String name;
  final String currency;
  final int membersCount;
  final double monthlyIncome;
  final Map<String, dynamic> preferences;

  factory HouseholdProfile.fromJson(Map<String, dynamic> json) {
    return HouseholdProfile(
      id: (json['id'] as int?) ?? 0,
      name: (json['name'] as String?) ?? '',
      currency: (json['currency'] as String?) ?? 'INR',
      membersCount: (json['membersCount'] as int?) ?? 1,
      monthlyIncome: ((json['monthlyIncome'] as num?) ?? 0).toDouble(),
      preferences: (json['preferences'] as Map<String, dynamic>?) ?? {},
    );
  }
}

class HouseholdService {
  HouseholdService({String? baseUrl})
      : baseUrl = baseUrl ?? 'http://localhost:3000/api';

  final String baseUrl;

  Future<HouseholdProfile> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/household'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      return HouseholdProfile.fromJson(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to load household profile');
  }

  Future<HouseholdProfile> updateProfile({
    required String token,
    required String name,
    required String currency,
    required int membersCount,
    required double monthlyIncome,
    required Map<String, dynamic> preferences,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/household'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name.trim(),
        'currency': currency.trim().toUpperCase(),
        'membersCount': membersCount,
        'monthlyIncome': monthlyIncome,
        'preferences': preferences,
      }),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      return HouseholdProfile.fromJson(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to save household profile');
  }
}

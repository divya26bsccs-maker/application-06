import 'dart:convert';

import 'package:http/http.dart' as http;

class IncomeEntry {
  const IncomeEntry({
    required this.id,
    required this.sourceType,
    required this.amount,
    required this.description,
    required this.incomeDate,
    required this.isRecurring,
  });

  final int id;
  final String sourceType;
  final double amount;
  final String description;
  final String incomeDate;
  final bool isRecurring;

  factory IncomeEntry.fromJson(Map<String, dynamic> json) {
    return IncomeEntry(
      id: (json['id'] as int?) ?? 0,
      sourceType: (json['sourceType'] as String?) ?? 'salary',
      amount: ((json['amount'] as num?) ?? 0).toDouble(),
      description: (json['description'] as String?) ?? '',
      incomeDate: (json['incomeDate'] as String?) ?? '',
      isRecurring: (json['isRecurring'] as bool?) ?? false,
    );
  }
}

class IncomeService {
  IncomeService({String? baseUrl})
      : baseUrl = baseUrl ?? 'http://localhost:3000/api';

  final String baseUrl;

  Future<List<IncomeEntry>> listIncome(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/income'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      final list = (decoded['data'] as List<dynamic>?) ?? [];
      return list.map((e) => IncomeEntry.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to load income history');
  }

  Future<IncomeEntry> createIncome({
    required String token,
    required String sourceType,
    required double amount,
    required String description,
    required String incomeDate,
    required bool isRecurring,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/income'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'sourceType': sourceType,
        'amount': amount,
        'description': description,
        'incomeDate': incomeDate,
        'isRecurring': isRecurring,
      }),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      return IncomeEntry.fromJson(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to add income');
  }

  Future<IncomeEntry> updateIncome({
    required String token,
    required int id,
    required String sourceType,
    required double amount,
    required String description,
    required String incomeDate,
    required bool isRecurring,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/income/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'sourceType': sourceType,
        'amount': amount,
        'description': description,
        'incomeDate': incomeDate,
        'isRecurring': isRecurring,
      }),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      return IncomeEntry.fromJson(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to update income');
  }

  Future<void> deleteIncome({
    required String token,
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/income/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to delete income');
    }
  }
}

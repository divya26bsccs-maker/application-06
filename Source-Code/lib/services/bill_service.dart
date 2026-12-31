import 'dart:convert';

import 'package:http/http.dart' as http;

class FixedBill {
  const FixedBill({
    required this.id,
    required this.name,
    required this.billType,
    required this.amount,
    required this.dueDay,
    required this.frequency,
    required this.status,
    required this.reminderEnabled,
  });

  final int id;
  final String name;
  final String billType;
  final double amount;
  final int dueDay;
  final String frequency;
  final String status;
  final bool reminderEnabled;

  factory FixedBill.fromJson(Map<String, dynamic> json) {
    return FixedBill(
      id: (json['id'] as int?) ?? 0,
      name: (json['name'] as String?) ?? '',
      billType: (json['billType'] as String?) ?? 'other',
      amount: ((json['amount'] as num?) ?? 0).toDouble(),
      dueDay: (json['dueDay'] as int?) ?? 1,
      frequency: (json['frequency'] as String?) ?? 'monthly',
      status: (json['status'] as String?) ?? 'pending',
      reminderEnabled: (json['reminderEnabled'] as bool?) ?? true,
    );
  }
}

class BillService {
  BillService({String? baseUrl})
      : baseUrl = baseUrl ?? 'http://localhost:3000/api';

  final String baseUrl;

  Future<List<FixedBill>> listBills(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/bills'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      final list = (decoded['data'] as List<dynamic>?) ?? [];
      return list.map((e) => FixedBill.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to load bills');
  }

  Future<FixedBill> createBill({
    required String token,
    required String name,
    required String billType,
    required double amount,
    required int dueDay,
    required String frequency,
    required bool reminderEnabled,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bills'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name.trim(),
        'billType': billType,
        'amount': amount,
        'dueDay': dueDay,
        'frequency': frequency,
        'reminderEnabled': reminderEnabled,
      }),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      return FixedBill.fromJson(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to add bill');
  }

  Future<void> updateStatus({
    required String token,
    required int id,
    required String status,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/bills/$id/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to update bill status');
    }
  }

  Future<void> deleteBill({
    required String token,
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/bills/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to delete bill');
    }
  }
}

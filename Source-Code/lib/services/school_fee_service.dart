import 'dart:convert';

import 'package:http/http.dart' as http;

class SchoolFeeRecord {
  const SchoolFeeRecord({
    required this.id,
    required this.childName,
    required this.feeType,
    required this.term,
    required this.academicYear,
    required this.amount,
    required this.dueDate,
    required this.status,
    required this.notes,
  });

  final int id;
  final String childName;
  final String feeType;
  final String term;
  final String academicYear;
  final double amount;
  final String dueDate;
  final String status;
  final String notes;

  factory SchoolFeeRecord.fromJson(Map<String, dynamic> json) {
    return SchoolFeeRecord(
      id: (json['id'] as int?) ?? 0,
      childName: (json['childName'] as String?) ?? '',
      feeType: (json['feeType'] as String?) ?? 'tuition',
      term: (json['term'] as String?) ?? 'term_1',
      academicYear: (json['academicYear'] as String?) ?? '',
      amount: ((json['amount'] as num?) ?? 0).toDouble(),
      dueDate: (json['dueDate'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'pending',
      notes: (json['notes'] as String?) ?? '',
    );
  }
}

class SchoolFeeSummary {
  const SchoolFeeSummary({
    required this.totalFees,
    required this.totalPaid,
    required this.totalPending,
  });

  final double totalFees;
  final double totalPaid;
  final double totalPending;

  factory SchoolFeeSummary.fromJson(Map<String, dynamic> json) {
    return SchoolFeeSummary(
      totalFees: ((json['totalFees'] as num?) ?? 0).toDouble(),
      totalPaid: ((json['totalPaid'] as num?) ?? 0).toDouble(),
      totalPending: ((json['totalPending'] as num?) ?? 0).toDouble(),
    );
  }
}

class SchoolFeeResponse {
  const SchoolFeeResponse({required this.items, required this.summary});

  final List<SchoolFeeRecord> items;
  final SchoolFeeSummary summary;
}

class SchoolFeeService {
  SchoolFeeService({String? baseUrl})
      : baseUrl = baseUrl ?? 'http://localhost:3000/api';

  final String baseUrl;

  Future<SchoolFeeResponse> fetchSchoolFees({
    required String token,
    String? academicYear,
  }) async {
    final uri = academicYear != null && academicYear.trim().isNotEmpty
        ? Uri.parse('$baseUrl/school-fees?academicYear=${Uri.encodeQueryComponent(academicYear.trim())}')
        : Uri.parse('$baseUrl/school-fees');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      final data = decoded['data'] as Map<String, dynamic>;
      final list = (data['items'] as List<dynamic>?) ?? [];
      return SchoolFeeResponse(
        items: list.map((e) => SchoolFeeRecord.fromJson(e as Map<String, dynamic>)).toList(),
        summary: SchoolFeeSummary.fromJson((data['summary'] as Map<String, dynamic>?) ?? {}),
      );
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to load school fees');
  }

  Future<void> createSchoolFee({
    required String token,
    required String childName,
    required String feeType,
    required String term,
    required String academicYear,
    required double amount,
    required String dueDate,
    String notes = '',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/school-fees'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'childName': childName.trim(),
        'feeType': feeType,
        'term': term,
        'academicYear': academicYear.trim(),
        'amount': amount,
        'dueDate': dueDate.trim(),
        'notes': notes.trim(),
      }),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to add school fee');
    }
  }

  Future<void> updateStatus({
    required String token,
    required int id,
    required String status,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/school-fees/$id/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to update fee status');
    }
  }

  Future<void> deleteSchoolFee({
    required String token,
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/school-fees/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to delete school fee');
    }
  }
}

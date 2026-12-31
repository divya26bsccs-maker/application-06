import 'dart:convert';

import 'package:http/http.dart' as http;

class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.budgetLimit,
  });

  final int id;
  final String name;
  final String icon;
  final String color;
  final double budgetLimit;

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) {
    return ExpenseCategory(
      id: (json['id'] as int?) ?? 0,
      name: (json['name'] as String?) ?? '',
      icon: (json['icon'] as String?) ?? 'category',
      color: (json['color'] as String?) ?? '#6B21A8',
      budgetLimit: ((json['budgetLimit'] as num?) ?? 0).toDouble(),
    );
  }
}

class CategoryService {
  CategoryService({String? baseUrl})
      : baseUrl = baseUrl ?? 'http://localhost:3000/api';

  final String baseUrl;

  Future<List<ExpenseCategory>> listCategories(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      final list = (decoded['data'] as List<dynamic>?) ?? [];
      return list
          .map((item) => ExpenseCategory.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to load categories');
  }

  Future<ExpenseCategory> createCategory({
    required String token,
    required String name,
    required String icon,
    required String color,
    required double budgetLimit,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name.trim(),
        'icon': icon,
        'color': color,
        'budgetLimit': budgetLimit,
      }),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      return ExpenseCategory.fromJson(decoded['data'] as Map<String, dynamic>);
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to create category');
  }

  Future<void> deleteCategory({
    required String token,
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/categories/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to delete category');
    }
  }
}

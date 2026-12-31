import 'dart:convert';

import 'package:http/http.dart' as http;

class GroceryItem {
  const GroceryItem({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.totalCost,
    required this.store,
    required this.purchaseDate,
    required this.isShoppingList,
    required this.purchased,
  });

  final int id;
  final String itemName;
  final double quantity;
  final double unitPrice;
  final double totalCost;
  final String store;
  final String purchaseDate;
  final bool isShoppingList;
  final bool purchased;

  factory GroceryItem.fromJson(Map<String, dynamic> json) {
    return GroceryItem(
      id: (json['id'] as int?) ?? 0,
      itemName: (json['itemName'] as String?) ?? '',
      quantity: ((json['quantity'] as num?) ?? 1).toDouble(),
      unitPrice: ((json['unitPrice'] as num?) ?? 0).toDouble(),
      totalCost: ((json['totalCost'] as num?) ?? 0).toDouble(),
      store: (json['store'] as String?) ?? '',
      purchaseDate: (json['purchaseDate'] as String?) ?? '',
      isShoppingList: (json['isShoppingList'] as bool?) ?? false,
      purchased: (json['purchased'] as bool?) ?? true,
    );
  }
}

class GrocerySummary {
  const GrocerySummary({
    required this.monthlyLimit,
    required this.totalSpent,
    required this.remainingBudget,
  });

  final double monthlyLimit;
  final double totalSpent;
  final double remainingBudget;

  factory GrocerySummary.fromJson(Map<String, dynamic> json) {
    return GrocerySummary(
      monthlyLimit: ((json['monthlyLimit'] as num?) ?? 8000).toDouble(),
      totalSpent: ((json['totalSpent'] as num?) ?? 0).toDouble(),
      remainingBudget: ((json['remainingBudget'] as num?) ?? 8000).toDouble(),
    );
  }
}

class GroceryResponse {
  const GroceryResponse({required this.items, required this.summary});

  final List<GroceryItem> items;
  final GrocerySummary summary;
}

class GroceryService {
  GroceryService({String? baseUrl})
      : baseUrl = baseUrl ?? 'http://localhost:3000/api';

  final String baseUrl;

  Future<GroceryResponse> fetchGroceries(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/groceries'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      final data = decoded['data'] as Map<String, dynamic>;
      final list = (data['items'] as List<dynamic>?) ?? [];
      return GroceryResponse(
        items: list.map((e) => GroceryItem.fromJson(e as Map<String, dynamic>)).toList(),
        summary: GrocerySummary.fromJson((data['summary'] as Map<String, dynamic>?) ?? {}),
      );
    }
    throw Exception((decoded['message'] as String?) ?? 'Failed to load groceries');
  }

  Future<void> createGrocery({
    required String token,
    required String itemName,
    required double quantity,
    required double unitPrice,
    required String store,
    required String purchaseDate,
    required bool isShoppingList,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/groceries'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'itemName': itemName.trim(),
        'quantity': quantity,
        'unitPrice': unitPrice,
        'store': store.trim(),
        'purchaseDate': purchaseDate,
        'isShoppingList': isShoppingList,
      }),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to add grocery item');
    }
  }

  Future<void> togglePurchased({
    required String token,
    required int id,
    required bool purchased,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/groceries/$id/purchased'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'purchased': purchased}),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to update grocery item');
    }
  }

  Future<void> deleteGrocery({
    required String token,
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/groceries/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (!(response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true)) {
      throw Exception((decoded['message'] as String?) ?? 'Failed to delete grocery item');
    }
  }
}

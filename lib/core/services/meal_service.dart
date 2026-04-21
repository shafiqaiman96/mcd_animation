import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../shared/models/category_model.dart';
import '../../shared/models/product_model.dart';

class MealService {
  const MealService();

  static const _base = 'https://www.themealdb.com/api/json/v1/1';

  /// Returns up to [limit] meals filtered by [category] name (e.g. "Beef").
  Future<List<ProductModel>> fetchMealsByCategory(
    String category, {
    int limit = 9,
  }) async {
    final uri = Uri.parse(
      '$_base/filter.php?c=${Uri.encodeComponent(category)}',
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) return [];

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = (data['meals'] as List<dynamic>?) ?? [];

    return meals.take(limit).map((m) {
      return ProductModel(
        id: m['idMeal'] as String,
        name: m['strMeal'] as String,
        price: _mockPrice(m['idMeal'] as String),
        icon: Icons.lunch_dining,
        imageUrl: '${m['strMealThumb']}/preview',
      );
    }).toList();
  }

  /// Fetches all meal categories from TheMealDB.
  Future<List<CategoryModel>> fetchCategories() async {
    final uri = Uri.parse('$_base/categories.php');
    final response = await http.get(uri);
    if (response.statusCode != 200) return [];

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final cats = (data['categories'] as List<dynamic>?) ?? [];

    return cats.map<CategoryModel>((c) {
      return CategoryModel(
        id: c['idCategory'] as String,
        name: c['strCategory'] as String,
        icon: Icons.lunch_dining,
        color: const Color(0xFFF2F2F2),
        imageUrl: c['strCategoryThumb'] as String?,
      );
    }).toList();
  }

  /// Deterministic mock price from meal id so prices don't flicker on rebuild.
  static double _mockPrice(String id) {
    final seed = int.tryParse(id.substring(id.length - 3)) ?? 399;
    return 1.99 + (seed % 500) / 100;
  }
}

import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../core/services/meal_service.dart';
import '../../shared/models/category_model.dart';
import '../../shared/models/order_item_model.dart';
import '../../shared/models/product_model.dart';

class CategoryController extends ChangeNotifier {
  CategoryController({
    required CategoryModel initialCategory,
    required List<OrderItemModel> initialOrderItems,
    MealService? mealService,
  }) : _mealService = mealService ?? const MealService(),
       _selectedCategory = initialCategory,
       _orderItems = List.of(initialOrderItems);

  final MealService _mealService;
  final List<OrderItemModel> _orderItems;

  CategoryModel _selectedCategory;
  List<ProductModel> _products = [];
  bool _loading = true;

  UnmodifiableListView<OrderItemModel> get orderItems =>
      UnmodifiableListView(_orderItems);
  UnmodifiableListView<ProductModel> get products => UnmodifiableListView(_products);
  CategoryModel get selectedCategory => _selectedCategory;
  bool get loading => _loading;
  double get total => _orderItems.fold(0.0, (sum, item) => sum + item.total);

  Future<void> loadInitial() => selectCategory(_selectedCategory);

  Future<void> selectCategory(CategoryModel category) async {
    _selectedCategory = category;
    _loading = true;
    notifyListeners();

    final results = await _mealService.fetchMealsByCategory(category.name);
    _products = results;
    _loading = false;
    notifyListeners();
  }

  void addToCart(OrderItemModel item) {
    final index = _orderItems.indexWhere((orderItem) => orderItem.id == item.id);
    if (index >= 0) {
      _orderItems[index].quantity += item.quantity;
    } else {
      _orderItems.add(item);
    }
    notifyListeners();
  }

  void updateQuantity(OrderItemModel item, int delta) {
    final index = _orderItems.indexWhere((orderItem) => orderItem.id == item.id);
    if (index < 0) return;

    final newQuantity = (_orderItems[index].quantity + delta).clamp(0, 99);
    if (newQuantity == 0) {
      _orderItems.removeAt(index);
    } else {
      _orderItems[index].quantity = newQuantity;
    }
    notifyListeners();
  }
}
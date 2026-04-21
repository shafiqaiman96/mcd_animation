import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../core/services/meal_service.dart';
import '../../shared/models/category_model.dart';
import '../../shared/models/order_item_model.dart';
import '../../shared/models/product_model.dart';

class HomeController extends ChangeNotifier {
  HomeController({MealService? mealService})
    : _mealService = mealService ?? const MealService();

  final MealService _mealService;

  final List<OrderItemModel> _orderItems = [];
  List<CategoryModel> _categories = [];
  List<ProductModel> _products = [];
  CategoryModel? _selectedCategory;
  bool _categoriesLoading = true;
  bool _productsLoading = false;

  UnmodifiableListView<CategoryModel> get categories =>
      UnmodifiableListView(_categories);
  UnmodifiableListView<ProductModel> get products => UnmodifiableListView(_products);
  UnmodifiableListView<OrderItemModel> get orderItems =>
      UnmodifiableListView(_orderItems);
  CategoryModel? get selectedCategory => _selectedCategory;
  bool get categoriesLoading => _categoriesLoading;
  bool get productsLoading => _productsLoading;
  double get total => _orderItems.fold(0.0, (sum, item) => sum + item.total);

  Future<void> loadCategories() async {
    final categories = await _mealService.fetchCategories();
    _categories = categories.take(6).toList();
    _categoriesLoading = false;
    notifyListeners();
  }

  Future<void> selectCategory(CategoryModel category) async {
    _selectedCategory = category;
    _products = [];
    _productsLoading = true;
    notifyListeners();

    final results = await _mealService.fetchMealsByCategory(category.name);
    _products = results;
    _productsLoading = false;
    notifyListeners();
  }

  void clearSelectedCategory() {
    _selectedCategory = null;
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
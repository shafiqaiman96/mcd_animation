import 'package:flutter/material.dart';

class ProductModel {
  final String id;
  final String name;
  final double price;
  final IconData icon;
  final String? categoryId;
  final String? imageUrl;

  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
    this.categoryId,
    this.imageUrl,
  });
}

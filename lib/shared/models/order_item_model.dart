import 'package:flutter/material.dart';

class OrderItemModel {
  final String id;
  final String name;
  final double price;
  final IconData icon;
  final String? imageUrl;
  int quantity;

  OrderItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
    this.imageUrl,
    this.quantity = 1,
  });

  double get total => price * quantity;
}

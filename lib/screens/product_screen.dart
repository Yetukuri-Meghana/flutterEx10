// lib/screens/product_screen.dart (or dashboard_screen.dart)
import 'package:flutter/material.dart';

class ProductScreen extends StatelessWidget {
  final String userId;
  const ProductScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    // Use userId to fetch profile if needed
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      body: Center(child: Text('Welcome user: $userId')),
    );
  }
}
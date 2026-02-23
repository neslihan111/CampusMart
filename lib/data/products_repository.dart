import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/product.dart';

class ProductsRepository {
  const ProductsRepository();

  Future<List<Product>> loadProducts() async {
    final jsonString = await rootBundle.loadString('assets/products.json');
    final List data = json.decode(jsonString);

    return data.map((e) => Product.fromJson(e)).toList();
  }
}

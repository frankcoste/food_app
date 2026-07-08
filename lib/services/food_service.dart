import 'dart:convert';
import 'package:flutter/services.dart';
import '../Models/product_model.dart';

class FoodService {
  Future<List<ProductModel>> loadFoodItems() async {
    try {
      final jsonString = await rootBundle.loadString('lib/data/data.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => ProductModel.fromJson(json)).toList();
    } catch (e) {
      // Retorna una lista vacía si hay algún problema con los assets
      print('Error loading food items from data.json: $e');
      return [];
    }
  }
}

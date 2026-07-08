// To parse this JSON data, do
//
//     final productModel = productModelFromJson(jsonString);

import 'dart:convert';

ProductModel productModelFromJson(String str) =>
    ProductModel.fromJson(json.decode(str));

String productModelToJson(ProductModel data) => json.encode(data.toJson());

class ProductModel {
  final String name;
  final String description;
  final String imagePath;
  final double price;
  final String category;
  final List<AvailableAddon> availableAddons;

  ProductModel({
    required this.name,
    required this.description,
    required this.imagePath,
    required this.price,
    required this.category,
    required this.availableAddons,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    name: json["name"],
    description: json["description"],
    imagePath: json["imagePath"],
    price: json["price"]?.toDouble(),
    category: json["category"],
    availableAddons: List<AvailableAddon>.from(
      json["availableAddons"].map((x) => AvailableAddon.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "description": description,
    "imagePath": imagePath,
    "price": price,
    "category": category,
    "availableAddons": List<dynamic>.from(
      availableAddons.map((x) => x.toJson()),
    ),
  };
}

class AvailableAddon {
  final String name;
  final double price;

  AvailableAddon({required this.name, required this.price});

  factory AvailableAddon.fromJson(Map<String, dynamic> json) =>
      AvailableAddon(name: json["name"], price: json["price"]?.toDouble());

  Map<String, dynamic> toJson() => {"name": name, "price": price};
}

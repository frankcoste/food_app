import 'package:flutter/material.dart';
import '../../Models/product_model.dart';
import '../../services/food_service.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_customization_sheet.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final FoodService _foodService = FoodService();
  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  bool _isLoading = true;
  String _selectedCategory = 'burgers'; // Valor por defecto

  // Mapeo de categorías del UI a las del JSON
  final List<Map<String, dynamic>> _categories = [
    {'label': 'Burgers', 'key': 'burgers', 'icon': Icons.lunch_dining_rounded},
    {'label': 'Salad', 'key': 'salads', 'icon': Icons.spa_outlined},
    {'label': 'Deserts', 'key': 'desserts', 'icon': Icons.cake_outlined},
    {'label': 'sides', 'key': 'sides', 'icon': Icons.restaurant_outlined},
    {'label': 'drink', 'key': 'drinks', 'icon': Icons.local_drink_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final items = await _foodService.loadFoodItems();
    setState(() {
      _allProducts = items;
      _filteredProducts = items;
      _isLoading = false;
      _filterItems();
    });
  }

  void _filterItems() {
    setState(() {
      _filteredProducts = _allProducts.where((product) {
        return product.category.toLowerCase() ==
            _selectedCategory.toLowerCase();
      }).toList();
    });
  }

  void _showCustomizationSheet(ProductModel product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductCustomizationSheet(product: product),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF121212) : Colors.grey.shade50;
    final cardBg = isDark ? Colors.grey.shade900 : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtleTextColor = isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: cardBg,
        title: Text(
          'Explorar Menú',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        elevation: 0,
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Pestañas de categorías
          SizedBox(
            height: 55,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category['key'];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = category['key'];
                      _filterItems();
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 12, bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.orange.shade800 : cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: isSelected
                          ? null
                          : Border.all(color: borderColor, width: 1.5),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: Colors.orange.shade800.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          category['icon'],
                          color: isSelected ? Colors.white : subtleTextColor,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          category['label'],
                          style: TextStyle(
                            color: isSelected ? Colors.white : textColor,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Lista / Grid de productos
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.no_meals_rounded,
                          size: 64,
                          color: isDark
                              ? Colors.grey.shade700
                              : Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No se encontraron platos en esta categoría',
                          style: TextStyle(
                            color: subtleTextColor,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];

                      return ProductCard(
                        product: product,
                        onTap: () => _showCustomizationSheet(product),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

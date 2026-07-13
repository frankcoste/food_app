import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Models/product_model.dart';
import '../providers/cart_provider.dart';

class ProductCustomizationSheet extends StatefulWidget {
  final ProductModel product;

  const ProductCustomizationSheet({super.key, required this.product});

  @override
  State<ProductCustomizationSheet> createState() =>
      _ProductCustomizationSheetState();
}

class _ProductCustomizationSheetState extends State<ProductCustomizationSheet> {
  final List<AvailableAddon> _selectedAddons = [];

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    double productTotal =
        product.price +
        _selectedAddons.fold(0.0, (sum, addon) => sum + addon.price);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? Colors.grey.shade900 : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtleTextColor = isDark ? Colors.grey.shade400 : Colors.grey;
    final placeholderBg = isDark ? Colors.grey.shade800 : Colors.grey.shade200;
    final dragHandleColor = isDark
        ? Colors.grey.shade700
        : Colors.grey.shade300;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Indicador de arrastre superior
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: dragHandleColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Imagen del plato en el bottom sheet
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/${product.imagePath}',
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 180,
                    color: placeholderBg,
                    child: const Icon(
                      Icons.fastfood,
                      size: 64,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Nombre y precio base
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: TextStyle(
                fontSize: 14,
                color: subtleTextColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),

            // Sección de extras (addons)
            if (product.availableAddons.isNotEmpty) ...[
              Text(
                'Ingredientes adicionales (Opcional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: product.availableAddons.length,
                itemBuilder: (context, index) {
                  final addon = product.availableAddons[index];
                  final isSelected = _selectedAddons.any(
                    (a) => a.name == addon.name,
                  );

                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      addon.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    subtitle: Text(
                      '+\$${addon.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.orange.shade800,
                        fontSize: 13,
                      ),
                    ),
                    value: isSelected,
                    activeColor: Colors.orange.shade800,
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectedAddons.add(addon);
                        } else {
                          _selectedAddons.removeWhere(
                            (a) => a.name == addon.name,
                          );
                        }
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
            ],

            // Botón para agregar al carrito
            ElevatedButton(
              onPressed: () {
                Provider.of<CartProvider>(
                  context,
                  listen: false,
                ).addToCart(product, _selectedAddons);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${product.name} agregado al carrito'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade800,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_basket_outlined),
                  const SizedBox(width: 12),
                  Text(
                    'AGREGAR AL CARRITO • \$${productTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/foundation.dart';
import '../Models/product_model.dart';
import '../Models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  void addToCart(ProductModel product, List<AvailableAddon> selectedAddons) {
    // Busca si ya existe el mismo producto con los mismos ingredientes adicionales
    CartItem? existingItem;
    try {
      existingItem = _items.firstWhere((item) {
        if (item.product.name != product.name) return false;
        if (item.selectedAddons.length != selectedAddons.length) return false;

        // Compara si todos los addons seleccionados coinciden
        final selectedNames = selectedAddons.map((e) => e.name).toSet();
        final itemAddonNames = item.selectedAddons.map((e) => e.name).toSet();
        return selectedNames.difference(itemAddonNames).isEmpty;
      });
    } catch (_) {
      existingItem = null;
    }

    if (existingItem != null) {
      existingItem.quantity += 1;
    } else {
      _items.add(CartItem(
        product: product,
        selectedAddons: List.from(selectedAddons),
        quantity: 1,
      ));
    }
    notifyListeners();
  }

  void incrementQuantity(CartItem item) {
    item.quantity += 1;
    notifyListeners();
  }

  void decrementQuantity(CartItem item) {
    if (item.quantity > 1) {
      item.quantity -= 1;
    } else {
      _items.remove(item);
    }
    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

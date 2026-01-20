import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';
import '../database/db_helper.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get totalAmount => _items.fold(0, (sum, item) => sum + item.subtotal);

  // --- LOGIKA BARU: Cek jumlah item spesifik di keranjang ---
  int getItemQuantity(int productId) {
    var index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      return _items[index].quantity;
    }
    return 0;
  }

  // --- UPDATE: Add dengan validasi ketat ---
  void addToCart(Product product) {
    int index = _items.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      // Cek stok sebelum nambah
      if (_items[index].quantity < product.stock) {
        _items[index].quantity++;
      } else {
        // Opsional: Throw error atau diam saja (karena UI nanti akan disable tombol)
        return;
      }
    } else {
      if (product.stock > 0) {
        _items.add(CartItem(product: product));
      }
    }
    notifyListeners();
  }

  // --- UPDATE: Kurangi quantity ---
  void removeSingleItem(int productId) {
    int index = _items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  Future<void> checkout() async {
    if (_items.isEmpty) throw Exception("Keranjang kosong!");
    try {
      await DatabaseHelper.instance.processTransaction(_items);
      clearCart();
    } catch (e) {
      rethrow;
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

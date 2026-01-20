import 'product_model.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  // Getter untuk total harga per item (Harga x Jumlah)
  int get subtotal => product.price * quantity;
}

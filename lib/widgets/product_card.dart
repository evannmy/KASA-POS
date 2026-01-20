import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import 'quantity_control.dart';
import 'add_product_dialog.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final primaryPastel = Theme.of(context).primaryColor;
    final isLowStock = product.stock < 5;

    // Menggunakan Container dengan dekorasi custom sebagai pengganti Card standar
    // agar lebih fleksibel dalam styling pastel.
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24), // Sudut sangat bulat
        boxShadow: [
          // Bayangan ganda untuk efek soft depth
          BoxShadow(
            color: const Color(
              0xFF80DEEA,
            ).withOpacity(0.1), // Bayangan warna teal sangat tipis
            offset: const Offset(0, 8),
            blurRadius: 20,
            spreadRadius: -5,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(
              0.05,
            ), // Bayangan hitam tipis untuk definisi
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BARIS ATAS: Nama & Menu
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ikon Placeholder (Bisa diganti gambar produk nanti)
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: primaryPastel.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.shopping_bag_rounded, color: primaryPastel),
                ),
                const SizedBox(width: 12),

                // Info Nama & Stok
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Indikator Stok Modern
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isLowStock
                              ? const Color(0xFFFFEBEE)
                              : Colors
                                    .grey
                                    .shade100, // Merah muda jika stok sedikit
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Stok: ${product.stock}",
                          style: TextStyle(
                            fontSize: 11,
                            color: isLowStock
                                ? Colors.red.shade400
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Menu Titik Tiga
                Material(
                  color: Colors.transparent,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: Colors.grey.shade400,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    onSelected: (String value) {
                      if (value == 'edit') {
                        _showEditDialog(context);
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(context);
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.edit_rounded,
                                  color: Colors.blue,
                                  size: 20,
                                ),
                                SizedBox(width: 10),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_rounded,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                SizedBox(width: 10),
                                Text('Hapus'),
                              ],
                            ),
                          ),
                        ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20), // Jarak yang lebih lega
            // BARIS BAWAH: Harga & Tombol Aksi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currencyFormat.format(product.price),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: primaryPastel,
                    fontSize: 17,
                  ),
                ),

                // Kontrol Keranjang Modern
                Consumer<CartProvider>(
                  builder: (context, cart, child) {
                    int qtyInCart = cart.getItemQuantity(product.id!);

                    if (qtyInCart == 0) {
                      return ElevatedButton.icon(
                        onPressed: product.stock > 0
                            ? () => cart.addToCart(product)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryPastel,
                          foregroundColor: Colors.white,
                          elevation: 3,
                          shadowColor: primaryPastel.withOpacity(0.4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.add_shopping_cart_rounded,
                          size: 18,
                        ),
                        label: Text(
                          product.stock > 0 ? "Tambah" : "Habis",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      );
                    }

                    // Counter Modern (Memerlukan update di file quantity_control.dart juga agar serasi)
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (qtyInCart >= product.stock)
                          Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Text(
                              "Maks.",
                              style: TextStyle(
                                color: Colors.red.shade300,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        // Kita pakai widget QuantityControl yang lama, tapi nanti bisa dipercantik juga
                        QuantityControl(
                          quantity: qtyInCart,
                          maxStock: product.stock,
                          onAdd: () => cart.addToCart(product),
                          onRemove: () => cart.removeSingleItem(product.id!),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ProductDialog(product: product),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Produk"),
        content: Text("Yakin ingin menghapus '${product.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Batal", style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Provider.of<ProductProvider>(
                context,
                listen: false,
              ).deleteProduct(product.id!);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Produk dihapus")));
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

class QuantityControl extends StatelessWidget {
  final int quantity; // Jumlah saat ini di keranjang
  final int maxStock; // Stok maksimal dari database
  final VoidCallback onAdd; // Fungsi saat tombol + ditekan
  final VoidCallback onRemove; // Fungsi saat tombol - ditekan

  const QuantityControl({
    super.key,
    required this.quantity,
    required this.maxStock,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMaxReached = quantity >= maxStock;

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // TOMBOL KURANG (-)
          IconButton(
            icon: const Icon(Icons.remove, size: 18, color: Colors.red),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 35, minHeight: 35),
            onPressed: onRemove,
          ),

          // ANGKA JUMLAH
          Text(
            "$quantity",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),

          // TOMBOL TAMBAH (+)
          IconButton(
            // Jika stok habis, warna jadi abu-abu (disabled look)
            icon: Icon(
              Icons.add,
              size: 18,
              color: isMaxReached ? Colors.grey : Colors.green,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 35, minHeight: 35),
            // Jika stok habis, tombol mati (null)
            onPressed: isMaxReached ? null : onAdd,
          ),
        ],
      ),
    );
  }
}

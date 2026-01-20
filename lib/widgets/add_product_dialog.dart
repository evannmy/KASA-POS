import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class ProductDialog extends StatefulWidget {
  final Product? product; // Jika null = Tambah, Jika ada = Edit

  const ProductDialog({super.key, this.product});

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _stockController.text = widget.product!.stock.toString();
      _selectedCategoryId = widget.product!.categoryId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  // --- FUNGSI TAMBAH KATEGORI CEPAT (QUICK ADD) ---
  void _showQuickAddCategoryDialog(BuildContext context) {
    final catController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Tambah Kategori"),
        content: TextField(
          controller: catController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: "Contoh: Makanan, Minuman",
          ),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (catController.text.isNotEmpty) {
                // 1. Simpan Kategori Baru ke Database
                await Provider.of<ProductProvider>(
                  context,
                  listen: false,
                ).addCategory(catController.text);

                // 2. Tutup dialog kecil
                if (context.mounted) Navigator.pop(ctx);

                // 3. (Optional) Auto-select kategori yang baru dibuat?
                // Karena addCategory di provider kita void dan tidak return ID,
                // User harus memilih manual dari list yang sudah ter-refresh otomatis.
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    // Provider akan otomatis me-refresh tampilan jika ada kategori baru
    final categories = Provider.of<ProductProvider>(context).categories;

    return AlertDialog(
      title: Text(isEdit ? "Edit Barang" : "Tambah Barang"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nama Barang"),
              textCapitalization: TextCapitalization.sentences,
            ),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Harga (Rp)"),
            ),
            TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Stok Awal"),
            ),
            const SizedBox(height: 15),

            // --- BAGIAN DROPDOWN DENGAN TOMBOL QUICK ADD ---
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: "Kategori",
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                    ),
                    value: _selectedCategoryId,
                    isExpanded: true,
                    // Jika Kategori Kosong, tampilkan hint
                    hint: const Text("Pilih Kategori"),
                    disabledHint: const Text("Belum ada kategori"),

                    items: categories.map((CategoryModel cat) {
                      return DropdownMenuItem<int>(
                        value: cat.id,
                        child: Text(cat.name, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedCategoryId = val;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                // TOMBOL (+) UNTUK QUICK ADD
                InkWell(
                  onTap: () => _showQuickAddCategoryDialog(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: const Icon(Icons.add, color: Colors.blue),
                  ),
                ),
              ],
            ),
            if (categories.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 5.0, left: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "*Tekan tombol + untuk buat kategori",
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Batal", style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Nama barang wajib diisi")),
              );
              return;
            }

            final provider = Provider.of<ProductProvider>(
              context,
              listen: false,
            );
            final name = _nameController.text;
            final price = int.tryParse(_priceController.text) ?? 0;
            final stock = int.tryParse(_stockController.text) ?? 0;

            if (isEdit) {
              provider.editProduct(
                widget.product!.id!,
                name,
                price,
                stock,
                _selectedCategoryId,
              );
            } else {
              provider.addProduct(name, price, stock, _selectedCategoryId);
            }

            Navigator.of(context).pop();
          },
          child: Text(isEdit ? "Update" : "Simpan"),
        ),
      ],
    );
  }
}

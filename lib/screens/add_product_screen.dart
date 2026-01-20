import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class AddProductScreen extends StatefulWidget {
  // Parameter untuk menerima data jika sedang Edit
  final Product? productToEdit;

  const AddProductScreen({super.key, this.productToEdit});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  // Controller Text Input
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    // Jika mode EDIT, isi formulir dengan data lama
    if (widget.productToEdit != null) {
      _nameController.text = widget.productToEdit!.name;
      _priceController.text = widget.productToEdit!.price.toString();
      _stockController.text = widget.productToEdit!.stock.toString();

      // Isi variabel kategori dengan data lama
      _selectedCategoryId = widget.productToEdit!.categoryId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ambil daftar kategori dari Provider
    final categories = Provider.of<ProductProvider>(context).categories;
    final isEditing = widget.productToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Produk" : "Tambah Produk Baru"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. Input Nama
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nama Produk",
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 15),

            // 2. Input Harga
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: "Harga (Rp)",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),

            // 3. Input Stok
            TextField(
              controller: _stockController,
              decoration: const InputDecoration(
                labelText: "Stok",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),

            // 4. DROPDOWN KATEGORI (Agar variabel _selectedCategoryId terisi)
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                labelText: "Kategori Produk",
                border: OutlineInputBorder(),
              ),
              value: _selectedCategoryId,
              hint: const Text("Pilih Kategori"),
              items: categories.map((CategoryModel cat) {
                return DropdownMenuItem<int>(
                  value: cat.id,
                  child: Text(cat.name),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedCategoryId =
                      newValue; // Update variabel saat dipilih
                });
              },
            ),

            const SizedBox(height: 30),

            // 5. TOMBOL SIMPAN
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final name = _nameController.text;
                  final price = int.tryParse(_priceController.text) ?? 0;
                  final stock = int.tryParse(_stockController.text) ?? 0;

                  if (name.isNotEmpty && price > 0) {
                    final provider = Provider.of<ProductProvider>(
                      context,
                      listen: false,
                    );

                    if (isEditing) {
                      // FIX: Sekarang variabel _selectedCategoryId sudah dikenali
                      provider.editProduct(
                        widget.productToEdit!.id!,
                        name,
                        price,
                        stock,
                        _selectedCategoryId,
                      );
                    } else {
                      // FIX: Sekarang variabel _selectedCategoryId sudah dikenali
                      provider.addProduct(
                        name,
                        price,
                        stock,
                        _selectedCategoryId,
                      );
                    }

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEditing ? "Berhasil diupdate" : "Berhasil disimpan",
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Nama dan Harga wajib diisi!"),
                      ),
                    );
                  }
                },
                child: Text(isEditing ? "UPDATE PRODUK" : "SIMPAN PRODUK"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<CategoryModel> _categories = [];

  int? _selectedCategoryId;

  List<Product> get products => _filteredProducts;
  List<CategoryModel> get categories => _categories;
  int? get selectedCategoryId => _selectedCategoryId;

  // Load Produk & Kategori
  Future<void> fetchProducts() async {
    final productData = await DatabaseHelper.instance.readAllProducts();
    _allProducts = productData.map((json) => Product.fromMap(json)).toList();

    final categoryData = await DatabaseHelper.instance.readAllCategories();
    _categories = categoryData
        .map((json) => CategoryModel.fromMap(json))
        .toList();

    // Terapkan filter ulang jika ada kategori yang dipilih
    filterProducts(_selectedCategoryId);
    notifyListeners();
  }

  // Fungsi Filter
  void filterProducts(int? categoryId) {
    _selectedCategoryId = categoryId;
    if (categoryId == null) {
      _filteredProducts = List.from(_allProducts);
    } else {
      _filteredProducts = _allProducts
          .where((p) => p.categoryId == categoryId)
          .toList();
    }
    notifyListeners();
  }

  Future<void> addCategory(String name) async {
    await DatabaseHelper.instance.createCategory(name);
    await fetchProducts();
  }

  Future<void> fetchCategories() async {
    final data = await DatabaseHelper.instance.readAllCategories();
    _categories = data.map((json) => CategoryModel.fromMap(json)).toList();
    notifyListeners();
  }

  Future<void> deleteCategory(int id) async {
    await DatabaseHelper.instance.deleteCategory(id);
    await fetchCategories();

    // Jika kategori yang sedang dipilih dihapus, reset filter ke "Semua"
    if (_selectedCategoryId == id) {
      _selectedCategoryId = null;
      await fetchProducts();
    }

    notifyListeners();
  }

  // Tambah Produk
  Future<void> addProduct(
    String name,
    int price,
    int stock,
    int? categoryId,
  ) async {
    final newProduct = Product(
      name: name,
      price: price,
      stock: stock,
      categoryId: categoryId,
    );
    await DatabaseHelper.instance.createProduct(newProduct.toMap());
    await fetchProducts();
  }

  Future<void> editProduct(
    int id,
    String name,
    int price,
    int stock,
    int? categoryId,
  ) async {
    final updatedProduct = Product(
      id: id,
      name: name,
      price: price,
      stock: stock,
      categoryId: categoryId,
    );
    await DatabaseHelper.instance.updateProduct(updatedProduct.toMap());
    await fetchProducts();
  }

  // Method update bawaan (opsional, jika pakai objek)
  Future<void> updateProduct(Product product) async {
    await DatabaseHelper.instance.updateProduct(product.toMap());
    await fetchProducts();
  }

  Future<void> deleteProduct(int id) async {
    await DatabaseHelper.instance.deleteProduct(id);
    await fetchProducts();
  }
}

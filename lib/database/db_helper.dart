import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kasa_pos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Set version ke 2 agar onCreate terpanggil di device baru
    return await openDatabase(path, version: 2, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Tabel Kategori
    await db.execute('''
    CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL
    )
    ''');

    // 2. Tabel Produk
    await db.execute('''
    CREATE TABLE products (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      price INTEGER NOT NULL,
      stock INTEGER NOT NULL,
      category_id INTEGER
    )
    ''');

    // 3. Tabel Transaksi (Header)
    await db.execute('''
    CREATE TABLE transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      total_amount INTEGER NOT NULL,
      date TEXT NOT NULL
    )
    ''');

    // 4. Tabel Detail Item Transaksi
    await db.execute('''
    CREATE TABLE transaction_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      transaction_id INTEGER NOT NULL,
      product_name TEXT NOT NULL,
      price INTEGER NOT NULL,
      quantity INTEGER NOT NULL
    )
    ''');
  }

  // ==========================================
  // BAGIAN 1: CRUD KATEGORI
  // ==========================================

  Future<List<Map<String, dynamic>>> readAllCategories() async {
    final db = await instance.database;
    return await db.query('categories');
  }

  Future<int> createCategory(String name) async {
    final db = await instance.database;
    return await db.insert('categories', {'name': name});
  }

  Future<int> deleteCategory(int id) async {
    final db = await instance.database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // BAGIAN 2: CRUD PRODUK
  // ==========================================

  Future<int> createProduct(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('products', row);
  }

  Future<List<Map<String, dynamic>>> readAllProducts() async {
    final db = await instance.database;
    return await db.query('products');
  }

  Future<int> updateProduct(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update(
      'products',
      row,
      where: 'id = ?',
      whereArgs: [row['id']],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // BAGIAN 3: PROSES TRANSAKSI (BELANJA)
  // ==========================================

  Future<void> processTransaction(List<dynamic> cartItems) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      int totalAmount = 0;

      // A. Validasi Stok & Hitung Total
      for (var item in cartItems) {
        totalAmount += (item.product.price as int) * (item.quantity as int);

        List<Map<String, dynamic>> res = await txn.query(
          'products',
          columns: ['stock'],
          where: 'id = ?',
          whereArgs: [item.product.id],
        );

        if (res.isEmpty) throw Exception("Produk tidak ditemukan");
        int currentStock = res.first['stock'] as int;
        if (currentStock < item.quantity) {
          throw Exception("Stok ${item.product.name} tidak cukup");
        }
      }

      // B. Simpan Header Transaksi
      int transactionId = await txn.insert('transactions', {
        'total_amount': totalAmount,
        'date': DateTime.now().toIso8601String(),
      });

      // C. Simpan Detail Item & Kurangi Stok
      for (var item in cartItems) {
        // Kurangi Stok di Database
        await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE id = ?',
          [item.quantity, item.product.id],
        );

        // Masukkan ke tabel transaction_items
        await txn.insert('transaction_items', {
          'transaction_id': transactionId,
          'product_name': item.product.name,
          'price': item.product.price,
          'quantity': item.quantity,
        });
      }
    });
  }

  // ==========================================
  // BAGIAN 4: REPORTING & DASHBOARD
  // ==========================================

  // Ambil semua transaksi (untuk History)
  Future<List<Map<String, dynamic>>> readAllTransactions() async {
    final db = await instance.database;
    return await db.query('transactions', orderBy: 'date DESC');
  }

  // Ambil detail item berdasarkan ID Transaksi (untuk Detail Pop-up)
  Future<List<Map<String, dynamic>>> readTransactionItems(
    int transactionId,
  ) async {
    final db = await instance.database;
    return await db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
    );
  }

  // DASHBOARD: Ambil Transaksi Hari Ini
  Future<List<Map<String, dynamic>>> getTodayTransactions(
    String dateStr,
  ) async {
    final db = await instance.database;
    return await db.query(
      'transactions',
      where: 'date LIKE ?',
      whereArgs: ['$dateStr%'],
      orderBy: 'id DESC',
    );
  }

  // DASHBOARD: Ambil 5 Produk Terlaris
  Future<List<Map<String, dynamic>>> getTopSellingProducts() async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT product_name, SUM(quantity) as total_sold
      FROM transaction_items
      GROUP BY product_name
      ORDER BY total_sold DESC
      LIMIT 5
    ''');
  }

  // DASHBOARD: Ambil Produk Stok Menipis (Di bawah 5 tapi tidak 0)
  Future<List<Map<String, dynamic>>> getLowStockProducts() async {
    final db = await instance.database;
    return await db.query(
      'products',
      where: 'stock < ? AND stock > 0',
      whereArgs: [5],
      orderBy: 'stock ASC',
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/transaction_model.dart';
import 'history_screen.dart'; // Jika ingin navigasi ke history penuh

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Data Statistik
  int todayRevenue = 0;
  int todayTrxCount = 0;
  int monthRevenue = 0;
  int yearRevenue = 0;

  // Data List
  List<Map<String, dynamic>> lowStockList = [];
  List<Map<String, dynamic>> bestSellers = [];
  List<TransactionModel> todayTransactionsList = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    final db = DatabaseHelper.instance;
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final monthStr = DateFormat('yyyy-MM').format(now);
    final yearStr = DateFormat('yyyy').format(now);

    // 1. Ambil Semua Transaksi untuk Hitung Pendapatan
    final allTrx = await db.readAllTransactions();

    int tempTodayRev = 0;
    int tempMonthRev = 0;
    int tempYearRev = 0;
    int tempTodayCount = 0;
    List<TransactionModel> tempTodayList = [];

    for (var trxData in allTrx) {
      // trxData adalah Map, kita convert manual atau pakai Model
      final trx = TransactionModel.fromMap(trxData);
      final trxDate = DateTime.parse(trx.date);
      final trxDateStr = DateFormat('yyyy-MM-dd').format(trxDate);
      final trxMonthStr = DateFormat('yyyy-MM').format(trxDate);
      final trxYearStr = DateFormat('yyyy').format(trxDate);

      // Hitung Hari Ini
      if (trxDateStr == todayStr) {
        tempTodayRev += trx.totalAmount;
        tempTodayCount++;
        tempTodayList.add(trx);
      }
      // Hitung Bulan Ini
      if (trxMonthStr == monthStr) {
        tempMonthRev += trx.totalAmount;
      }
      // Hitung Tahun Ini
      if (trxYearStr == yearStr) {
        tempYearRev += trx.totalAmount;
      }
    }

    // 2. Ambil Stok Menipis & Best Seller
    final lowStocks = await db.getLowStockProducts();
    final topProducts = await db.getTopSellingProducts();

    if (mounted) {
      setState(() {
        todayRevenue = tempTodayRev;
        todayTrxCount = tempTodayCount;
        monthRevenue = tempMonthRev;
        yearRevenue = tempYearRev;
        todayTransactionsList = tempTodayList.reversed
            .toList(); // Terbaru diatas
        lowStockList = lowStocks;
        bestSellers = topProducts;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final primaryPastel = Theme.of(context).primaryColor;

    if (isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: "Lihat Riwayat Lengkap",
            onPressed: () {
              // Navigasi ke HistoryScreen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAllData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- SECTION 1: PERFORMA HARI INI ---
              const Text(
                "Hari Ini",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  // Kartu Pendapatan Hari Ini
                  Expanded(
                    child: _buildStatCard(
                      context,
                      title: "Pendapatan",
                      value: currencyFormat.format(todayRevenue),
                      icon: Icons.monetization_on_rounded,
                      color: const Color(0xFF80DEEA), // Soft Teal
                      textColor: Colors.white,
                      onTap: () {}, // Tidak ada aksi
                    ),
                  ),
                  const SizedBox(width: 15),
                  // Kartu Transaksi Hari Ini (BISA DI KLIK)
                  Expanded(
                    child: _buildStatCard(
                      context,
                      title: "Transaksi",
                      value: "$todayTrxCount",
                      icon: Icons.receipt_long_rounded,
                      color: const Color(0xFFFFAB91), // Soft Orange
                      textColor: Colors.white,
                      onTap: () => _showTodayTransactionsDetail(
                        context,
                      ), // <--- KLIK DISINI
                      showArrow: true,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // --- SECTION 2: LAPORAN KEUANGAN ---
              const Text(
                "Laporan Keuangan",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMiniReportItem(
                      "Bulan Ini",
                      currencyFormat.format(monthRevenue),
                      Colors.blue,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.grey.shade300,
                    ), // Garis pemisah
                    _buildMiniReportItem(
                      "Tahun Ini",
                      currencyFormat.format(yearRevenue),
                      Colors.green,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // --- SECTION 3: PERINGATAN STOK (Hanya muncul jika ada) ---
              if (lowStockList.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.warning_rounded,
                      color: Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Stok Menipis!",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: lowStockList.length,
                    itemBuilder: (ctx, i) {
                      final item = lowStockList[i];
                      return Container(
                        width: 140,
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE), // Red Pastel
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.red.shade100),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item['name'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "Sisa: ${item['stock']}",
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 25),
              ],

              // --- SECTION 4: PRODUK TERLARIS ---
              const Text(
                "Produk Paling Laris",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              if (bestSellers.isEmpty)
                const Text(
                  "Belum ada data penjualan.",
                  style: TextStyle(color: Colors.grey),
                ),

              ...bestSellers.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.05),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Badge Peringkat (1, 2, 3)
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: index == 0
                              ? const Color(0xFFFFD700)
                              : // Emas
                                index == 1
                              ? const Color(0xFFC0C0C0)
                              : // Perak
                                index == 2
                              ? const Color(0xFFCD7F32)
                              : // Perunggu
                                Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "${index + 1}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: index < 3 ? Colors.white : Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          item['product_name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Text(
                        "${item['total_sold']} Terjual",
                        style: TextStyle(
                          color: primaryPastel,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
    bool showArrow = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: textColor, size: 28),
                if (showArrow)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: textColor.withOpacity(0.7),
                    size: 14,
                  ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: textColor.withOpacity(0.9)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniReportItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // POPUP DETAIL TRANSAKSI HARI INI
  void _showTodayTransactionsDetail(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final timeFormat = DateFormat('HH:mm');

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Center(
                child: Text(
                  "Transaksi Hari Ini",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              if (todayTransactionsList.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text("Belum ada transaksi hari ini."),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: todayTransactionsList.length,
                    separatorBuilder: (c, i) => const Divider(),
                    itemBuilder: (ctx, i) {
                      final trx = todayTransactionsList[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            timeFormat.format(DateTime.parse(trx.date)),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                        title: Text(
                          "Trx #${trx.id}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: const Text(
                          "Ketuk untuk detail item",
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currencyFormat.format(trx.totalAmount),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                        // --- TAMBAHAN BARU: AGAR BISA DIKLIK ---
                        onTap: () {
                          // Tutup list dulu, baru buka detail
                          // Navigator.pop(ctx); // Opsional: kalau mau tutup list dulu
                          _showSingleTransactionDetail(context, trx);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showSingleTransactionDetail(
    BuildContext context,
    TransactionModel trx,
  ) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Agar popup bisa lebih tinggi
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          maxChildSize: 0.8,
          minChildSize: 0.4,
          expand: false,
          builder: (context, scrollController) {
            return FutureBuilder<List<Map<String, dynamic>>>(
              future: DatabaseHelper.instance.readTransactionItems(trx.id!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final items = snapshot.data!;

                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      // Garis Handle
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        "Detail Transaksi #${trx.id}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // List Item Barang
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: items.length,
                          separatorBuilder: (c, i) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final subtotal = item['price'] * item['quantity'];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  // Kotak Jumlah (Qty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      "${item['quantity']}x",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Nama & Harga Satuan
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['product_name'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          "@${currencyFormat.format(item['price'])}",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Subtotal Item
                                  Text(
                                    currencyFormat.format(subtotal),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      const Divider(thickness: 1),
                      const SizedBox(height: 10),

                      // Total Akhir
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "TOTAL TRANSAKSI",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            currencyFormat.format(trx.totalAmount),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/transaction_model.dart';
import '../services/pdf_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Variabel Data
  List<TransactionModel> _allTransactions = []; // Data Asli (Master)
  List<TransactionModel> _filteredTransactions = []; // Data yang Ditampilkan
  bool _isLoading = true;

  // Variabel Filter
  DateTime? _selectedDate;
  String _filterType =
      'Semua'; // Opsi: Semua, Harian, Mingguan, Bulanan, Tahunan

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // 1. Muat Data dari Database
  Future<void> _loadData() async {
    final data = await DatabaseHelper.instance.readAllTransactions();
    final list = data.map((json) => TransactionModel.fromMap(json)).toList();

    // Urutkan dari yang terbaru
    list.sort((a, b) => b.date.compareTo(a.date));

    setState(() {
      _allTransactions = list;
      _filteredTransactions = list;
      _isLoading = false;
    });
  }

  // 2. Logika Filter (TERMASUK MINGGUAN)
  void _applyFilter(DateTime date, String type) {
    setState(() {
      _selectedDate = date;
      _filterType = type;

      final dateFormat = DateFormat('yyyy-MM-dd');
      final monthFormat = DateFormat('yyyy-MM');
      final yearFormat = DateFormat('yyyy');

      // Khusus Mingguan: Hitung Awal (Senin) & Akhir (Minggu)
      DateTime startOfWeek = date;
      DateTime endOfWeek = date;

      if (type == 'Mingguan') {
        // Anggap Senin adalah hari ke-1. Kita cari Senin dari tanggal yang dipilih.
        startOfWeek = date.subtract(Duration(days: date.weekday - 1));
        // Minggu adalah 6 hari setelah Senin
        endOfWeek = startOfWeek.add(const Duration(days: 6));
      }

      _filteredTransactions = _allTransactions.where((trx) {
        final trxDate = DateTime.parse(trx.date);

        if (type == 'Harian') {
          return dateFormat.format(trxDate) == dateFormat.format(date);
        } else if (type == 'Mingguan') {
          // Normalisasi tanggal transaksi ke 00:00:00 untuk perbandingan tanggal saja
          final trxDay = DateTime(trxDate.year, trxDate.month, trxDate.day);
          final startDay = DateTime(
            startOfWeek.year,
            startOfWeek.month,
            startOfWeek.day,
          );
          final endDay = DateTime(
            endOfWeek.year,
            endOfWeek.month,
            endOfWeek.day,
          );

          // Cek apakah trxDay ada di dalam range Start - End (Inclusive)
          return (trxDay.isAtSameMomentAs(startDay) ||
                  trxDay.isAfter(startDay)) &&
              (trxDay.isAtSameMomentAs(endDay) || trxDay.isBefore(endDay));
        } else if (type == 'Bulanan') {
          return monthFormat.format(trxDate) == monthFormat.format(date);
        } else if (type == 'Tahunan') {
          return yearFormat.format(trxDate) == yearFormat.format(date);
        }
        return true;
      }).toList();
    });
  }

  // 3. Reset Filter
  void _resetFilter() {
    setState(() {
      _filterType = 'Semua';
      _selectedDate = null;
      _filteredTransactions = List.from(_allTransactions);
    });
  }

  // 4. Tampilkan Dialog Pilihan Filter
  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Filter Riwayat",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Opsi Filter
              _buildFilterOption(
                ctx,
                "Harian (Per Tanggal)",
                Icons.today,
                () => _pickDate(ctx, 'Harian'),
              ),
              _buildFilterOption(
                ctx,
                "Mingguan (Senin - Minggu)",
                Icons.date_range,
                () => _pickDate(ctx, 'Mingguan'),
              ),
              _buildFilterOption(
                ctx,
                "Bulanan (Per Bulan)",
                Icons.calendar_view_month,
                () => _pickDate(ctx, 'Bulanan'),
              ),
              _buildFilterOption(
                ctx,
                "Tahunan (Per Tahun)",
                Icons.calendar_today,
                () => _pickDate(ctx, 'Tahunan'),
              ),

              const Divider(),

              TextButton.icon(
                onPressed: () {
                  _resetFilter();
                  Navigator.pop(ctx);
                },
                icon: const Icon(Icons.refresh, color: Colors.red),
                label: const Text(
                  "Tampilkan Semua / Reset",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 5. Date Picker
  Future<void> _pickDate(BuildContext context, String type) async {
    Navigator.pop(context); // Tutup dialog filter

    String help = "";
    if (type == 'Harian') help = "PILIH TANGGAL";
    if (type == 'Mingguan') help = "PILIH SALAH SATU HARI DALAM MINGGU ITU";
    if (type == 'Bulanan') help = "PILIH BULAN (Tanggal Bebas)";
    if (type == 'Tahunan') help = "PILIH TAHUN (Tanggal Bebas)";

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: help,
    );

    if (picked != null) {
      _applyFilter(picked, type);
    }
  }

  Widget _buildFilterOption(
    BuildContext ctx,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(ctx).primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Theme.of(ctx).primaryColor),
      ),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');
    final timeFormat = DateFormat('HH:mm');

    // LOGIKA TEKS STATUS FILTER
    String statusText = "";
    if (_selectedDate != null) {
      if (_filterType == 'Harian') {
        statusText = "Filter: ${dateFormat.format(_selectedDate!)}";
      } else if (_filterType == 'Mingguan') {
        // Hitung range minggu untuk ditampilkan
        final start = _selectedDate!.subtract(
          Duration(days: _selectedDate!.weekday - 1),
        );
        final end = start.add(const Duration(days: 6));
        final shortFmt = DateFormat('dd MMM', 'id_ID');
        statusText =
            "Filter: ${shortFmt.format(start)} - ${shortFmt.format(end)} ${DateFormat('yyyy').format(end)}";
      } else if (_filterType == 'Bulanan') {
        statusText =
            "Filter: ${DateFormat('MMMM yyyy', 'id_ID').format(_selectedDate!)}";
      } else if (_filterType == 'Tahunan') {
        statusText =
            "Filter: Tahun ${DateFormat('yyyy').format(_selectedDate!)}";
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text("Riwayat Transaksi"),
        actions: [
          IconButton(
            icon: Icon(
              _filterType == 'Semua'
                  ? Icons.filter_list
                  : Icons.filter_list_off,
              color: _filterType == 'Semua' ? Colors.black : Colors.red,
            ),
            tooltip: "Filter",
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // HEADER STATUS FILTER
                if (_filterType != 'Semua')
                  Container(
                    width: double.infinity,
                    color: Colors.yellow.shade100,
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          statusText,
                          style: TextStyle(
                            color: Colors.orange.shade900,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        InkWell(
                          onTap: _resetFilter,
                          child: const Row(
                            children: [
                              Text(
                                "Reset",
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.close, size: 16, color: Colors.red),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // LIST DATA
                Expanded(
                  child: _filteredTransactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 80,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Tidak ada transaksi ditemukan",
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                          itemCount: _filteredTransactions.length,
                          itemBuilder: (context, index) {
                            final trx = _filteredTransactions[index];
                            final date = DateTime.parse(trx.date);

                            // Header Tanggal (Grouping)
                            bool showHeader = true;
                            if (index > 0) {
                              final prevDate = DateTime.parse(
                                _filteredTransactions[index - 1].date,
                              );
                              if (dateFormat.format(date) ==
                                  dateFormat.format(prevDate)) {
                                showHeader = false;
                              }
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (showHeader)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 15,
                                      bottom: 8,
                                    ),
                                    child: Text(
                                      dateFormat.format(date),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey.shade700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),

                                Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.05),
                                        blurRadius: 5,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    leading: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Theme.of(
                                          context,
                                        ).primaryColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        timeFormat.format(date),
                                        style: TextStyle(
                                          color: Theme.of(context).primaryColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      currencyFormat.format(trx.totalAmount),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right,
                                      color: Colors.grey,
                                    ),
                                    onTap: () =>
                                        _showDetailBottomSheet(context, trx),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  // --- DETAIL & CETAK (Tidak Berubah) ---
  void _showDetailBottomSheet(BuildContext context, TransactionModel trx) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (context, scrollController) {
            return FutureBuilder<List<Map<String, dynamic>>>(
              future: DatabaseHelper.instance.readTransactionItems(trx.id!),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());

                final items = snapshot.data!;
                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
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
                      const SizedBox(height: 20),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: items.length,
                          separatorBuilder: (c, i) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return Row(
                              children: [
                                Text(
                                  "${item['quantity']}x ",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text(item['product_name'])),
                                Text(
                                  currencyFormat.format(
                                    item['price'] * item['quantity'],
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const Divider(thickness: 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "TOTAL",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            currencyFormat.format(trx.totalAmount),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            Navigator.pop(ctx);
                            final pdfService = PdfService();
                            await pdfService.printTransaction(trx, items);
                          },
                          icon: const Icon(Icons.print_rounded),
                          label: const Text("Cetak Struk"),
                        ),
                      ),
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

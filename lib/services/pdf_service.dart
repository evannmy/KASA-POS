import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

class PdfService {
  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final dateFormat = DateFormat('dd-MM-yyyy HH:mm');

  // Variabel statis untuk menyimpan font agar tidak diload berulang-ulang
  static pw.Font? _cachedFont;

  Future<void> printTransaction(
    TransactionModel trx,
    List<Map<String, dynamic>> items,
  ) async {
    final doc = pw.Document();

    // LOGIKA CACHING:
    // Jika font belum pernah diload, load dari aset.
    // Jika sudah ada di memori, pakai yang lama (Lebih Cepat!)
    if (_cachedFont == null) {
      final fontData = await rootBundle.load(
        "assets/fonts/OpenSans-Regular.ttf",
      );
      _cachedFont = pw.Font.ttf(fontData);
    }

    // Definisi ukuran kertas struk (58mm)
    final pdfPageFormat = PdfPageFormat(
      58 * PdfPageFormat.mm,
      double.infinity,
      marginAll: 2 * PdfPageFormat.mm,
    );

    doc.addPage(
      pw.Page(
        pageFormat: pdfPageFormat,
        theme: pw.ThemeData.withFont(
          base: _cachedFont!, // Gunakan font dari cache
          bold: _cachedFont!,
        ),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  "KASA",
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  "Jalan Raya Bisnis No. 1",
                  style: const pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  "Telp: 0812-3456-7890",
                  style: const pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Divider(borderStyle: pw.BorderStyle.dashed),

              // Info Transaksi
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    "ID: #${trx.id}",
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    dateFormat.format(DateTime.parse(trx.date)),
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              pw.Divider(borderStyle: pw.BorderStyle.dashed),

              // Items
              ...items.map((item) {
                final subtotal = item['price'] * item['quantity'];
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      item['product_name'],
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          "${item['quantity']} x ${currencyFormat.format(item['price'])}",
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                        pw.Text(
                          currencyFormat.format(subtotal),
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                  ],
                );
              }).toList(),

              pw.Divider(borderStyle: pw.BorderStyle.dashed),

              // Total
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    "TOTAL",
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                  pw.Text(
                    currencyFormat.format(trx.totalAmount),
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 10),

              // Footer
              pw.Center(
                child: pw.Text(
                  "Terima Kasih",
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Struk_Kasa_${trx.id}',
    );
  }
}

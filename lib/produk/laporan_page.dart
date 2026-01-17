import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  runApp(const MyApp());
}

/// =======================
/// APP
/// =======================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LaporanPage(),
    );
  }
}

/// =======================
/// HALAMAN LAPORAN
/// =======================
class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _laporanCard(context, 'Bulan Januari', 'Helm KYT'),
            const SizedBox(height: 12),
            _laporanCard(context, 'Bulan Februari', 'Helm INK'),
            const SizedBox(height: 12),
            _laporanCard(context, 'Bulan Maret', 'Helm Carglos'),
          ],
        ),
      ),
    );
  }

  Widget _laporanCard(BuildContext context, String bulan, String produk) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bulan,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(produk, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ],
          ),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DetailPengeluaranPage(),
                ),
              );
            },
            child: Column(
              children: const [
                Icon(Icons.picture_as_pdf, color: Colors.blue),
                SizedBox(height: 2),
                Text('Detail', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// =======================
/// DETAIL PENGELUARAN
/// =======================
class DetailPengeluaranPage extends StatelessWidget {
  const DetailPengeluaranPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pengeluaran'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _cetakPdf(),
            icon: const Icon(Icons.print, color: Colors.blue),
            label: const Text(
              'Export PDF',
              style: TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow('Tanggal Transaksi', '18 Oktober 2025, 10:30 WIB'),
            const Divider(height: 30),

            _itemRow('KYT Hel V45', '20x', 'Rp 400.000'),
            _itemRow('INK Helm Biasa', '20x', 'Rp 200.000'),
            _itemRow('Carglos Helm', '20x', 'Rp 150.000'),

            const Divider(height: 30),
            _totalRow('Total Jumlah', 'Rp 750.000'),

            const SizedBox(height: 24),
            const Text(
              'Bayu Galih Prasekesh',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'bayugalihprasekesh@gmail.com\n082123456789',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 16),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text('Cash'),
          ],
        ),
      ),
    );
  }

  /// =======================
  /// WIDGET HELPER
  /// =======================
  Widget _infoRow(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _itemRow(String nama, String qty, String harga) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nama, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                '$qty x ${harga.replaceAll('Rp ', '')}',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          Text(harga),
        ],
      ),
    );
  }

  Widget _totalRow(String label, String total) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(
          total,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  /// =======================
  /// CETAK PDF (REAL SYSTEM PRINT)
  /// =======================
  Future<void> _cetakPdf() async {
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async {
        final pdf = pw.Document();

        pdf.addPage(
          pw.Page(
            pageFormat: format,
            build: (context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'DETAIL PENGELUARAN',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 16),
                  pw.Text('Tanggal: 18 Oktober 2025, 10:30 WIB'),
                  pw.Divider(),

                  pw.Text('KYT Hel V45 - 20x - Rp 400.000'),
                  pw.Text('INK Helm Biasa - 20x - Rp 200.000'),
                  pw.Text('Carglos Helm - 20x - Rp 150.000'),

                  pw.Divider(),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      'Total: Rp 750.000',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),

                  pw.SizedBox(height: 24),
                  pw.Text('Bayu Galih Prasekesh'),
                  pw.Text('bayugalihprasekesh@gmail.com'),
                  pw.Text('082123456789'),
                  pw.SizedBox(height: 8),
                  pw.Text('Metode Pembayaran: Cash'),
                ],
              );
            },
          ),
        );

        return pdf.save();
      },
    );
  }
}

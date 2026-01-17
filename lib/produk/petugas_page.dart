import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'laporan_page.dart';
import 'package:projek_ukk/features/logout_page.dart';

class PetugasPage extends StatefulWidget {
  const PetugasPage({super.key});

  @override
  State<PetugasPage> createState() => _PetugasPageState();
}

class _PetugasPageState extends State<PetugasPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> produk = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProduk();
  }

  Future<void> loadProduk() async {
    final data = await supabase.from('Produk').select();
    setState(() {
      produk = List<Map<String, dynamic>>.from(data);
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Helm'),
        actions: const [
          Icon(Icons.refresh),
          SizedBox(width: 12),
          Icon(Icons.search),
          SizedBox(width: 12),
        ],
      ),

      /// ❌ TANPA FLOATING ACTION BUTTON

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: produk.length,
              itemBuilder: (_, i) => kartuProduk(produk[i]),
            ),

      /// ===== BOTTOM NAV =====
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LaporanPage()),
            );
          } else if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LogoutPage()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Produk'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Pelanggan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'Laporan'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  // ================= KARTU PRODUK =================
  Widget kartuProduk(Map<String, dynamic> p) {
    final ukuran = (p['Ukuran'] ?? '').toString();
    final warna = int.tryParse(p['Warna'] ?? '');
    final gambar = p['Gambar'];
    final int stok = p['Stok'] ?? 0;

    Color warnaStok = Colors.black;
    String teksStok = 'Stok : $stok';

    if (stok == 0) {
      warnaStok = Colors.red;
      teksStok = 'HABIS';
    } else if (stok < 5) {
      warnaStok = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              image: DecorationImage(
                image: (gambar != null && gambar.toString().isNotEmpty)
                    ? NetworkImage(gambar)
                    : const AssetImage('assets/helm.jpg') as ImageProvider,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p['NamaProduk'] ?? '-',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Spesifikasi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  p['Spesifikasi'] ?? '-',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text('Kategori : ${p['Kategori']}'),
                Text('Ukuran : $ukuran'),
                Text(
                  teksStok,
                  style: TextStyle(
                    color: warnaStok,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text('Warna : '),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: warna != null ? Color(warna) : Colors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Rp.${p['Harga']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

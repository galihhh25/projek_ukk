import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TambahProdukPage extends StatefulWidget {
  final Map<String, dynamic>? produk;

  const TambahProdukPage({super.key, this.produk});

  @override
  State<TambahProdukPage> createState() => _TambahProdukPageState();
}

class _TambahProdukPageState extends State<TambahProdukPage> {
  final supabase = Supabase.instance.client;

  final nama = TextEditingController();
  final harga = TextEditingController();
  final stok = TextEditingController();
  final spesifikasi = TextEditingController();

  String? kategori;
  final Set<String> ukuran = {};
  Color warna = Colors.blue;

  Uint8List? imageBytes;
  String? imageUrlLama;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    if (widget.produk != null) {
      final p = widget.produk!;
      nama.text = p['NamaProduk'] ?? '';
      harga.text = p['Harga']?.toString() ?? '';
      stok.text = p['Stok']?.toString() ?? '';
      spesifikasi.text = p['Spesifikasi'] ?? '';
      kategori = p['Kategori'];
      ukuran.addAll((p['Ukuran'] ?? '').toString().split(','));
      if (p['Warna'] != null) {
        warna = Color(int.parse(p['Warna']));
      }
      imageUrlLama = p['Gambar'];
    }
  }

  Future<void> pickImage() async {
    final img = await picker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      final bytes = await img.readAsBytes();
      setState(() => imageBytes = bytes);
    }
  }

  Future<String?> uploadImageIfNeeded() async {
    if (imageBytes == null) return imageUrlLama;

    final fileName = 'produk_${DateTime.now().millisecondsSinceEpoch}.png';

    await supabase.storage.from('Produk').uploadBinary(fileName, imageBytes!,
        fileOptions: const FileOptions(upsert: true));

    return supabase.storage.from('Produk').getPublicUrl(fileName);
  }

  Future<void> simpanProduk() async {
    try {
      final imageUrl = await uploadImageIfNeeded();

      final data = {
        'NamaProduk': nama.text,
        'Kategori': kategori,
        'Harga': int.parse(harga.text),
        'Stok': int.parse(stok.text),
        'Spesifikasi': spesifikasi.text,
        'Ukuran': ukuran.join(','),
        'Warna': warna.value.toString(),
        'Gambar': imageUrl,
      };

      if (widget.produk == null) {
        await supabase.from('Produk').insert(data);
      } else {
        await supabase
            .from('Produk')
            .update(data)
            .eq('Produkid', widget.produk!['Produkid']);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal simpan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.produk == null ? 'Tambah Produk' : 'Edit Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            field('Nama Produk', nama),
            const SizedBox(height: 12),
            dropdown(),
            const SizedBox(height: 12),
            field('Harga', harga),
            const SizedBox(height: 12),
            field('Stok', stok),
            const SizedBox(height: 12),
            field('Spesifikasi', spesifikasi, max: 3),
            const SizedBox(height: 16),
            const Text(
              'Gambar Produk',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: imageBytes != null
                    ? Image.memory(imageBytes!, fit: BoxFit.cover)
                    : imageUrlLama != null
                        ? Image.network(imageUrlLama!, fit: BoxFit.cover)
                        : const Icon(Icons.camera_alt, size: 50),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Ukuran Tersedia',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: ['S', 'M', 'L', 'XL'].map((u) {
                final selected = ukuran.contains(u);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selected ? ukuran.remove(u) : ukuran.add(u);
                      });
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? Colors.blue : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        u,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: selected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text(
              'Pilihan Warna',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                warnaItem(Colors.blue),
                warnaItem(Colors.red),
                warnaItem(Colors.black),
                warnaItem(Colors.grey),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: simpanProduk,
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget field(String label, TextEditingController c, {int max = 1}) =>
      TextField(
        controller: c,
        maxLines: max,
        keyboardType:
            label == 'Harga' || label == 'Stok' ? TextInputType.number : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      );

  Widget dropdown() => DropdownButtonFormField<String>(
        initialValue: kategori,
        decoration: const InputDecoration(
          labelText: 'Kategori',
          border: OutlineInputBorder(),
        ),
        items: ['Half Face', 'Full Face', 'Bogo']
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) => setState(() => kategori = v),
      );

  Widget warnaItem(Color c) => GestureDetector(
        onTap: () => setState(() => warna = c),
        child: Container(
          margin: const EdgeInsets.only(right: 10),
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c,
            border: Border.all(
              width: warna == c ? 3 : 1,
              color: warna == c ? Colors.blue : Colors.grey,
            ),
          ),
        ),
      );
}

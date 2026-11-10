// lib/pages/form_produk_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/produk.dart';
import '../helpers/database_helper.dart';
// Warna tema pink diambil dari dashboard (ubah di sana, form ikut berubah)
import 'dashboard_page.dart' show kPinkUtama, kPinkTua;

// Form dwifungsi: Tambah Produk (produk == null) atau Edit Produk (produk != null)
class FormProdukPage extends StatefulWidget {
  final Produk? produk;

  const FormProdukPage({super.key, this.produk});

  @override
  State<FormProdukPage> createState() => _FormProdukPageState();
}

class _FormProdukPageState extends State<FormProdukPage> {
  final _formKey = GlobalKey<FormState>();

  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _hargaBeliController = TextEditingController();
  final _hargaJualController = TextEditingController();
  final _stokController = TextEditingController();
  final _diskonController = TextEditingController(text: '0');

  String _kategoriTerpilih = 'Makanan';
  final List<String> _kategoriList = [
    'Makanan',
    'Minuman',
    'Snack',
    'Dessert',
    'Lainnya',
  ];

  bool _sedangMenyimpan = false;

  // Mode edit jika produk dikirim dari halaman sebelumnya
  bool get _isEditMode => widget.produk != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      // Isi semua kolom dengan data produk yang diedit
      final p = widget.produk!;
      _kodeController.text = p.kodeProduk;
      _namaController.text = p.nama;
      _kategoriTerpilih = _kategoriList.contains(p.kategori)
          ? p.kategori
          : 'Makanan';
      _hargaBeliController.text = p.hargaBeli.toInt().toString();
      _hargaJualController.text = p.hargaJual.toInt().toString();
      _stokController.text = p.stok.toString();
      _diskonController.text = p.diskonPersen.toString();
    } else {
      // Mode tambah: buat kode SKU otomatis
      _kodeController.text =
          'PRD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _hargaBeliController.dispose();
    _hargaJualController.dispose();
    _stokController.dispose();
    _diskonController.dispose();
    super.dispose();
  }

  // Simpan (INSERT) atau perbarui (UPDATE) data ke SQLite
  Future<void> _simpanKeDatabase() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _sedangMenyimpan = true);

    try {
      final double beli = double.parse(_hargaBeliController.text.trim());
      final double jual = double.parse(_hargaJualController.text.trim());
      final int stok = int.parse(_stokController.text.trim());
      final int diskon = int.tryParse(_diskonController.text.trim()) ?? 0;

      final produkData = Produk(
        id: _isEditMode ? widget.produk!.id : null,
        kodeProduk: _kodeController.text.trim(),
        nama: _namaController.text.trim(),
        kategori: _kategoriTerpilih,
        hargaBeli: beli,
        hargaJual: jual,
        stok: stok,
        gambarUrl: _isEditMode ? widget.produk!.gambarUrl : 'https://images.unsplash.com/photo-1541167760496-1628856ab772?w=500',
        diskonPersen: diskon,
      );

      if (_isEditMode) {
        await DatabaseHelper.instance.updateProduk(produkData);
      } else {
        await DatabaseHelper.instance.insertProduk(produkData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Data produk "${produkData.nama}" berhasil diperbarui!'
                : 'Produk "${produkData.nama}" berhasil disimpan ke SQLite!',
          ),
          backgroundColor: kPinkTua,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Kembali ke dashboard dengan sinyal refresh
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _sedangMenyimpan = false);
    }
  }

  // Dekorasi input yang dipakai berulang (tema pink)
  InputDecoration _dekorasi(String label, IconData ikon, {Color? warnaIsi}) {
    return InputDecoration(
      labelText: label,
      floatingLabelStyle: const TextStyle(color: kPinkTua),
      prefixIcon: Icon(ikon, color: kPinkTua),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kPinkTua, width: 1.5),
      ),
      filled: true,
      fillColor: warnaIsi ?? Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Data Produk' : 'Tambah Produk Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kPinkUtama.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: kPinkUtama),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isEditMode ? Icons.edit_note : Icons.playlist_add_check,
                      color: kPinkTua,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _isEditMode
                            ? 'Anda sedang mengedit produk: ${widget.produk!.nama}'
                            : 'Pastikan harga jual kasir lebih besar dari harga beli modal toko.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: kPinkTua,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 1. Kode SKU (terkunci saat edit)
              TextFormField(
                controller: _kodeController,
                readOnly: _isEditMode,
                decoration: _dekorasi(
                  'Kode SKU Produk',
                  Icons.qr_code,
                  warnaIsi: _isEditMode ? Colors.grey.shade100 : Colors.white,
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Kode wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              // 2. Nama produk
              TextFormField(
                controller: _namaController,
                decoration: _dekorasi(
                  'Nama Produk Barang',
                  Icons.shopping_bag_outlined,
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Nama barang tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 16),

              // 3. Dropdown kategori
              DropdownButtonFormField<String>(
                value: _kategoriTerpilih,
                decoration: _dekorasi(
                  'Kelompok Kategori',
                  Icons.category_outlined,
                ),
                items: _kategoriList.map((kat) {
                  return DropdownMenuItem(value: kat, child: Text(kat));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _kategoriTerpilih = val);
                },
              ),
              const SizedBox(height: 16),

              // 4. Harga modal dan harga jual
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _hargaBeliController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _dekorasi(
                        'Harga Modal (Rp)',
                        Icons.monetization_on_outlined,
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Wajib diisi';
                        if (double.tryParse(val) == null ||
                            double.parse(val) <= 0) {
                          return 'Harus > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _hargaJualController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _dekorasi(
                        'Harga Jual (Rp)',
                        Icons.price_check,
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Wajib diisi';
                        final jual = double.tryParse(val) ?? 0;
                        final beli =
                            double.tryParse(_hargaBeliController.text) ?? 0;
                        if (jual <= 0) return 'Harus > 0';
                        if (jual <= beli) return 'Harus > Modal';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 5. Stok dan diskon
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stokController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _dekorasi(
                        'Stok Fisik',
                        Icons.inventory_2_outlined,
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? 'Stok wajib diisi'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _diskonController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _dekorasi(
                        'Diskon (%)',
                        Icons.discount_outlined,
                      ),
                      validator: (val) {
                        final d = int.tryParse(val ?? '0') ?? 0;
                        if (d < 0 || d > 100) return '0 - 100%';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // Tombol simpan / perbarui
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _sedangMenyimpan ? null : _simpanKeDatabase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPinkTua,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _sedangMenyimpan
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          _isEditMode
                              ? Icons.check_circle_outline
                              : Icons.save_outlined,
                        ),
                  label: Text(
                    _isEditMode
                        ? 'PERBARUI DATA PRODUK'
                        : 'SIMPAN PRODUK KE DATABASE',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

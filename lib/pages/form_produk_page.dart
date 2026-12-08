import 'package:flutter/material.dart';

import '../models/produk.dart';

import 'dart:convert';

import 'package:image_picker/image_picker.dart';

import '../helpers/thermal_receipt_helper.dart';

class FormProdukPage extends StatefulWidget {
  final Produk? produk;

  const FormProdukPage({super.key, this.produk});

  @override
  State<FormProdukPage> createState() => _FormProdukPageState();
}

class _FormProdukPageState extends State<FormProdukPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController kodeController;
  late TextEditingController namaController;
  late TextEditingController hargaBeliController;
  late TextEditingController hargaJualController;
  late TextEditingController stokController;
  late TextEditingController gambarController;
  late TextEditingController diskonController;

  String kategori = 'Minuman';

  // [BARU MINGGU 15]: Instance ImagePicker untuk kamera & galeri
  final ImagePicker _imagePicker = ImagePicker();

  final List<String> daftarKategori = [
    'Minuman',
    'Makanan',
    'Snack',
    'Lainnya',
  ];

  bool get isEdit => widget.produk != null;

  @override
  void initState() {
    super.initState();

    final produk = widget.produk;

    kodeController = TextEditingController(text: produk?.kodeProduk ?? '');

    namaController = TextEditingController(text: produk?.nama ?? '');

    hargaBeliController = TextEditingController(
      text: produk?.hargaBeli.toString() ?? '',
    );

    hargaJualController = TextEditingController(
      text: produk?.hargaJual.toString() ?? '',
    );

    stokController = TextEditingController(text: produk?.stok.toString() ?? '');

    gambarController = TextEditingController(text: produk?.gambarUrl ?? '');

    diskonController = TextEditingController(
      text: produk?.diskonPersen.toString() ?? '0',
    );

    if (produk != null) {
      kategori = produk.kategori;
      if (!daftarKategori.contains(kategori)) {
        daftarKategori.add(kategori);
      }
    }
  }

  // [BARU MINGGU 15]: Mengambil foto produk dari Kamera atau Galeri
  Future<void> ambilFotoProduk(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 480,
        maxHeight: 480,
        imageQuality: 75,
      );
      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      final b64Str = base64Encode(bytes);
      setState(() {
        gambarController.text = 'data:image/jpeg;base64,$b64Str';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto produk berhasil diambil dan dikompresi!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    kodeController.dispose();
    namaController.dispose();
    hargaBeliController.dispose();
    hargaJualController.dispose();
    stokController.dispose();
    gambarController.dispose();
    diskonController.dispose();
    super.dispose();
  }

  String? validasiWajib(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi';
    }
    return null;
  }

  String? validasiAngka(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi';
    }

    if (double.tryParse(value) == null) {
      return 'Masukkan angka yang valid';
    }

    if (double.parse(value) < 0) {
      return 'Angka tidak boleh negatif';
    }

    return null;
  }

  void simpanProduk() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final hargaBeli = double.parse(hargaBeliController.text);
    final hargaJual = double.parse(hargaJualController.text);
    final stok = int.tryParse(stokController.text);
    final diskon = int.tryParse(diskonController.text);

    if (stok == null || stok < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stok harus berupa bilangan bulat positif'),
        ),
      );
      return;
    }

    if (diskon == null || diskon < 0 || diskon > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Diskon harus berada antara 0 sampai 100'),
        ),
      );
      return;
    }

    if (hargaJual < hargaBeli) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga jual tidak boleh lebih kecil dari harga beli'),
        ),
      );
      return;
    }

    final produkBaru = Produk(
      id: widget.produk?.id,
      kodeProduk: kodeController.text.trim(),
      nama: namaController.text.trim(),
      kategori: kategori,
      hargaBeli: hargaBeli,
      hargaJual: hargaJual,
      stok: stok,
      gambarUrl: gambarController.text.trim(),
      diskonPersen: diskon,
    );

    Navigator.pop(context, produkBaru);
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator ?? validasiWajib,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1ABC9C), width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Produk' : 'Tambah Produk',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1ABC9C),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Informasi Produk',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    buildTextField(
                      label: 'Kode Produk',
                      controller: kodeController,
                      icon: Icons.qr_code,
                      hint: 'Contoh: PRD-007',
                    ),

                    buildTextField(
                      label: 'Nama Produk',
                      controller: namaController,
                      icon: Icons.inventory_2_outlined,
                      hint: 'Masukkan nama produk',
                    ),

                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Kategori Produk',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),

                    DropdownButtonFormField<String>(
                      initialValue: kategori,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.category_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: daftarKategori.map((item) {
                        return DropdownMenuItem(value: item, child: Text(item));
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            kategori = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 20),

                    buildTextField(
                      label: 'Harga Beli',
                      controller: hargaBeliController,
                      icon: Icons.shopping_cart_outlined,
                      hint: 'Contoh: 15000',
                      keyboardType: TextInputType.number,
                      validator: validasiAngka,
                    ),

                    buildTextField(
                      label: 'Harga Jual',
                      controller: hargaJualController,
                      icon: Icons.sell_outlined,
                      hint: 'Contoh: 29000',
                      keyboardType: TextInputType.number,
                      validator: validasiAngka,
                    ),

                    buildTextField(
                      label: 'Stok Produk',
                      controller: stokController,
                      icon: Icons.warehouse_outlined,
                      hint: 'Contoh: 50',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final error = validasiAngka(value);
                        if (error != null) return error;

                        if (int.tryParse(value!) == null) {
                          return 'Stok harus berupa bilangan bulat';
                        }

                        return null;
                      },
                    ),

                    // [BARU MINGGU 15]: KARTU PREVIEW & PENGAMBILAN FOTO PRODUK
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Foto Produk (Kamera / Galeri)',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ThermalReceiptHelper.buildProductImage(
                        gambarController.text,
                        height: 160,
                        width: double.infinity,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.photo_camera, size: 18),
                            label: const Text('Kamera'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF1ABC9C),
                              side: const BorderSide(color: Color(0xFF1ABC9C)),
                            ),
                            onPressed: () =>
                                ambilFotoProduk(ImageSource.camera),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(
                              Icons.photo_library_outlined,
                              size: 18,
                            ),
                            label: const Text('Galeri Foto'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1ABC9C),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () =>
                                ambilFotoProduk(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    buildTextField(
                      label: 'Diskon (%)',
                      controller: diskonController,
                      icon: Icons.discount_outlined,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final error = validasiAngka(value);
                        if (error != null) return error;

                        final diskon = int.tryParse(value!);

                        if (diskon == null || diskon < 0 || diskon > 100) {
                          return 'Masukkan diskon 0 sampai 100';
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,

                child: ElevatedButton.icon(
                  onPressed: simpanProduk,
                  icon: Icon(isEdit ? Icons.save_outlined : Icons.add),
                  label: Text(
                    isEdit ? 'Simpan Perubahan' : 'Tambah Produk',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1ABC9C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 48,

                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Batal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

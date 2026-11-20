import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/karyawan.dart';
import '../helpers/database_helper.dart';
import 'form_karyawan_page.dart';

class KelolaKaryawanPage extends StatefulWidget {
  const KelolaKaryawanPage({super.key});

  @override
  State<KelolaKaryawanPage> createState() => _KelolaKaryawanPageState();
}

class _KelolaKaryawanPageState extends State<KelolaKaryawanPage> {
  late Future<List<Karyawan>> _karyawanFuture;

  int? _activeCashierId;
  String _activeCashierName = 'Belum Ditentukan';

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _activeCashierId = prefs.getInt('active_cashier_id');
      _activeCashierName =
          prefs.getString('active_cashier_name') ?? 'Belum Ditentukan';

      _karyawanFuture = DatabaseHelper.instance.getAllKaryawan();
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _karyawanFuture = DatabaseHelper.instance.getAllKaryawan();
    });
  }

  Future<void> _setKasirAktif(Karyawan staf) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('active_cashier_id', staf.id!);
    await prefs.setString('active_cashier_name', staf.namaKaryawan);

    if (!mounted) return;

    setState(() {
      _activeCashierId = staf.id;
      _activeCashierName = staf.namaKaryawan;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${staf.namaKaryawan} ditetapkan sebagai kasir aktif'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _konfirmasiHapusKaryawan(Karyawan staf) async {
    if (staf.id == _activeCashierId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Karyawan yang sedang aktif tidak dapat dihapus!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Karyawan?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus ${staf.namaKaryawan}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await DatabaseHelper.instance.deleteKaryawan(staf.id!);
      await _refreshData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Karyawan berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _tambahKaryawan() async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FormKaryawanPage()),
    );

    if (hasil == true) {
      await _refreshData();
    }
  }

  Future<void> _editKaryawan(Karyawan staf) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormKaryawanPage(karyawan: staf)),
    );

    if (hasil == true) {
      await _refreshData();

      if (_activeCashierId == staf.id) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('active_cashier_name', staf.namaKaryawan);
        await _muatData();
      }
    }
  }

  Widget _buildKaryawanCard(Karyawan staf) {
    final bool isActive = staf.id == _activeCashierId;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: Colors.teal.shade100,
              child: Icon(Icons.person, color: Colors.teal.shade800, size: 28),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    staf.namaKaryawan,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('ID: ${staf.id}'),
                  Text('PIN: ${'*' * staf.pin.length}'),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      staf.peran,
                      style: TextStyle(
                        color: Colors.blue.shade800,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isActive)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'KASIR AKTIF',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Column(
              children: [
                IconButton(
                  tooltip: 'Jadikan kasir aktif',
                  onPressed: isActive ? null : () => _setKasirAktif(staf),
                  icon: Icon(
                    Icons.star,
                    color: isActive ? Colors.orange : Colors.grey,
                  ),
                ),
                IconButton(
                  tooltip: 'Edit karyawan',
                  onPressed: () => _editKaryawan(staf),
                  icon: const Icon(Icons.edit, color: Colors.blue),
                ),
                IconButton(
                  tooltip: 'Hapus karyawan',
                  onPressed: () => _konfirmasiHapusKaryawan(staf),
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Karyawan'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.teal.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.point_of_sale, color: Colors.teal, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kasir Aktif Saat Ini',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _activeCashierName,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Karyawan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: _tambahKaryawan,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Expanded(
              child: FutureBuilder<List<Karyawan>>(
                future: _karyawanFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Terjadi kesalahan: ${snapshot.error}'),
                    );
                  }

                  final karyawan = snapshot.data ?? [];

                  if (karyawan.isEmpty) {
                    return const Center(child: Text('Belum ada data karyawan'));
                  }

                  return RefreshIndicator(
                    onRefresh: _refreshData,
                    child: ListView.builder(
                      itemCount: karyawan.length,
                      itemBuilder: (context, index) {
                        return _buildKaryawanCard(karyawan[index]);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

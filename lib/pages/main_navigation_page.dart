// Mengimpor pustaka dasar antarmuka Flutter Material 3
import 'package:flutter/material.dart';

// Tab 0: Beranda & Katalog Produk (Modul M11)
import 'dashboard_page.dart';
// Tab 1: Transaksi Kasir POS & Keranjang Belanja (Modul M14)
import 'transaksi_pos_page.dart';
// Tab 2: Riwayat Penjualan & Laporan Omzet (Modul M14)
import 'riwayat_transaksi_page.dart';
// Tab 3: Profil Toko & Kelola Staf Karyawan (Modul M12)
import 'profil_toko_page.dart';

// Widget berstatus untuk mengelola kerangka navigasi bawah
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  // Indeks tab yang sedang aktif (default: 0 = Beranda)
  int _currentIndex = 0;

  // Daftar 4 layar menu utama aplikasi SmartKasir
  final List<Widget> _pages = [
    const DashboardPage(),
    const TransaksiPosPage(),
    const RiwayatTransaksiPage(),
    const ProfilTokoPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menampilkan layar sesuai tab yang sedang aktif
      body: _pages[_currentIndex],

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF1E3A8A),
          unselectedItemColor: Colors.grey.shade500,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              activeIcon: Icon(Icons.shopping_cart),
              label: 'Kasir',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.store_outlined),
              activeIcon: Icon(Icons.store),
              label: 'Toko',
            ),
          ],
        ),
      ),
    );
  }
}

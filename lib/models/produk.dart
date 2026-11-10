// lib/models/produk.dart
class Produk {
  final int? id; // Nullable: ID dibuat otomatis oleh SQLite
  final String kodeProduk;
  final String nama;
  final String kategori;
  final double hargaBeli; // Harga modal
  final double hargaJual; // Harga jual ke konsumen
  final int stok;
  final String gambarUrl;
  final int diskonPersen;

  const Produk({
    this.id,
    required this.kodeProduk,
    required this.nama,
    required this.kategori,
    required this.hargaBeli,
    required this.hargaJual,
    required this.stok,
    required this.gambarUrl,
    this.diskonPersen = 0,
  });

  // Dart object -> Map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode_produk': kodeProduk,
      'nama_produk': nama,
      'kategori': kategori,
      'harga_beli': hargaBeli,
      'harga_jual': hargaJual,
      'stok': stok,
      'gambar_path': gambarUrl,
      'diskon_persen': diskonPersen,
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  // Map hasil query SQLite -> Dart object
  factory Produk.fromMap(Map<String, dynamic> map) {
    return Produk(
      id: map['id'] as int?,
      kodeProduk: map['kode_produk'] as String,
      nama: map['nama_produk'] as String,
      kategori: map['kategori'] as String,
      hargaBeli: (map['harga_beli'] as num).toDouble(),
      hargaJual: (map['harga_jual'] as num).toDouble(),
      stok: map['stok'] as int,
      gambarUrl: map['gambar_path'] as String? ?? '',
      diskonPersen: map['diskon_persen'] as int? ?? 0,
    );
  }
}

// Data awal yang dimasukkan saat database pertama kali dibuat
final List<Produk> produkAwalSQLite = [
  const Produk(
    kodeProduk: 'PRD-001',
    nama: 'Peach Americano',
    kategori: 'Minuman',
    hargaBeli: 15000,
    hargaJual: 29000,
    stok: 111,
    gambarUrl: 'https://tse4.mm.bing.net/th/id/OIP.fpohh6VPFO4nErK6wB4G-AHaE7?r=0&rs=1&pid=ImgDetMain&o=7&rm=3',
    diskonPersen: 20,
  ),
  const Produk(
    kodeProduk: 'PRD-002',
    nama: 'Martabak Keju',
    kategori: 'Makanan',
    hargaBeli: 12000,
    hargaJual: 20000,
    stok: 11,
    gambarUrl: 'https://3.bp.blogspot.com/-vhK8P3Ns4cE/VRy0yudd73I/AAAAAAAADhI/A412vZW0ab4/s1600/Martabak-Manis-Keju.jpg',
  ),
  const Produk(
    kodeProduk: 'PRD-003',
    nama: 'Kopi Susu Oatside',
    kategori: 'Minuman',
    hargaBeli: 12000,
    hargaJual: 22000,
    stok: 0,
    gambarUrl: 'https://tse4.mm.bing.net/th/id/OIP.AqPq5BiztzlkTGBDA82_vwHaGI?r=0&w=1024&h=847&rs=1&pid=ImgDetMain&o=7&rm=3',
  ),
  const Produk(
    kodeProduk: 'PRD-004',
    nama: 'Kwetiau Goreng',
    kategori: 'Makanan',
    hargaBeli: 15000,
    hargaJual: 25000,
    stok: 12,
    gambarUrl: 'https://cdn-brilio-net.akamaized.net/news/2020/07/24/188874/1275272-1000xauto-resep-kwetiau-paling-enak.jpg',
    diskonPersen: 10,
  ),
  const Produk(
    kodeProduk: 'PRD-005',
    nama: 'Siomay Special',
    kategori: 'Snack',
    hargaBeli: 11000,
    hargaJual: 20000,
    stok: 18,
    gambarUrl: 'https://assets.promediateknologi.id/crop/0x0:0x0/1200x0/webp/photo/2022/10/28/1567784659.jpg',
  ),
  const Produk(
    kodeProduk: 'PRD-006',
    nama: 'Air Mineral Botol 600ml',
    kategori: 'Minuman',
    hargaBeli: 3000,
    hargaJual: 5000,
    stok: 40,
    gambarUrl:
        'https://images.unsplash.com/photo-1523362628745-0c100150b504?w=300',
  ),
];

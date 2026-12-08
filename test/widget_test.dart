import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Sanity check SmartKasir', () {
    // Contoh perhitungan subtotal keranjang: 2 item x Rp 5.000
    const harga = 5000;
    const kuantiti = 2;
    expect(harga * kuantiti, 10000);
  });
}

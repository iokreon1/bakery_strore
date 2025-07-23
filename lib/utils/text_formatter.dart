import 'package:intl/intl.dart';

/// Class utilitas untuk berbagai keperluan pemformatan teks.
class TextFormatter {
  // Membuat satu instance NumberFormat yang akan digunakan berulang kali.
  // Ini jauh lebih efisien daripada membuat instance baru setiap kali memanggil method.
  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID', // Menggunakan lokal Indonesia
    symbol: 'Rp ', // Simbol mata uang
    decimalDigits: 0, // Tidak menggunakan angka desimal (koma)
  );

  /// Mengubah angka (num) menjadi format String mata uang Rupiah.
  ///
  /// Contoh:
  /// ```
  /// TextFormatter.toRupiah(50000);     // Hasil: "Rp 50.000"
  /// TextFormatter.toRupiah(1250000);  // Hasil: "Rp 1.250.000"
  /// ```
  static String toRupiah(num number) {
    return _rupiahFormat.format(number);
  }
}

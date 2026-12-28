import 'package:flutter/painting.dart';

/// Gaya tulisan Latin di desain. Warnanya mengikuti tempatnya.
/// Teks Arab yang berdiri sendiri memakai `TeksArab`.
abstract final class Huruf {
  static const keluarga = 'Readex Pro';

  /// Judul di halaman judul pelajaran.
  static const TextStyle judulBesar = _Gaya(56, 1.15, FontWeight.w700);
  static const TextStyle judulLayar = _Gaya(26, 1.2, FontWeight.w700);
  static const TextStyle judulBagian = _Gaya(21, 1.25, FontWeight.w700);

  /// Arti di bawah kata besar.
  static const TextStyle arti = _Gaya(22, 1.45, FontWeight.w700);

  /// Arti yang ditanyakan di kartu besar.
  static const TextStyle artiBesar = _Gaya(38, 1.25, FontWeight.w600);

  /// Judul di atas penjelasan jawaban.
  static const TextStyle judulKecil = _Gaya(20, 1.45, FontWeight.w700);

  static const TextStyle penjelasan = _Gaya(17, 1.45, FontWeight.w400);
  static const TextStyle tombol = _Gaya(17, 1.45, FontWeight.w600);

  /// Pilihan jawaban berbahasa Indonesia. Barisnya rapat karena bisa dua baris.
  static const TextStyle pilihan = _Gaya(17, 1.25, FontWeight.w600);

  static const TextStyle isi = _Gaya(16, 1.45, FontWeight.w400);
  static const TextStyle keterangan = _Gaya(15, 1.45, FontWeight.w400);
  static const TextStyle kecil = _Gaya(14, 1.45, FontWeight.w400);
  static const TextStyle label = _Gaya(13, 1.45, FontWeight.w600);
}

class _Gaya extends TextStyle {
  const _Gaya(double ukuran, double tinggi, FontWeight tebal)
    : super(
        fontFamily: Huruf.keluarga,
        fontSize: ukuran,
        height: tinggi,
        fontWeight: tebal,
        // Material menambah jarak antarhuruf kalau ini tidak diisi.
        letterSpacing: 0,
        leadingDistribution: TextLeadingDistribution.even,
      );
}

import 'package:flutter/painting.dart';

/// Semua warna di desain. Layar tidak menulis kode warna sendiri.
abstract final class Warna {
  static const latar = Color(0xFFFFFFFF);
  static const tinta = Color(0xFF2A0D33);
  static const tintaRedup = Color(0xFF6B4F74);

  static const ungu = Color(0xFF3A1145);
  static const unguSedang = Color(0xFF54255F);
  static const kuning = Color(0xFFFFCF33);

  /// Garis pemisah di atas [kuning].
  static const garisKuning = Color(0xFFE0AE0F);

  /// Latar pilihan dan kotak keterangan.
  static const lembut = Color(0xFFF6F0F8);

  /// Latar kotak peringatan.
  static const kuningLembut = Color(0xFFFFF3CC);

  /// Pilihan yang keliru, dan bagian kemajuan yang belum dicapai.
  static const pudar = Color(0xFFE2D3E7);
  static const garisPudar = Color(0xFFBFA3C9);

  /// Garis putus kata keliru di atas ungu.
  static const garisKeliru = Color(0xFF8A6A94);

  /// Tulisan kecil di atas ungu.
  static const terangRedup = Color(0xFFE9DCEE);

  static const isim = Color(0xFF2F5FE3);
  static const isimPanel = Color(0xFF2249B8);

  /// Potongan kata yang keliru diketuk, di atas [isim].
  static const isimPudar = Color(0xFFBFCDF6);
  static const isimTanda = Color(0xFF1D4ED8);
  static const fiil = Color(0xFFFF9A4D);
  static const fiilPanel = Color(0xFFFFE6D3);
  static const fiilTanda = Color(0xFFB8400A);
  static const huruf = Color(0xFF8FE0C0);
  static const hurufPanel = Color(0xFFDDF6EC);
  static const hurufTanda = Color(0xFF0B6B55);

  /// Latar gelap di belakang lembar.
  static const tirai = Color(0x992A0D33);

  /// Bayangan di bawah kotak yang melayang.
  static const bayangan = Color(0x592A0D33);
}

/// Warna kartu menurut jenis kata. Namanya sama dengan nilai `warna` di berkas
/// pelajaran, jadi bisa dibaca dengan `JenisKartu.values.byName`.
enum JenisKartu {
  netral(
    latar: Warna.ungu,
    tulisan: Warna.latar,
    panel: Warna.unguSedang,
    tanda: Warna.kuning,
  ),
  isim(
    latar: Warna.isim,
    tulisan: Warna.latar,
    panel: Warna.isimPanel,
    tanda: Warna.kuning,
  ),
  fiil(
    latar: Warna.fiil,
    tulisan: Warna.tinta,
    panel: Warna.fiilPanel,
    tanda: Warna.fiilTanda,
  ),
  huruf(
    latar: Warna.huruf,
    tulisan: Warna.tinta,
    panel: Warna.hurufPanel,
    tanda: Warna.hurufTanda,
  );

  const JenisKartu({
    required this.latar,
    required this.tulisan,
    required this.panel,
    required this.tanda,
  });

  final Color latar;
  final Color tulisan;

  /// Kotak di dalam kartu, tempat kata diletakkan.
  final Color panel;

  /// Bagian kata yang menjadi tanda. Di kartu fi'il dan huruf hanya terbaca di
  /// atas [panel], tidak langsung di atas [latar].
  final Color tanda;

  /// [tanda] di atas latar putih.
  Color get tandaPutih => terang ? tanda : Warna.isimTanda;

  /// Kartu berwarna terang dengan tulisan gelap.
  bool get terang => tulisan == Warna.tinta;

  /// Tulisan pendukung di atas [latar] atau [panel].
  Color get redup => terang ? tulisan : Warna.terangRedup;
}

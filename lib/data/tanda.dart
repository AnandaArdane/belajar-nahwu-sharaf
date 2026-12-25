import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pelajaran.dart' show Json;

/// Versi format daftar tanda yang tersimpan di ponsel.
const formatTanda = 1;

/// Bagian soal yang meragukan. Namanya ikut tersimpan, jadi jangan diganti.
enum AlasanTanda {
  arti('Arti katanya'),
  jawaban('Jawabannya'),
  penjelasan('Penjelasannya'),
  tulisan('Tulisan Arabnya');

  const AlasanTanda(this.teks);

  final String teks;
}

/// Tempat soal muncul.
class AsalSoal {
  const AsalSoal(this.id, this.nama);

  const AsalSoal.cek(String pelajaran)
    : this('$pelajaran/cek', 'Pelajaran $pelajaran, cek paham');

  const AsalSoal.latihan(String pelajaran)
    : this('$pelajaran/latihan', 'Pelajaran $pelajaran, latihan');

  /// Id soal hanya unik di dalam asalnya, jadi keduanya disimpan.
  final String id;

  /// Tulisan di daftar, misalnya "Penutup Tahap 1".
  final String nama;
}

/// Satu soal yang ditandai. Isinya disimpan utuh, supaya daftarnya tetap
/// terbaca walaupun soalnya sudah diubah di versi berikutnya.
class Tanda {
  const Tanda({
    required this.id,
    required this.asal,
    required this.kata,
    required this.alasan,
  });

  factory Tanda.baca(Json json) => Tanda(
    id: json['id'],
    asal: json['asal'],
    kata: json['kata'],
    alasan: AlasanTanda.values.byName(json['alasan']),
  );

  /// Misalnya "2.2/cek/cek-1".
  final String id;
  final String asal;

  /// Kata Arab yang ditanyakan.
  final String kata;
  final AlasanTanda alasan;

  Json get json => {
    'id': id,
    'asal': asal,
    'kata': kata,
    'alasan': alasan.name,
  };
}

/// Soal yang ditandai pengguna, disimpan di ponsel. Tidak ada yang dikirim.
class DaftarTanda extends ChangeNotifier {
  DaftarTanda._(this._simpanan, this._isi);

  static const _kunci = 'tanda';

  /// Simpanan yang tidak bisa dibaca dipindah ke sini, tidak dihapus.
  static const _kunciRusak = 'tanda-rusak';

  final SharedPreferencesAsync _simpanan;
  final Map<String, Tanda> _isi;

  static Future<DaftarTanda> buka([SharedPreferencesAsync? simpanan]) async {
    simpanan ??= SharedPreferencesAsync();
    final teks = await simpanan.getString(_kunci);
    if (teks == null) return DaftarTanda._(simpanan, {});
    try {
      return DaftarTanda._(simpanan, _baca(teks));
    } on Object catch (galat) {
      debugPrint('Daftar tanda tidak terbaca: $galat');
      await simpanan.setString(_kunciRusak, teks);
      return DaftarTanda._(simpanan, {});
    }
  }

  static Map<String, Tanda> _baca(String teks) {
    final Json json = jsonDecode(teks);
    if (json['format'] != formatTanda) {
      throw FormatException('format ${json['format']} tidak dikenal');
    }
    return {
      for (final t in (json['soal'] as List).map((s) => Tanda.baca(s))) t.id: t,
    };
  }

  /// Menurut urutan ditandai.
  List<Tanda> get semua => [..._isi.values];

  int get jumlah => _isi.length;

  Tanda? cari(String id) => _isi[id];

  /// Menandai lagi soal yang sama hanya mengganti alasannya.
  Future<void> simpan(Tanda tanda) {
    _isi[tanda.id] = tanda;
    return _tulis();
  }

  Future<void> hapus(String id) {
    _isi.remove(id);
    return _tulis();
  }

  Future<void> _tulis() {
    notifyListeners();
    return _simpanan.setString(
      _kunci,
      jsonEncode({
        'format': formatTanda,
        'soal': [for (final t in _isi.values) t.json],
      }),
    );
  }

  /// Seluruh daftar sebagai teks, untuk dikirim ke pembuat aplikasi. Id-nya
  /// ikut supaya soalnya bisa dicari di berkas data.
  String get salinan => [
    'Soal yang ditandai di Belajar Nahwu Sharaf',
    for (final (i, t) in _isi.values.indexed)
      '${i + 1}. ${t.kata}\n'
          'Yang meragukan: ${t.alasan.teks}\n'
          'Letak: ${t.asal}\n'
          'Id: ${t.id}',
  ].join('\n\n');
}

/// Menghubungkan soal dari satu [asal] dengan [daftar]-nya.
class Penanda {
  const Penanda(this.daftar, this.asal);

  final DaftarTanda daftar;
  final AsalSoal asal;

  SoalDitandai soal(String id, String kata) =>
      SoalDitandai(daftar, asal, id: '${asal.id}/$id', kata: kata);
}

/// Satu soal yang bisa ditandai, dipakai tombol "Tandai".
class SoalDitandai {
  const SoalDitandai(
    this.daftar,
    this.asal, {
    required this.id,
    required this.kata,
  });

  final DaftarTanda daftar;
  final AsalSoal asal;
  final String id;
  final String kata;

  AlasanTanda? get alasan => daftar.cari(id)?.alasan;

  Future<void> tandai(AlasanTanda alasan) =>
      daftar.simpan(Tanda(id: id, asal: asal.nama, kata: kata, alasan: alasan));
}

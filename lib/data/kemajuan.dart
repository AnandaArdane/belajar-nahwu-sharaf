import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pelajaran.dart' show Json;

/// Versi format kemajuan yang tersimpan di ponsel.
const formatKemajuan = 1;

/// Hasil satu pelajaran.
class KemajuanPelajaran {
  const KemajuanPelajaran._(this._json);

  final Json _json;

  /// Saat pertama kali lulus cek paham. Kosong kalau belum lulus.
  DateTime? get lulus => _waktu(_json['lulus']);

  /// Saat terakhir kali menyelesaikan latihan. Kosong kalau belum selesai.
  DateTime? get latihan => _waktu(_json['latihan']?['waktu']);

  /// Id soal yang pernah keliru di latihan terakhir.
  Set<String> get keliru => {...?_json['latihan']?['keliru']};

  static DateTime? _waktu(String? teks) =>
      teks == null ? null : DateTime.parse(teks);
}

/// Kemajuan pengguna, disimpan di ponsel menurut id pelajaran.
///
/// Setiap perubahan langsung ditulis. Penerima `Future`-nya boleh menunggu
/// sampai benar-benar tersimpan.
class Kemajuan extends ChangeNotifier {
  Kemajuan._(this._simpanan, this._jam, this._pelajaran, this._hari);

  static const _kunci = 'kemajuan';

  /// Simpanan yang tidak bisa dibaca dipindah ke sini, tidak dihapus.
  static const _kunciRusak = 'kemajuan-rusak';

  final SharedPreferencesAsync _simpanan;
  final DateTime Function() _jam;

  /// Disimpan apa adanya, termasuk pelajaran yang berkasnya sedang tidak ada.
  final Map<String, Json> _pelajaran;

  /// Tanggal belajar menurut jam ponsel, misalnya "2026-12-25".
  final Set<String> _hari;

  /// [jam] hanya diganti di tes.
  static Future<Kemajuan> buka([
    SharedPreferencesAsync? simpanan,
    DateTime Function() jam = DateTime.now,
  ]) async {
    simpanan ??= SharedPreferencesAsync();
    final teks = await simpanan.getString(_kunci);
    if (teks == null) return Kemajuan._(simpanan, jam, {}, {});
    try {
      final (pelajaran, hari) = _baca(teks);
      return Kemajuan._(simpanan, jam, pelajaran, hari);
    } on Object catch (galat) {
      debugPrint('Kemajuan tidak terbaca: $galat');
      await simpanan.setString(_kunciRusak, teks);
      return Kemajuan._(simpanan, jam, {}, {});
    }
  }

  static (Map<String, Json>, Set<String>) _baca(String teks) {
    final Json json = jsonDecode(teks);
    if (json['format'] != formatKemajuan) {
      throw FormatException('format ${json['format']} tidak dikenal');
    }
    final pelajaran = (json['pelajaran'] as Json).cast<String, Json>();
    for (final p in pelajaran.values.map(KemajuanPelajaran._)) {
      // Dibaca sekarang, supaya isi yang rusak ketahuan di sini.
      (p.lulus, p.latihan, p.keliru);
    }
    // Simpanan dari versi 0.2.0 belum punya bidang ini.
    return (pelajaran, {...?json['hari']});
  }

  KemajuanPelajaran pelajaran(String id) =>
      KemajuanPelajaran._(_pelajaran[id] ?? const {});

  bool sudahLulus(String id) => pelajaran(id).lulus != null;

  /// Ada cek paham yang lulus atau latihan yang selesai di tanggal [hari].
  bool belajarPada(DateTime hari) => _hari.contains(_tanggal(hari));

  /// Mencatat lulus cek paham. Mengulang pelajaran tidak mengganti waktunya.
  Future<void> catatLulus(String id) async {
    if (sudahLulus(id)) return;
    await _catat(id, {'lulus': _sekarang()});
  }

  /// Mencatat latihan yang selesai, dengan id soal yang pernah [keliru].
  Future<void> catatLatihan(String id, Set<String> keliru) => _catat(id, {
    'latihan': {'waktu': _sekarang(), 'keliru': keliru.toList()},
  });

  Future<void> _catat(String id, Json baru) {
    _pelajaran[id] = {...?_pelajaran[id], ...baru};
    _hari.add(_tanggal(_jam()));
    notifyListeners();
    return _simpanan.setString(
      _kunci,
      jsonEncode({
        'format': formatKemajuan,
        'pelajaran': _pelajaran,
        'hari': _hari.toList(),
      }),
    );
  }

  String _sekarang() => _jam().toUtc().toIso8601String();

  static String _tanggal(DateTime waktu) =>
      waktu.toLocal().toIso8601String().substring(0, 10);
}

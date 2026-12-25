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
  Kemajuan._(this._simpanan, this._pelajaran);

  static const _kunci = 'kemajuan';

  /// Simpanan yang tidak bisa dibaca dipindah ke sini, tidak dihapus.
  static const _kunciRusak = 'kemajuan-rusak';

  final SharedPreferencesAsync _simpanan;

  /// Disimpan apa adanya, termasuk pelajaran yang berkasnya sedang tidak ada.
  final Map<String, Json> _pelajaran;

  static Future<Kemajuan> buka([SharedPreferencesAsync? simpanan]) async {
    simpanan ??= SharedPreferencesAsync();
    final teks = await simpanan.getString(_kunci);
    if (teks == null) return Kemajuan._(simpanan, {});
    try {
      return Kemajuan._(simpanan, _baca(teks));
    } on Object catch (galat) {
      debugPrint('Kemajuan tidak terbaca: $galat');
      await simpanan.setString(_kunciRusak, teks);
      return Kemajuan._(simpanan, {});
    }
  }

  static Map<String, Json> _baca(String teks) {
    final Json json = jsonDecode(teks);
    if (json['format'] != formatKemajuan) {
      throw FormatException('format ${json['format']} tidak dikenal');
    }
    final pelajaran = (json['pelajaran'] as Json).cast<String, Json>();
    for (final p in pelajaran.values.map(KemajuanPelajaran._)) {
      // Dibaca sekarang, supaya isi yang rusak ketahuan di sini.
      (p.lulus, p.latihan, p.keliru);
    }
    return pelajaran;
  }

  KemajuanPelajaran pelajaran(String id) =>
      KemajuanPelajaran._(_pelajaran[id] ?? const {});

  bool sudahLulus(String id) => pelajaran(id).lulus != null;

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
    notifyListeners();
    return _simpanan.setString(
      _kunci,
      jsonEncode({'format': formatKemajuan, 'pelajaran': _pelajaran}),
    );
  }

  static String _sekarang() => DateTime.now().toUtc().toIso8601String();
}

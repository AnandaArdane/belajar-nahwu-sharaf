import '../data/pelajaran.dart';
import 'akar.dart';
import 'arti_ayat.dart';
import 'bedah.dart';
import 'buru.dart';
import 'cari_arti.dart';
import 'kembar.dart';
import 'kenapa.dart';
import 'ketuk_tanda.dart';
import 'latihan.dart';
import 'pasang_arti.dart';
import 'pilah.dart';
import 'pilih_arab.dart';
import 'tashrif.dart';

/// Semua jenis latihan. Kuncinya sama dengan `LATIHAN` di
/// `alat/pelajaran/soal.mjs`.
final _jenis = <String, BacaLatihan>{
  'akar': (json, materi, _) => LatihanAkar.baca(json, materi),
  'arti-ayat': (json, materi, _) => LatihanArtiAyat.baca(json, materi),
  'bedah': (json, materi, _) => LatihanBedah.baca(json, materi),
  'buru': (json, materi, _) => LatihanBuru.baca(json, materi),
  'cari-arti': LatihanCariArti.baca,
  'kembar': (json, materi, _) => LatihanKembar.baca(json, materi),
  'kenapa': (json, materi, _) => LatihanKenapa.baca(json, materi),
  'ketuk-tanda': (json, materi, pelajaran) =>
      JenisKetukTanda.baca(json, materi, pelajaran: pelajaran),
  'pasang-arti': (json, materi, _) => LatihanPasangArti.baca(json, materi),
  'pilah': (json, materi, _) => LatihanPilah.baca(json, materi),
  'pilih-arab': (json, materi, _) => LatihanPilihArab.baca(json, materi),
  'tashrif': (json, materi, _) => LatihanTashrif.baca(json, materi),
};

/// Membaca bidang `latihan` di berkas pelajaran atau penutup.
List<Latihan> bacaLatihan(Json berkas, Materi materi) {
  periksaFormat(berkas, 'Latihan ${berkas['id'] ?? berkas['tahap']}');
  // Penutup dikerjakan setelah semua pelajaran tahapnya, sebelum tahap berikut.
  final pelajaran = switch (berkas) {
    {'id': final String id} => id,
    {'tahap': final int tahap} => '${tahap + 1}.0',
    _ => throw const FormatException('Latihan tanpa id atau tahap'),
  };
  return [
    for (final Json json in berkas['latihan'])
      (_jenis[json['jenis']] ??
          (throw FormatException('Latihan ${json['jenis']} belum terdaftar')))(
        json,
        materi,
        pelajaran,
      ),
  ];
}

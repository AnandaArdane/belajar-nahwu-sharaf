import '../data/pelajaran.dart';
import 'arti_ayat.dart';
import 'buru.dart';
import 'latihan.dart';

/// Semua jenis latihan. Kuncinya sama dengan `LATIHAN` di
/// `alat/pelajaran/soal.mjs`.
const _jenis = <String, BacaLatihan>{
  'arti-ayat': LatihanArtiAyat.baca,
  'buru': LatihanBuru.baca,
};

/// Membaca bidang `latihan` di berkas pelajaran atau penutup.
List<Latihan> bacaLatihan(Json berkas, Materi materi) {
  periksaFormat(berkas, 'Latihan ${berkas['id'] ?? berkas['tahap']}');
  return [
    for (final Json json in berkas['latihan'])
      (_jenis[json['jenis']] ??
          (throw FormatException('Latihan ${json['jenis']} belum terdaftar')))(
        json,
        materi,
      ),
  ];
}

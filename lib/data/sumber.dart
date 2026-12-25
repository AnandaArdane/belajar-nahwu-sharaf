import 'pelajaran.dart';

/// Satu sumber data, huruf, atau kode yang dipakai aplikasi.
class SumberData {
  const SumberData({
    required this.isi,
    required this.nama,
    required this.lisensi,
    required this.tautan,
  });

  /// Yang diambil dari sumber ini, misalnya "Teks ayat".
  final String isi;
  final String nama;

  /// Lisensi, atau versinya kalau itu yang wajib dicantumkan.
  final String lisensi;
  final Uri tautan;
}

/// Isi `data/materi/sumber.json`.
List<SumberData> bacaSumber(Json json) => [
  for (final Json s in periksaFormat(json, 'sumber')['sumber'])
    SumberData(
      isi: s['isi'],
      nama: s['nama'],
      lisensi: s['lisensi'],
      tautan: Uri.parse(s['tautan']),
    ),
];

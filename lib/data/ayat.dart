import 'pelajaran.dart';

/// Satu ayat, atau sebagiannya, yang ditampilkan per kata.
class Ayat {
  const Ayat._(this.nomorSurah, this.surah, this.nomor, this.awal, this.kata);

  factory Ayat.baca(Json json, Materi materi) {
    // "1:2", atau "2:30:1-5" kalau hanya sebagian ayatnya.
    final [surah, ayat, ...sisa] = (json['lokasi'] as String).split(':');
    return Ayat._(
      surah,
      materi.surah(surah),
      int.parse(ayat),
      sisa.isEmpty ? 1 : int.parse(sisa.first.split('-').first),
      [...json['kata']],
    );
  }

  final String nomorSurah;

  /// Nama surahnya.
  final String surah;
  final int nomor;

  /// Nomor kata pertama di [kata].
  final int awal;

  /// Tanda waqaf ikut di kata sebelumnya, dipisah spasi.
  final List<String> kata;

  /// Bagian depan lokasi semua katanya, misalnya "1:2:".
  String get awalan => '$nomorSurah:$nomor:';

  /// Lokasi kata ke-[i] di [kata], misalnya "1:2:3".
  String lokasi(int i) => '$awalan${awal + i}';
}

/// Misalnya "al-'Ashr ayat 1 dan 2".
String letakAyat(List<Ayat> ayat) {
  final perSurah = <String, Set<int>>{};
  for (final a in ayat) {
    perSurah.putIfAbsent(a.surah, () => {}).add(a.nomor);
  }
  return [
    for (final MapEntry(:key, :value) in perSurah.entries)
      '$key ayat ${_deret([...value])}',
  ].join(', ');
}

String _deret(List<int> nomor) => switch (nomor) {
  [final satu] => '$satu',
  [final satu, final dua] => '$satu dan $dua',
  [final awal, ..., final akhir] when akhir - awal == nomor.length - 1 =>
    '$awal sampai $akhir',
  [...final awal, final akhir] => '${awal.join(', ')}, dan $akhir',
  [] => '',
};

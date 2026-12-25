import 'kemajuan.dart';
import 'pelajaran.dart';
import 'sesi.dart';

/// Surah di Beranda. Setiap katanya menyala setelah pelajarannya lulus.
class SurahMenyala {
  const SurahMenyala({
    required this.nama,
    required this.kata,
    required this.pelajaran,
  });

  final String nama;
  final List<String> kata;

  /// Id pelajaran yang menyalakan setiap [kata].
  final List<String> pelajaran;

  /// Nomor [kata] yang sudah menyala, mulai dari 0.
  Set<int> menyala(Kemajuan kemajuan) => _yang(kemajuan.sudahLulus);

  /// Nomor [kata] yang dinyalakan [sesi].
  Set<int> dari(Sesi sesi) =>
      _yang((id) => sesi.pelajaran.any((p) => p.id == id));

  Set<int> _yang(bool Function(String id) cocok) => {
    for (final (i, id) in pelajaran.indexed)
      if (cocok(id)) i,
  };
}

/// Isi `data/materi/menyala.json`.
List<SurahMenyala> bacaMenyala(Json json, Materi materi) => [
  for (final Json s in periksaFormat(json, 'menyala')['surah'])
    SurahMenyala(
      nama: materi.surah('${s['nomor']}'),
      kata: [for (final k in s['kata']) k['teks']],
      pelajaran: [for (final k in s['kata']) k['pelajaran']],
    ),
];

extension DaftarSurahMenyala on List<SurahMenyala> {
  /// Surah pertama yang belum menyala semuanya, atau yang terakhir.
  SurahMenyala sekarang(Kemajuan kemajuan) => firstWhere(
    (s) => s.menyala(kemajuan).length < s.kata.length,
    orElse: () => last,
  );
}

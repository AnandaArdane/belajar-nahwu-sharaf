import 'kemajuan.dart';
import 'pelajaran.dart';
import 'sesi.dart';

/// Pelajaran yang menyalakan satu kata, untuk disebut ke pengguna.
typedef AsalKata = ({String id, String judul, int tahap, String namaTahap});

class KataMenyala {
  const KataMenyala(this.teks, {required this.isi, required this.dari});

  final String teks;

  /// Arti atau jenis katanya, misalnya "Artinya “dan tidak”.".
  final String isi;
  final AsalKata dari;
}

/// Satu ayat di layar Ayat.
class AyatMenyala {
  const AyatMenyala({
    required this.surah,
    required this.nomor,
    required this.kata,
    required this.arti,
  });

  /// Nama surahnya.
  final String surah;
  final int nomor;
  final List<KataMenyala> kata;
  final String arti;

  /// Nomor [kata] yang sudah menyala, mulai dari 0.
  Set<int> menyala(Kemajuan kemajuan) => _yang(kata, kemajuan.sudahLulus);
}

/// Surah di Beranda. Setiap katanya menyala setelah pelajarannya lulus.
class SurahMenyala {
  SurahMenyala({required this.nama, required this.ayat});

  final String nama;
  final List<AyatMenyala> ayat;

  late final List<KataMenyala> _semua = [for (final a in ayat) ...a.kata];
  late final List<String> kata = [for (final k in _semua) k.teks];

  /// Nomor [kata] yang sudah menyala, mulai dari 0.
  Set<int> menyala(Kemajuan kemajuan) => _yang(_semua, kemajuan.sudahLulus);

  /// Nomor [kata] yang dinyalakan [sesi].
  Set<int> dari(Sesi sesi) => _yang(_semua, sesi.memuat);

  /// Ayat dengan kata terbanyak yang dinyalakan [sesi]. Kalau sama banyak,
  /// yang terakhir. Sesi yang tidak menyalakan kata mendapat ayat yang sudah
  /// ada kata menyalanya, bergantian menurut [urutan] sesinya.
  AyatMenyala? _ayat(Sesi sesi, Kemajuan kemajuan, int urutan) {
    AyatMenyala? terpilih;
    var terbanyak = 1;
    for (final a in ayat) {
      final jumlah = _yang(a.kata, sesi.memuat).length;
      if (jumlah >= terbanyak) (terpilih, terbanyak) = (a, jumlah);
    }
    if (terpilih != null) return terpilih;
    final dikenal = [
      for (final a in ayat)
        if (a.menyala(kemajuan).isNotEmpty) a,
    ];
    return dikenal.isEmpty ? null : dikenal[urutan % dikenal.length];
  }
}

Set<int> _yang(List<KataMenyala> kata, bool Function(String id) cocok) => {
  for (final (i, k) in kata.indexed)
    if (cocok(k.dari.id)) i,
};

/// Isi `data/materi/menyala.json`. [asal] mencari judul dan tahap pelajaran
/// menurut id-nya.
List<SurahMenyala> bacaMenyala(
  Json json,
  Materi materi, {
  required AsalKata Function(String id) asal,
}) => [
  for (final Json s in periksaFormat(json, 'menyala')['surah'])
    _bacaSurah(s, materi.surah('${s['nomor']}'), asal),
];

SurahMenyala _bacaSurah(
  Json json,
  String nama,
  AsalKata Function(String id) asal,
) {
  final perAyat = <String, List<KataMenyala>>{};
  for (final Json k in json['kata']) {
    // Lokasinya "surah:ayat:kata".
    final nomor = (k['lokasi'] as String).split(':')[1];
    perAyat
        .putIfAbsent(nomor, () => [])
        .add(KataMenyala(k['teks'], isi: k['isi'], dari: asal(k['pelajaran'])));
  }
  return SurahMenyala(
    nama: nama,
    ayat: [
      for (final MapEntry(key: nomor, value: kata) in perAyat.entries)
        AyatMenyala(
          surah: nama,
          nomor: int.parse(nomor),
          kata: kata,
          arti: json['arti'][nomor],
        ),
    ],
  );
}

extension DaftarSurahMenyala on List<SurahMenyala> {
  /// Surah pertama yang belum menyala semuanya, atau yang terakhir.
  SurahMenyala sekarang(Kemajuan kemajuan) => firstWhere(
    (s) => s.menyala(kemajuan).length < s.kata.length,
    orElse: () => last,
  );

  /// Surah yang katanya dinyalakan [sesi], atau [sekarang]. Surah yang baru
  /// habis menyala tetap tampil di hasil sesinya, walaupun Beranda sudah
  /// pindah ke surah berikutnya.
  SurahMenyala untuk(Sesi sesi, Kemajuan kemajuan) => firstWhere(
    (s) => s.dari(sesi).isNotEmpty,
    orElse: () => sekarang(kemajuan),
  );

  /// Ayat yang dibaca di akhir [sesi], yang letaknya [urutan] di jalur. Kosong
  /// selama belum ada kata yang menyala, dan untuk penutup, karena ayatnya
  /// sudah tampil di hasilnya.
  AyatMenyala? ayatUntuk(Sesi sesi, Kemajuan kemajuan, int urutan) =>
      sesi is Penutup
      ? null
      : untuk(sesi, kemajuan)._ayat(sesi, kemajuan, urutan);
}

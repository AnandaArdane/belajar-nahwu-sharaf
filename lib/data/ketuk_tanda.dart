import 'pelajaran.dart';

/// Latihan `ketuk-tanda`: mencari bagian kata yang menjadi tandanya.
class LatihanKetukTanda {
  const LatihanKetukTanda({
    required this.judul,
    required this.petunjuk,
    required this.bukan,
    required this.terlewat,
    required this.soal,
  });

  factory LatihanKetukTanda.baca(
    Json json,
    Materi materi, {
    required String pelajaran,
  }) => LatihanKetukTanda(
    judul: json['judul'],
    petunjuk: json['petunjuk'],
    bukan: json['bukan'],
    terlewat: json['terlewat'],
    soal: [
      for (final s in json['soal'])
        SoalKetukTanda.baca(s, materi, pelajaran: pelajaran),
    ],
  );

  final String judul;

  /// Sebelum ada yang diketuk.
  final String petunjuk;

  /// Setelah mengetuk bagian yang bukan tanda.
  final String bukan;

  /// Setelah memilih "Tidak ada tanda", padahal ada.
  final String terlewat;
  final List<SoalKetukTanda> soal;
}

class SoalKetukTanda {
  const SoalKetukTanda({
    required this.id,
    required this.kata,
    required this.nama,
    required this.tanda,
    required this.alasan,
  });

  factory SoalKetukTanda.baca(
    Json json,
    Materi materi, {
    required String pelajaran,
  }) {
    final Json jawab = json['jawab'];
    return SoalKetukTanda(
      id: json['id'],
      kata: KataArab.baca(json['kata'], materi),
      nama: jawab.isEmpty
          ? 'Tanpa tanda'
          : 'Tanda ${jawab.values.map((s) => materi.sebutanSyarat(s)).join(' dan ')}',
      tanda: {
        for (final MapEntry(:key, :value) in jawab.entries)
          int.parse(key): materi.syarat(value),
      },
      alasan: bacaKalimat(json['alasan'], materi, pelajaran: pelajaran),
    );
  }

  final String id;
  final KataArab kata;

  /// Yang dilatih soal ini, misalnya "Tanda tanwin".
  final String nama;

  /// Nomor bagian yang menjadi tanda, dan nama tandanya. Kosong kalau katanya
  /// tidak punya tanda.
  final Map<int, String> tanda;

  /// Penjelasan setelah dijawab. Istilahnya bisa diketuk.
  final List<PotonganKalimat> alasan;
}

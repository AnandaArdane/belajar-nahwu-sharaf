import 'kemajuan.dart';

/// Letak satu pelajaran di jalur belajar, untuk halaman judulnya.
class Posisi {
  const Posisi({
    required this.id,
    required this.tahap,
    required this.namaTahap,
    required this.setahap,
    this.sebelum,
  });

  final String id;
  final int tahap;
  final String namaTahap;

  /// Id semua pelajaran di tahap ini, berurutan.
  final List<String> setahap;

  /// Kosong di pelajaran pertama.
  final ({String id, String judul})? sebelum;

  /// Urutannya di dalam tahap, mulai dari 1.
  int get ke => setahap.indexOf(id) + 1;

  /// Judul [sebelum], hanya kalau memang sudah lulus.
  String? sudahDipelajari(Kemajuan kemajuan) => switch (sebelum) {
    (:final id, :final judul) when kemajuan.sudahLulus(id) => judul,
    _ => null,
  };
}

import 'kemajuan.dart';

/// Letak satu pelajaran di jalur belajar, untuk halaman awalnya.
class Posisi {
  const Posisi({
    required this.id,
    required this.tahap,
    required this.namaTahap,
    required this.setahap,
    this.sebelum,
    this.sesudah,
  });

  final String id;
  final int tahap;
  final String namaTahap;

  /// Id semua pelajaran di tahap ini, berurutan.
  final List<String> setahap;

  /// Kosong di pelajaran pertama.
  final PelajaranSebelum? sebelum;

  /// Judul pelajaran berikutnya. Kosong di pelajaran terakhir.
  final String? sesudah;

  /// Urutannya di dalam tahap, mulai dari 1.
  int get ke => setahap.indexOf(id) + 1;

  /// [sebelum], hanya kalau memang sudah lulus.
  ({String judul, String inti})? sudahDipelajari(Kemajuan kemajuan) =>
      switch (sebelum) {
        (:final id, :final judul, :final inti?) when kemajuan.sudahLulus(id) =>
          (judul: judul, inti: inti),
        _ => null,
      };
}

/// [inti] kosong kalau berkas pelajarannya belum ada.
typedef PelajaranSebelum = ({String id, String judul, String? inti});

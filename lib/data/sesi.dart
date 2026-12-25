import '../latihan/latihan.dart';
import 'kemajuan.dart';
import 'pelajaran.dart';

/// Pelajaran yang dikerjakan sekali jalan, lalu ditutup latihannya. Pelajaran
/// tanpa latihan digabung dengan pelajaran sesudahnya, seperti 2.2 dan 2.3.
class Sesi {
  Sesi(this.pelajaran, this.latihan) : assert(pelajaran.isNotEmpty);

  final List<Pelajaran> pelajaran;

  /// Berasal dari pelajaran terakhir. Kosong kalau berkasnya belum ada.
  final List<Latihan> latihan;

  Ringkasan? get ringkasan => pelajaran.last.ringkasan;

  /// Hasil latihan disimpan dengan id ini.
  String get idLatihan => pelajaran.last.id;

  /// Semua cek pahamnya sudah lulus.
  bool sudahLulus(Kemajuan kemajuan) =>
      pelajaran.every((p) => kemajuan.sudahLulus(p.id));

  bool sudahSelesai(Kemajuan kemajuan) =>
      sudahLulus(kemajuan) &&
      (latihan.isEmpty || kemajuan.pelajaran(idLatihan).latihan != null);
}

/// Mengelompokkan [pelajaran] yang sudah berurutan.
List<Sesi> susunSesi(Iterable<(Pelajaran, List<Latihan>)> pelajaran) {
  final hasil = <Sesi>[];
  var kumpulan = <Pelajaran>[];
  for (final (p, latihan) in pelajaran) {
    kumpulan.add(p);
    if (latihan.isEmpty) continue;
    hasil.add(Sesi(kumpulan, latihan));
    kumpulan = [];
  }
  if (kumpulan.isNotEmpty) hasil.add(Sesi(kumpulan, const []));
  return hasil;
}

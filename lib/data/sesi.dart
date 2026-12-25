import '../latihan/latihan.dart';
import 'kemajuan.dart';
import 'pelajaran.dart';
import 'posisi.dart';

/// Pelajaran yang dikerjakan sekali jalan, lalu ditutup latihannya, seperti 2.2
/// dan 2.3. Pengelompokannya dari `data/materi/jalur.json`.
class Sesi {
  Sesi(this.pelajaran, this.latihan, {required this.posisi})
    : assert(pelajaran.isNotEmpty && pelajaran.length == posisi.length);

  final List<Pelajaran> pelajaran;

  /// Letak setiap [pelajaran], dengan urutan yang sama.
  final List<Posisi> posisi;

  /// Berasal dari pelajaran terakhir. Kosong kalau berkasnya belum ada.
  final List<Latihan> latihan;

  Ringkasan? get ringkasan => pelajaran.last.ringkasan;

  /// Hasil latihan disimpan dengan id ini.
  String get idLatihan => pelajaran.last.id;

  /// Perkiraan lamanya, dibulatkan ke atas ke kelipatan lima menit.
  int get menit {
    final langkah = pelajaran.expand((p) => p.langkah).length;
    final soal = latihan.expand((l) => l.idSoal).length;
    final detik = langkah * 30 + pelajaran.length * 60 + soal * 45;
    return (detik / 300).ceil() * 5;
  }

  /// Semua cek pahamnya sudah lulus.
  bool sudahLulus(Kemajuan kemajuan) =>
      pelajaran.every((p) => kemajuan.sudahLulus(p.id));

  bool sudahSelesai(Kemajuan kemajuan) =>
      sudahLulus(kemajuan) &&
      (latihan.isEmpty || kemajuan.pelajaran(idLatihan).latihan != null);
}

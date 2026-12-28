import '../latihan/latihan.dart';
import 'kemajuan.dart';
import 'pelajaran.dart';
import 'posisi.dart';

/// Pelajaran yang dikerjakan sekali jalan, lalu ditutup latihannya, seperti 2.2
/// dan 2.3. Pengelompokannya dari `data/materi/jalur.json`.
class Sesi {
  Sesi(this.pelajaran, this.latihan, {required this.posisi, String? pendek})
    : assert(pelajaran.isNotEmpty && pelajaran.length == posisi.length),
      materi = pendek ?? pelajaran.last.pendek;

  Sesi._tanpaPelajaran(this.latihan, this.materi)
    : pelajaran = const [],
      posisi = const [];

  /// Nama pendek yang tetap terlihat selama ringkasan dan latihannya.
  final String materi;

  final List<Pelajaran> pelajaran;

  /// Letak setiap [pelajaran], dengan urutan yang sama.
  final List<Posisi> posisi;

  /// Berasal dari pelajaran terakhir. Kosong kalau berkasnya belum ada.
  final List<Latihan> latihan;

  Ringkasan? get ringkasan => pelajaran.last.ringkasan;

  bool memuat(String id) => pelajaran.any((p) => p.id == id);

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

  /// Ada cek pahamnya yang sudah lulus.
  bool sudahMulai(Kemajuan kemajuan) =>
      pelajaran.any((p) => kemajuan.sudahLulus(p.id));

  /// Saat semua materinya selesai dipelajari untuk pertama kali. Kosong kalau
  /// belum.
  DateTime? dipelajari(Kemajuan kemajuan) => sudahLulus(kemajuan)
      ? pelajaran
            .map((p) => kemajuan.pelajaran(p.id).lulus!)
            .reduce((a, b) => a.isAfter(b) ? a : b)
      : null;

  bool sudahSelesai(Kemajuan kemajuan) =>
      sudahLulus(kemajuan) &&
      (latihan.isEmpty || kemajuan.pelajaran(idLatihan).latihan != null);
}

/// Satu ayat di hasil penutup. [menyala] adalah nomor kata yang ditanyakan di
/// latihannya, mulai dari 0.
typedef AyatHasil = ({List<String> kata, Set<int> menyala, String arti});

/// Ujian penutup satu tahap, dikerjakan setelah semua sesi tahapnya. Isinya
/// dari `data/penutup/`.
class Penutup extends Sesi {
  Penutup({
    required this.tahap,
    required this.judul,
    required List<Latihan> latihan,
    required this.isi,
    required this.ayat,
  }) : assert(latihan.isNotEmpty),
       super._tanpaPelajaran(latihan, 'Penutup Tahap $tahap');

  factory Penutup.baca(Json json, List<Latihan> latihan) {
    final Json hasil = periksaFormat(json, 'penutup')['hasil'];
    return Penutup(
      tahap: json['tahap'],
      judul: json['judul'],
      latihan: latihan,
      isi: hasil['isi'],
      ayat: [
        for (final Json a in hasil['ayat'])
          (kata: [...a['kata']], menyala: {...a['tandai']}, arti: a['arti']),
      ],
    );
  }

  final int tahap;

  /// Ayat yang diujikan, misalnya "al-Fatihah ayat 1–3".
  final String judul;

  /// Kalimat di layar hasilnya.
  final String isi;
  final List<AyatHasil> ayat;

  @override
  Ringkasan? get ringkasan => null;

  @override
  String get idLatihan => 'tahap-$tahap';

  @override
  DateTime? dipelajari(Kemajuan kemajuan) {
    final hasil = kemajuan.pelajaran(idLatihan);
    return hasil.latihanPertama ?? hasil.latihan;
  }

  /// Tidak ada cek pahamnya, jadi lulus berarti semua soalnya sudah benar.
  @override
  bool sudahLulus(Kemajuan kemajuan) =>
      kemajuan.pelajaran(idLatihan).latihan != null;
}

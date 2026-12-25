import '../latihan/latihan.dart';
import 'jalur.dart';
import 'kemajuan.dart';
import 'pelajaran.dart';
import 'sesi.dart';

/// Tampilan kartu latihan yang sudah terbuka.
enum GayaPilihan { biru, kuning, ungu }

/// Satu latihan di [sesi], bahan untuk dikerjakan di luar sesinya.
typedef BahanLatihan = ({Sesi sesi, Latihan latihan});

/// Satu baris di layar "Mau latihan apa?", dari `data/materi/latihan.json`.
class PilihanLatihan {
  const PilihanLatihan({
    required this.judul,
    required this.isi,
    required this.tahap,
    required this.kartu,
    required this.bahan,
  });

  final String judul;
  final String isi;

  /// Nomor tahap yang pertama kali memuatnya.
  final int tahap;

  /// Kosong selama belum ada pelajaran yang memuat latihannya.
  final ({GayaPilihan gaya, KataArab kata})? kartu;

  /// Semua latihan sejenis di jalur belajar, menurut urutannya.
  final List<BahanLatihan> bahan;

  /// Bahan yang semua cek pahamnya sudah lulus.
  Iterable<BahanLatihan> _dipelajari(Kemajuan kemajuan) =>
      bahan.where((b) => b.sesi.sudahLulus(kemajuan));

  bool terbuka(Kemajuan kemajuan) => _dipelajari(kemajuan).isNotEmpty;

  /// Bahan yang paling lama tidak dilatih, supaya semuanya bergiliran. Kosong
  /// kalau belum [terbuka].
  BahanLatihan? berikutnya(Kemajuan kemajuan) {
    DateTime? waktu(BahanLatihan b) =>
        kemajuan.terakhirDilatih(b.sesi.idLatihan, b.latihan.idSoal);
    BahanLatihan? hasil;
    for (final b in _dipelajari(kemajuan)) {
      final ini = waktu(b);
      if (ini == null) return b;
      if (hasil == null || ini.isBefore(waktu(hasil)!)) hasil = b;
    }
    return hasil;
  }
}

/// [berkas] adalah isi berkas pelajaran menurut id-nya, untuk mencocokkan jenis
/// latihannya.
List<PilihanLatihan> bacaPilihanLatihan(
  Json json,
  Materi materi, {
  required Jalur jalur,
  required Map<String, Json> berkas,
}) {
  bool cocok(Json pilihan, Json latihan) =>
      pilihan['jenis'] == latihan['jenis'] &&
      switch (pilihan['cari']) {
        final String cari =>
          materi.jenisSyarat([...latihan['syarat']]).name == cari,
        _ => true,
      };

  PilihanLatihan baca(Json p) {
    final bahan = [
      for (final sesi in jalur.sesi)
        if (berkas[sesi.idLatihan]?['latihan'] case final List daftar)
          for (final (i, l) in daftar.indexed)
            if (cocok(p, l)) (sesi: sesi, latihan: sesi.latihan[i]),
    ];
    final Json? kartu = p['kartu'];
    if (kartu == null && bahan.isNotEmpty) {
      throw FormatException('Latihan ${p['judul']} belum punya kartu');
    }
    return PilihanLatihan(
      judul: p['judul'],
      isi: p['isi'],
      tahap: p['tahap'],
      kartu: kartu == null
          ? null
          : (
              gaya: GayaPilihan.values.byName(kartu['gaya']),
              kata: KataArab.baca(kartu['kata'], materi),
            ),
      bahan: bahan,
    );
  }

  return [
    for (final Json p in periksaFormat(json, 'latihan')['latihan']) baca(p),
  ];
}

import '../gaya/warna.dart';
import '../latihan/latihan.dart';
import 'kemajuan.dart';
import 'pelajaran.dart';
import 'sesi.dart';

enum KeadaanSesi {
  selesai,

  /// Yang dibuka tombol di Beranda.
  sekarang,

  /// Sudah boleh dibuka, tetapi bukan [sekarang].
  terbuka,
  terkunci,

  /// Berkas pelajarannya belum lengkap.
  belumAda,
}

/// Satu baris di jalur belajar.
class SesiJalur {
  const SesiJalur(this.judul, this.sesi);

  final String judul;

  /// Kosong kalau ada berkas pelajarannya yang belum ada.
  final Sesi? sesi;
}

class TahapJalur {
  const TahapJalur({
    required this.nomor,
    required this.nama,
    required this.isi,
    required this.jenis,
    required this.sesi,
  });

  final int nomor;
  final String nama;

  /// Isinya dalam beberapa kata.
  final String isi;

  /// Jenis kata yang dibahas. Kosong kalau tidak khusus satu jenis.
  final JenisKartu? jenis;
  final List<SesiJalur> sesi;

  bool sudahSelesai(Kemajuan kemajuan) =>
      sesi.every((s) => s.sesi?.sudahSelesai(kemajuan) ?? false);
}

/// Urutan belajar dari `data/materi/jalur.json`.
class Jalur {
  Jalur(this.tahap)
    : sesi = [
        for (final t in tahap)
          for (final s in t.sesi) ?s.sesi,
      ];

  /// Sesi yang [pelajaran]-nya belum lengkap tetap tampil di jalur, tetapi
  /// belum bisa dibuka.
  factory Jalur.baca(
    Json json,
    Map<String, (Pelajaran, List<Latihan>)> pelajaran, [
    Map<int, Penutup> penutup = const {},
  ]) {
    Sesi? sesi(List<String> id) {
      final isi = [for (final i in id) ?pelajaran[i]];
      return isi.length < id.length
          ? null
          : Sesi([for (final (p, _) in isi) p], isi.last.$2);
    }

    TahapJalur tahap(Json t) {
      final baris = [
        for (final Json s in t['sesi'])
          SesiJalur(s['judul'], sesi([...s['pelajaran']])),
      ];
      return TahapJalur(
        nomor: t['nomor'],
        nama: t['nama'],
        isi: t['isi'],
        jenis: switch (t['warna']) {
          final String warna => JenisKartu.values.byName(warna),
          _ => null,
        },
        sesi: [
          ...baris,
          // Belum bisa dibuka selama masih ada pelajaran yang belum tersedia,
          // karena katanya belum semua diajarkan.
          if (penutup[t['nomor']] case final p?)
            SesiJalur(
              'Penutup: ${p.judul}',
              baris.every((s) => s.sesi != null) ? p : null,
            ),
        ],
      );
    }

    return Jalur([
      for (final Json t in periksaFormat(json, 'jalur')['tahap']) tahap(t),
    ]);
  }

  final List<TahapJalur> tahap;

  /// Semua sesi yang berkasnya sudah ada, menurut urutannya.
  final List<Sesi> sesi;

  /// Sesi pertama yang belum selesai. Kalau semuanya sudah selesai, sesi
  /// terakhir bisa diulang.
  Sesi sekarang(Kemajuan kemajuan) => sesi.firstWhere(
    (s) => !s.sudahSelesai(kemajuan),
    orElse: () => sesi.last,
  );

  /// Nomor tahap sesudah [tahap]. Kosong kalau itu yang terakhir.
  int? sesudah(int tahap) =>
      this.tahap.skipWhile((t) => t.nomor != tahap).elementAtOrNull(1)?.nomor;

  /// Tahap yang memuat [sekarang].
  TahapJalur tahapSekarang(Kemajuan kemajuan) {
    final sekarang = this.sekarang(kemajuan);
    return tahap.firstWhere((t) => t.sesi.any((s) => s.sesi == sekarang));
  }

  /// Sesi terbuka setelah semua cek paham dan penutup sebelumnya lulus. Sesi
  /// yang berkasnya belum ada tidak menghalangi sesi sesudahnya.
  KeadaanSesi keadaan(SesiJalur baris, Kemajuan kemajuan) {
    final sesi = baris.sesi;
    if (sesi == null) return KeadaanSesi.belumAda;
    if (sesi.sudahSelesai(kemajuan)) return KeadaanSesi.selesai;
    if (sesi == sekarang(kemajuan)) return KeadaanSesi.sekarang;
    return this.sesi
            .takeWhile((s) => s != sesi)
            .every((s) => s.sudahLulus(kemajuan))
        ? KeadaanSesi.terbuka
        : KeadaanSesi.terkunci;
  }
}

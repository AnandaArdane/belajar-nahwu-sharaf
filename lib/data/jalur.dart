import '../gaya/warna.dart';
import '../latihan/latihan.dart';
import 'kemajuan.dart';
import 'pelajaran.dart';
import 'posisi.dart';
import 'sesi.dart';

enum KeadaanSesi {
  selesai,

  /// Yang dibuka tombol di Beranda.
  sekarang,

  /// Sudah dimulai, tetapi bukan [sekarang]. Hanya ada kalau kemajuannya dari
  /// versi yang belum membatasi satu sesi baru sehari, atau di versi development.
  terbuka,

  /// Sesi berikutnya, setelah hari ini ada materi baru.
  besok,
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
  Jalur(this.tahap, {this.bebas = false})
    : sesi = [
        for (final t in tahap)
          for (final s in t.sesi) ?s.sesi,
      ];

  /// Sesi yang [pelajaran]-nya belum lengkap tetap tampil di jalur, tetapi
  /// belum bisa dibuka. [judul] adalah judul semua pelajaran di kurikulum.
  factory Jalur.baca(
    Json json,
    Map<String, (Pelajaran, List<Latihan>)> pelajaran, {
    required Map<String, String> judul,
    Map<int, Penutup> penutup = const {},
    bool bebas = false,
  }) {
    final posisi = _bacaPosisi(
      periksaFormat(json, 'jalur')['tahap'],
      judul: judul,
    );
    Sesi? sesi(List<String> id, String? pendek) {
      final isi = [for (final i in id) ?pelajaran[i]];
      return isi.length < id.length
          ? null
          : Sesi(
              [for (final (p, _) in isi) p],
              isi.last.$2,
              posisi: [for (final i in id) posisi[i]!],
              pendek: pendek,
            );
    }

    TahapJalur tahap(Json t) {
      final baris = [
        for (final Json s in t['sesi'])
          SesiJalur(s['judul'], sesi([...s['pelajaran']], s['pendek'])),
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

    return Jalur([for (final Json t in json['tahap']) tahap(t)], bebas: bebas);
  }

  static Map<String, Posisi> _bacaPosisi(
    List tahap, {
    required Map<String, String> judul,
  }) {
    String judulDari(String id) =>
        judul[id] ??
        (throw FormatException('Pelajaran $id tidak ada di kurikulum'));

    final setahap = [
      for (final t in tahap)
        [for (final s in t['sesi']) ...(s['pelajaran'] as List).cast<String>()],
    ];
    final semua = [for (final t in setahap) ...t];
    String? sebelum(String id) =>
        id == semua.first ? null : semua[semua.indexOf(id) - 1];
    return {
      for (final (i, t) in tahap.indexed)
        for (final id in setahap[i])
          id: Posisi(
            id: id,
            tahap: t['nomor'],
            namaTahap: t['nama'],
            setahap: setahap[i],
            sebelum: switch (sebelum(id)) {
              final lalu? => (id: lalu, judul: judulDari(lalu)),
              null => null,
            },
          ),
    };
  }

  final List<TahapJalur> tahap;

  /// Semua sesi boleh dibuka kapan saja, dan selalu dari halaman judulnya.
  /// Hanya di versi development.
  final bool bebas;

  /// Semua sesi yang berkasnya sudah ada, menurut urutannya.
  final List<Sesi> sesi;

  /// Sesi pertama yang belum selesai. Kalau semuanya sudah selesai, sesi
  /// terakhir bisa diulang.
  Sesi sekarang(Kemajuan kemajuan) => sesi.firstWhere(
    (s) => !s.sudahSelesai(kemajuan),
    orElse: () => sesi.last,
  );

  /// Sesi baru yang terbuka besok, karena hari ini sudah ada materi baru. Kosong
  /// kalau sesinya sudah boleh dibuka, atau tidak ada lagi yang tersedia.
  SesiJalur? besok(Kemajuan kemajuan) {
    final sekarang = this.sekarang(kemajuan);
    return bebas ||
            sekarang == sesi.first ||
            sekarang.sudahSelesai(kemajuan) ||
            sekarang.sudahMulai(kemajuan) ||
            !kemajuan.adaMateriBaru
        ? null
        : tahap.expand((t) => t.sesi).firstWhere((s) => s.sesi == sekarang);
  }

  /// Sesi yang terakhir selesai sebelum [sekarang]. Kosong kalau belum ada.
  Sesi? sebelumSekarang(Kemajuan kemajuan) {
    final letak = sesi.indexOf(sekarang(kemajuan));
    return letak == 0 ? null : sesi[letak - 1];
  }

  /// Id pelajaran terakhir yang sudah lulus. Kalau belum ada, yang pertama.
  String terakhirLulus(Kemajuan kemajuan) => sesi
      .expand((s) => s.pelajaran)
      .map((p) => p.id)
      .lastWhere(kemajuan.sudahLulus, orElse: () => '${tahap.first.nomor}.1');

  /// Tahap pelajaran [id], juga kalau berkasnya belum ada.
  TahapJalur tahapDari(String id) {
    final nomor = int.parse(id.split('.').first);
    return tahap.firstWhere((t) => t.nomor == nomor);
  }

  /// Nomor tahap sesudah [tahap]. Kosong kalau itu yang terakhir.
  int? sesudah(int tahap) =>
      this.tahap.skipWhile((t) => t.nomor != tahap).elementAtOrNull(1)?.nomor;

  /// Tahap yang memuat [sekarang].
  TahapJalur tahapSekarang(Kemajuan kemajuan) {
    final sekarang = this.sekarang(kemajuan);
    return tahap.firstWhere((t) => t.sesi.any((s) => s.sesi == sekarang));
  }

  /// Sesi terbuka setelah semua sesi sebelumnya selesai, paling banyak satu sesi
  /// baru sehari. Sesi yang berkasnya belum ada tidak menghalangi sesi
  /// sesudahnya.
  KeadaanSesi keadaan(SesiJalur baris, Kemajuan kemajuan) {
    final sesi = baris.sesi;
    if (sesi == null) return KeadaanSesi.belumAda;
    if (sesi.sudahSelesai(kemajuan)) return KeadaanSesi.selesai;
    if (sesi == sekarang(kemajuan)) {
      return besok(kemajuan) == null ? KeadaanSesi.sekarang : KeadaanSesi.besok;
    }
    return bebas || sesi.sudahMulai(kemajuan)
        ? KeadaanSesi.terbuka
        : KeadaanSesi.terkunci;
  }
}

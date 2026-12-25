import '../gaya/warna.dart';
import 'cek_paham.dart';

/// Versi format berkas di `data/`. Sama dengan `FORMAT` di `alat/pelajaran/konteks.mjs`.
const formatData = 1;

typedef Json = Map<String, dynamic>;

/// Menolak berkas yang formatnya belum dikenal aplikasi ini.
Json periksaFormat(Json json, String nama) => json['format'] == formatData
    ? json
    : throw FormatException('$nama: format ${json['format']} tidak dikenal');

/// Data bersama yang dirujuk berkas pelajaran: nama surah, istilah, syarat, dan
/// kosakata.
class Materi {
  Materi({
    required Json surah,
    required Json istilah,
    required Json syarat,
    required Iterable<Json> kosakata,
  }) : _surah = periksaFormat(surah, 'surah')['nama'],
       _istilah = periksaFormat(istilah, 'istilah')['istilah'],
       _syarat = periksaFormat(syarat, 'syarat')['syarat'],
       _kosakata = {
         for (final berkas in kosakata)
           for (final Json k in periksaFormat(berkas, 'kosakata')['kata'])
             k['id']: k,
       };

  final Json _surah;
  final Json _istilah;
  final Json _syarat;
  final Map<String, Json> _kosakata;

  String surah(String nomor) =>
      _surah[nomor] ?? (throw FormatException('Surah $nomor tidak ada'));

  /// Nama syarat untuk pengguna, misalnya "Tanwin".
  String syarat(String id) =>
      _syarat[id]?['nama'] ?? (throw FormatException('Syarat $id tidak ada'));

  Json kosakata(String id) =>
      _kosakata[id] ?? (throw FormatException('Kosakata $id tidak ada'));

  /// Ringkasan istilah, dilihat dari [pelajaran] yang sedang dibuka.
  Istilah istilah(String id, {required String pelajaran}) =>
      switch (_istilah[id]) {
        {'arti': String _} && final Json json => Istilah.baca(
          json,
          this,
          pelajaran: pelajaran,
        ),
        _ => throw FormatException('Istilah $id belum punya ringkasan'),
      };

  /// Jenis kata yang memenuhi semua [syarat] ini, untuk warnanya.
  JenisKartu jenisSyarat(Iterable<String> syarat) {
    final jenis = {for (final id in syarat) _syarat[id]?['berarti'] as String?};
    return switch (jenis.toList()) {
      [final String satu] => JenisKartu.values.byName(satu),
      _ => throw FormatException('Jenis kata $syarat tidak jelas'),
    };
  }
}

/// Kata atau frasa Arab dari ayat atau kosakata.
class KataArab {
  const KataArab({
    required this.bagian,
    required this.tandai,
    required this.surah,
    required this.ayat,
    this.arti,
  });

  factory KataArab.baca(Json json, Materi materi) {
    final kosakata = switch (json['kosakata']) {
      final String id => materi.kosakata(id),
      _ => null,
    };
    final List? arti = kosakata?['arti'];
    final String teks = kosakata?['ar'] ?? json['teks'];
    final String lokasi = arti?.first['lokasi'] ?? json['lokasi'];
    final [surah, ayat, ...] = lokasi.split(':');
    return KataArab(
      bagian: [
        ...json['bagian'] ?? [teks],
      ],
      tandai: {...json['tandai'] ?? const []},
      surah: materi.surah(surah),
      ayat: ayat,
      arti: arti?.map((a) => a['arti']).join(', '),
    );
  }

  final List<String> bagian;

  /// Nomor [bagian] yang diwarnai, mulai dari 0.
  final Set<int> tandai;
  final String surah;
  final String ayat;

  /// Hanya ada kalau katanya dari kosakata.
  final String? arti;

  String get teks => bagian.join();
}

/// Isi kartu di layar penjelasan. Jenis baru didaftarkan di [_visual], dan
/// tampilannya di `KartuVisual`.
sealed class Visual {
  const Visual();

  factory Visual.baca(Json json, Materi materi) {
    final baca =
        _visual[json['jenis']] ??
        (throw FormatException('Visual ${json['jenis']} belum terdaftar'));
    return baca(json, materi);
  }
}

final _visual = <String, Visual Function(Json, Materi)>{
  'kata': (json, materi) => VisualKata(KataArab.baca(json['kata'], materi)),
  'daftar': (json, materi) => VisualDaftar(_bacaBaris(json['baris'], materi)),
  'banding': (json, materi) => VisualBanding(_bacaBaris(json['baris'], materi)),
  'geser': (json, materi) => VisualGeser(KataArab.baca(json['kata'], materi), [
    for (final b in json['baris']) (label: b['label'], teks: b['teks']),
  ]),
};

typedef BarisKata = ({String? label, KataArab kata});

List<BarisKata> _bacaBaris(List baris, Materi materi) => [
  for (final b in baris)
    (label: b['label'], kata: KataArab.baca(b['kata'], materi)),
];

/// Satu kata besar.
class VisualKata extends Visual {
  const VisualKata(this.kata);

  final KataArab kata;
}

/// Beberapa contoh dengan tanda yang sama.
class VisualDaftar extends Visual {
  const VisualDaftar(this.baris);

  final List<BarisKata> baris;
}

/// Contoh, lalu yang mirip tetapi bukan contoh.
class VisualBanding extends Visual {
  const VisualBanding(this.baris);

  final List<BarisKata> baris;
}

/// Kata yang artinya bergeser. Baris terakhir adalah arti yang benar.
class VisualGeser extends Visual {
  const VisualGeser(this.kata, this.baris);

  final KataArab kata;
  final List<({String label, String teks})> baris;
}

/// Kapan sebuah istilah diajarkan, dilihat dari pelajaran yang sedang dibuka.
enum WaktuIstilah { nanti, sekarang, sudah, dikenalkan }

/// Ringkasan satu istilah di `istilah.json`.
class Istilah {
  const Istilah({
    required this.nama,
    required this.arti,
    required this.contoh,
    required this.tahap,
    required this.waktu,
  });

  factory Istilah.baca(Json json, Materi materi, {required String pelajaran}) {
    final (tahap, nomor) = _urutan(json['pelajaran']);
    final (tahapIni, nomorIni) = _urutan(pelajaran);
    final selisih = tahap == tahapIni ? nomor - nomorIni : tahap - tahapIni;
    return Istilah(
      nama: json['nama'],
      arti: json['arti'],
      contoh: _bacaBaris(json['contoh'], materi),
      tahap: tahap,
      waktu: switch (selisih) {
        > 0 => WaktuIstilah.nanti,
        0 => WaktuIstilah.sekarang,
        _ when json['dikenalkan'] == true => WaktuIstilah.dikenalkan,
        _ => WaktuIstilah.sudah,
      },
    );
  }

  final String nama;
  final String arti;
  final List<BarisKata> contoh;

  /// Tahap yang mengajarkannya.
  final int tahap;
  final WaktuIstilah waktu;
}

/// "5.10" menjadi 5 dan 10, supaya 5.10 terhitung setelah 5.9.
(int, int) _urutan(String pelajaran) {
  final [tahap, nomor] = pelajaran.split('.');
  return (int.parse(tahap), int.parse(nomor));
}

/// Sepotong kalimat. [istilah] terisi kalau potongan ini bisa diketuk.
typedef PotonganKalimat = ({String teks, Istilah? istilah});

final _tautan = RegExp(r'\{(\w+)\|([^{}]+)\}');

/// Memecah "Kata ini {isim|isim}." menjadi teks biasa dan istilah.
List<PotonganKalimat> bacaKalimat(
  String kalimat,
  Materi materi, {
  required String pelajaran,
}) {
  final hasil = <PotonganKalimat>[];
  var awal = 0;
  void teksSampai(int akhir) {
    if (akhir > awal) {
      hasil.add((teks: kalimat.substring(awal, akhir), istilah: null));
    }
  }

  for (final m in _tautan.allMatches(kalimat)) {
    teksSampai(m.start);
    hasil.add((
      teks: m[2]!,
      istilah: materi.istilah(m[1]!, pelajaran: pelajaran),
    ));
    awal = m.end;
  }
  teksSampai(kalimat.length);
  return hasil;
}

class Langkah {
  const Langkah({required this.judul, required this.isi, required this.visual});

  final String judul;
  final List<PotonganKalimat> isi;
  final Visual visual;
}

/// Satu berkas di `data/pelajaran/`. Bentuknya dijelaskan di README folder itu.
class Pelajaran {
  const Pelajaran({
    required this.id,
    required this.judul,
    required this.warna,
    required this.langkah,
    required this.cek,
  });

  factory Pelajaran.baca(Json json, Materi materi) {
    periksaFormat(json, 'Pelajaran ${json['id']}');
    return Pelajaran(
      id: json['id'],
      judul: json['judul'],
      warna: JenisKartu.values.byName(json['warna']),
      langkah: [
        for (final l in json['langkah'])
          Langkah(
            judul: l['judul'],
            isi: bacaKalimat(l['isi'], materi, pelajaran: json['id']),
            visual: Visual.baca(l['visual'], materi),
          ),
      ],
      cek: CekPaham.baca(json['cek'], materi),
    );
  }

  final String id;
  final String judul;
  final JenisKartu warna;
  final List<Langkah> langkah;
  final CekPaham cek;
}

import '../gaya/warna.dart';

/// Versi format berkas di `data/`. Sama dengan `FORMAT` di `alat/pelajaran/konteks.mjs`.
const formatData = 1;

typedef Json = Map<String, dynamic>;

/// Menolak berkas yang formatnya belum dikenal aplikasi ini.
Json periksaFormat(Json json, String nama) => json['format'] == formatData
    ? json
    : throw FormatException('$nama: format ${json['format']} tidak dikenal');

/// Data bersama yang dirujuk berkas pelajaran: nama surah, kosakata, dan syarat.
class Materi {
  Materi({
    required Json surah,
    required Iterable<Json> kosakata,
    required Json syarat,
  }) : _surah = periksaFormat(surah, 'surah')['nama'],
       _syarat = periksaFormat(syarat, 'syarat')['syarat'],
       _kosakata = {
         for (final berkas in kosakata)
           for (final Json k in periksaFormat(berkas, 'kosakata')['kata'])
             k['id']: k,
       };

  final Json _surah;
  final Json _syarat;
  final Map<String, Json> _kosakata;

  String surah(String nomor) =>
      _surah[nomor] ?? (throw FormatException('Surah $nomor tidak ada'));

  Json kosakata(String id) =>
      _kosakata[id] ?? (throw FormatException('Kosakata $id tidak ada'));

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
  'daftar': (json, materi) => VisualDaftar(_bacaBaris(json, materi)),
  'banding': (json, materi) => VisualBanding(_bacaBaris(json, materi)),
  'geser': (json, materi) => VisualGeser(KataArab.baca(json['kata'], materi), [
    for (final b in json['baris']) (label: b['label'], teks: b['teks']),
  ]),
};

typedef BarisKata = ({String? label, KataArab kata});

List<BarisKata> _bacaBaris(Json json, Materi materi) => [
  for (final b in json['baris'])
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

/// Sepotong kalimat. [istilah] adalah id di `istilah.json` kalau potongan ini
/// istilah yang punya ringkasan.
typedef PotonganKalimat = ({String teks, String? istilah});

final _tautan = RegExp(r'\{(\w+)\|([^{}]+)\}');

/// Memecah "Kata ini {isim|isim}." menjadi teks biasa dan istilah.
List<PotonganKalimat> bacaKalimat(String kalimat) {
  final hasil = <PotonganKalimat>[];
  var awal = 0;
  void teksSampai(int akhir) {
    if (akhir > awal) {
      hasil.add((teks: kalimat.substring(awal, akhir), istilah: null));
    }
  }

  for (final m in _tautan.allMatches(kalimat)) {
    teksSampai(m.start);
    hasil.add((teks: m[2]!, istilah: m[1]));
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
            isi: bacaKalimat(l['isi']),
            visual: Visual.baca(l['visual'], materi),
          ),
      ],
    );
  }

  final String id;
  final String judul;
  final JenisKartu warna;
  final List<Langkah> langkah;
}

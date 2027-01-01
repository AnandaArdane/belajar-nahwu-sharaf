import '../gaya/warna.dart';
import 'cek_paham.dart';
import 'teori.dart';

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

  /// Nama syarat di tengah kalimat, misalnya "tanwin".
  String sebutanSyarat(String id) => _syarat[id]?['sebutan'] ?? syarat(id);

  /// Kutipan kitab untuk syarat kedudukan, kalau ada.
  String? kaidah(String id) => _syarat[id]?['kaidah']?['teks'];

  /// Sebutan yang lebih umum untuk jenis kata, misalnya "kata benda".
  String padanan(String id) =>
      _syarat[id]?['padanan'] ??
      (throw FormatException('Padanan $id tidak ada'));

  Json kosakata(String id) =>
      _kosakata[id] ?? (throw FormatException('Kosakata $id tidak ada'));

  /// Id semua kosakata, dan pelajaran yang mengajarkannya.
  Map<String, String> get pelajaranKosakata =>
      _kosakata.map((id, k) => MapEntry(id, k['pelajaran']));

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

  /// Istilah yang bisa ditautkan sendiri. Yang `umum` tidak, karena katanya
  /// juga dipakai sehari-hari.
  late final Map<String, String> _bisaDitautkan = {
    for (final MapEntry(:key, :value) in _istilah.entries)
      if (value case {'nama': final String nama, 'arti': String _}
          when value['umum'] != true)
        key: nama,
  };

  /// Nama yang lebih panjang lebih dulu, supaya "huruf jar" tidak terbaca
  /// sebagai "jar". Apostrofnya boleh berbeda atau tidak ditulis.
  late final RegExp? _polaIstilah = _bisaDitautkan.isEmpty
      ? null
      : RegExp(
          r'(?<!\p{L})(?:' +
              [
                for (final MapEntry(:key, :value)
                    in _bisaDitautkan.entries.toList()
                      ..sort((a, b) => b.value.length - a.value.length))
                  '(?<$key>${value.split(_apostrof).map(RegExp.escape).join("['’‘ʻ]?")})',
              ].join('|') +
              r')(?!\p{L})',
          caseSensitive: false,
          unicode: true,
        );

  static final _apostrof = RegExp("['’‘ʻ]");

  /// Membuat sebutan pertama setiap istilah di [kalimat] bisa diketuk.
  List<PotonganKalimat> tautkan(
    List<PotonganKalimat> kalimat, {
    required String pelajaran,
  }) {
    final pola = _polaIstilah;
    if (pola == null) return kalimat;
    final sudah = {
      for (final p in kalimat)
        if (p.istilah case final istilah?) istilah.nama,
    };
    final hasil = <PotonganKalimat>[];
    for (final p in kalimat) {
      if (p.istilah != null) {
        hasil.add(p);
        continue;
      }
      var awal = 0;
      for (final m in pola.allMatches(p.teks).cast<RegExpMatch>()) {
        final id = m.groupNames.firstWhere((n) => m.namedGroup(n) != null);
        if (!sudah.add(_bisaDitautkan[id]!)) continue;
        if (m.start > awal) {
          hasil.add((teks: p.teks.substring(awal, m.start), istilah: null));
        }
        hasil.add((teks: m[0]!, istilah: istilah(id, pelajaran: pelajaran)));
        awal = m.end;
      }
      if (awal < p.teks.length) {
        hasil.add((teks: p.teks.substring(awal), istilah: null));
      }
    }
    return hasil;
  }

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
    this.baru = false,
  });

  /// [pelajaran] diisi kalau kata barunya perlu ditandai, lihat [baru].
  factory KataArab.baca(Json json, Materi materi, {String? pelajaran}) {
    final kosakata = switch (json['kosakata']) {
      final String id => materi.kosakata(id),
      _ => null,
    };
    final List? arti = kosakata?['arti'];
    final String teks = kosakata?['ar'] ?? json['bentuk'] ?? json['teks'];
    // Bentuk contoh, misalnya kitaabii, tidak berasal dari satu ayat.
    final String? lokasi = arti?.first['lokasi'] ?? json['lokasi'];
    final [surah, ayat, ...] = lokasi?.split(':') ?? const ['', ''];
    return KataArab(
      bagian: [
        ...json['bagian'] ?? [teks],
      ],
      tandai: {...json['tandai'] ?? const []},
      surah: lokasi == null ? '' : materi.surah(surah),
      ayat: ayat,
      arti: arti?.map((a) => a['arti']).join(', '),
      baru:
          pelajaran != null &&
          [
            ?json['kosakata'],
            ...?json['dari'],
          ].any((id) => materi.kosakata(id)['pelajaran'] == pelajaran),
    );
  }

  final List<String> bagian;

  /// Nomor [bagian] yang diwarnai, mulai dari 0.
  final Set<int> tandai;
  final String surah;
  final String ayat;

  /// Hanya ada kalau katanya dari kosakata.
  final String? arti;

  /// Kosakatanya baru diajarkan di pelajaran yang sedang dibuka.
  final bool baru;

  String get teks => bagian.join();
}

/// Isi kartu di layar penjelasan. Jenis baru didaftarkan di [_visual], dan
/// tampilannya di `KartuVisual`.
sealed class Visual {
  const Visual();

  KataArab get kataPertama;

  factory Visual.baca(Json json, Materi materi, {String? pelajaran}) {
    final baca =
        _visual[json['jenis']] ??
        (throw FormatException('Visual ${json['jenis']} belum terdaftar'));
    return baca(json, materi, pelajaran);
  }
}

final _visual = <String, Visual Function(Json, Materi, String?)>{
  'kata': (json, materi, pelajaran) =>
      VisualKata(KataArab.baca(json['kata'], materi, pelajaran: pelajaran)),
  'daftar': (json, materi, pelajaran) =>
      VisualDaftar(_bacaBaris(json['baris'], materi, pelajaran: pelajaran)),
  'banding': (json, materi, pelajaran) =>
      VisualBanding(_bacaBaris(json['baris'], materi, pelajaran: pelajaran)),
  'geser': (json, materi, pelajaran) => VisualGeser(
    KataArab.baca(json['kata'], materi, pelajaran: pelajaran),
    [for (final b in json['baris']) (label: b['label'], teks: b['teks'])],
  ),
};

typedef BarisKata = ({String? label, KataArab kata});

List<BarisKata> _bacaBaris(List baris, Materi materi, {String? pelajaran}) => [
  for (final b in baris)
    (
      label: b['label'],
      kata: KataArab.baca(b['kata'], materi, pelajaran: pelajaran),
    ),
];

/// Satu kata besar.
class VisualKata extends Visual {
  const VisualKata(this.kata);

  final KataArab kata;

  @override
  KataArab get kataPertama => kata;
}

/// Beberapa contoh dengan tanda yang sama.
class VisualDaftar extends Visual {
  const VisualDaftar(this.baris);

  final List<BarisKata> baris;

  @override
  KataArab get kataPertama => baris.first.kata;
}

/// Contoh, lalu yang mirip tetapi bukan contoh.
class VisualBanding extends Visual {
  const VisualBanding(this.baris);

  final List<BarisKata> baris;

  @override
  KataArab get kataPertama => baris.first.kata;
}

/// Kata yang artinya bergeser. Baris terakhir adalah arti yang benar.
class VisualGeser extends Visual {
  const VisualGeser(this.kata, this.baris);

  final KataArab kata;
  final List<({String label, String teks})> baris;

  @override
  KataArab get kataPertama => kata;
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
    final String diajarkan = json['pelajaran'];
    return Istilah(
      nama: json['nama'],
      arti: json['arti'],
      contoh: _bacaBaris(json['contoh'], materi),
      tahap: _urutan(diajarkan).$1,
      waktu: switch (bandingkanPelajaran(diajarkan, pelajaran)) {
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

/// Urutan dua id pelajaran di kurikulum, untuk `sort`.
int bandingkanPelajaran(String a, String b) {
  final (tahapA, nomorA) = _urutan(a);
  final (tahapB, nomorB) = _urutan(b);
  return tahapA == tahapB ? nomorA - nomorB : tahapA - tahapB;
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

/// Kata dan keterangannya di layar ringkasan.
typedef BarisRingkasan = ({KataArab kata, String teks});

/// Bidang `ringkasan` di berkas pelajaran, untuk layar sebelum latihan.
class Ringkasan {
  const Ringkasan({
    required this.judul,
    required this.baris,
    required this.isi,
    this.selain,
    this.nanti = const [],
  });

  factory Ringkasan.baca(
    Json json,
    Materi materi, {
    required String pelajaran,
  }) {
    BarisRingkasan baris(Json b, {String? pelajaran}) => (
      kata: KataArab.baca(b['kata'], materi, pelajaran: pelajaran),
      teks: b['teks'],
    );
    List<PotonganKalimat> kalimat(String teks) =>
        bacaKalimat(teks, materi, pelajaran: pelajaran);
    return Ringkasan(
      judul: json['judul'],
      baris: [for (final b in json['baris']) baris(b, pelajaran: pelajaran)],
      isi: kalimat(json['isi']),
      selain: switch (json['selain']) {
        final Json b => baris(b),
        _ => null,
      },
      nanti: switch (json['nanti']) {
        final String teks => kalimat(teks),
        _ => const [],
      },
    );
  }

  final String judul;
  final List<BarisRingkasan> baris;
  final List<PotonganKalimat> isi;

  /// Contoh yang tidak mengikuti [baris]. Kata barunya tidak ditandai, karena
  /// sudah ditandai di penjelasan.
  final BarisRingkasan? selain;

  /// Yang baru diajarkan nanti. Kosong kalau tidak ada.
  final List<PotonganKalimat> nanti;
}

/// Satu berkas di `data/pelajaran/`. Bentuknya dijelaskan di README folder itu.
class Pelajaran {
  const Pelajaran({
    required this.id,
    required this.judul,
    String? pendek,
    this.sebutan,
    required this.gambaran,
    required this.poin,
    required this.warna,
    this.teori,
    required this.langkah,
    required this.cek,
    this.kataPilihan,
    this.ringkasan,
  }) : pendek = pendek ?? judul;

  factory Pelajaran.baca(Json json, Materi materi) {
    periksaFormat(json, 'Pelajaran ${json['id']}');
    return Pelajaran(
      id: json['id'],
      judul: json['judul'],
      pendek: json['pendek'],
      sebutan: json['sebutan'],
      gambaran: json['gambaran'],
      poin: [...json['poin']],
      kataPilihan: switch (json['kata']) {
        final Json k => KataArab.baca(k, materi),
        _ => null,
      },
      warna: JenisKartu.values.byName(json['warna']),
      teori: switch (json['teori']) {
        final Json t => Teori.baca(t, materi, pelajaran: json['id']),
        _ => null,
      },
      langkah: [
        for (final l in json['langkah'])
          Langkah(
            judul: l['judul'],
            isi: bacaKalimat(l['isi'], materi, pelajaran: json['id']),
            visual: Visual.baca(l['visual'], materi, pelajaran: json['id']),
          ),
      ],
      cek: CekPaham.baca(json['cek'], materi),
      ringkasan: switch (json['ringkasan']) {
        final Json r => Ringkasan.baca(r, materi, pelajaran: json['id']),
        _ => null,
      },
    );
  }

  final String id;
  final String judul;

  /// Judul yang tetap terlihat selama belajar. Sama dengan [judul] kalau
  /// judulnya sudah pendek.
  final String pendek;

  /// Nama pendek di tombol yang membuka pelajaran ini, misalnya "tanwin".
  final String? sebutan;

  /// Penjelasan singkat sebelum pelajarannya dimulai.
  final String gambaran;

  /// Yang akan dipelajari, satu untuk setiap [langkah].
  final List<String> poin;
  final JenisKartu warna;

  /// Dibaca sebelum [langkah]. Wajib di `data/`, kosong hanya di berkas uji.
  final Teori? teori;
  final List<Langkah> langkah;
  final CekPaham cek;
  final Ringkasan? ringkasan;

  /// Bidang `kata` di berkasnya, kalau ada.
  final KataArab? kataPilihan;

  /// Contoh di penjelasan singkatnya: [kataPilihan], atau kata pertama di
  /// [langkah].
  KataArab get kata => kataPilihan ?? langkah.first.visual.kataPertama;
}

import 'pelajaran.dart';

/// Satu istilah di halaman arti.
typedef KartuArti = ({
  String nama,
  KataArab kata,
  String arti,
  List<PotonganKalimat> isi,
});

/// Satu ciri atau satu macam. Tanpa [kata], baru dipelajari nanti.
typedef BarisTeori = ({
  List<PotonganKalimat> teks,
  List<PotonganKalimat> ket,
  KataArab? kata,
});

typedef GrupCiri = ({String judul, List<BarisTeori> baris});

/// Bidang `teori` di berkas pelajaran: arti, ciri-ciri, penjelasan lebih dalam,
/// dan coba sendiri. Tampil sebelum penjelasan pertama.
class Teori {
  const Teori({
    required this.arti,
    required this.catatan,
    required this.ciri,
    required this.awas,
    required this.dalam,
    required this.uraian,
    required this.coba,
  });

  factory Teori.baca(Json json, Materi materi, {required String pelajaran}) {
    List<PotonganKalimat> kalimat(String teks) =>
        bacaKalimat(teks, materi, pelajaran: pelajaran);
    List<BarisTeori> baris(List daftar) => [
      for (final b in daftar)
        (
          teks: kalimat(b['teks']),
          ket: kalimat(b['ket']),
          kata: _kata(b['kata'], materi),
        ),
    ];
    final {
      'arti': Json arti,
      'ciri': Json ciri,
      'dalam': Json dalam,
      'coba': Json coba,
    } = json;
    return Teori(
      arti: [
        for (final k in arti['kartu'])
          (
            nama: k['nama'],
            kata: KataArab.baca(k['kata'], materi),
            arti: k['arti'],
            isi: kalimat(k['isi']),
          ),
      ],
      catatan: kalimat(arti['catatan']),
      ciri: [
        for (final g in ciri['grup'])
          (judul: g['judul'], baris: baris(g['baris'])),
      ],
      awas: kalimat(ciri['awas']),
      dalam: (
        judul: dalam['judul'],
        isi: kalimat(dalam['isi']),
        baris: baris(dalam['baris']),
        rujukan: dalam['rujukan'],
      ),
      uraian: [
        for (final Json u in json['uraian'])
          (_uraian[u['jenis']] ??
              (throw FormatException('Uraian ${u['jenis']} belum terdaftar')))(
            u,
            kalimat,
            materi,
          ),
      ],
      coba: CobaSendiri.baca(coba, materi),
    );
  }

  final List<KartuArti> arti;

  /// Alasan materinya perlu diketahui.
  final List<PotonganKalimat> catatan;
  final List<GrupCiri> ciri;

  /// Yang sering keliru dipahami.
  final List<PotonganKalimat> awas;
  final ({
    String judul,
    List<PotonganKalimat> isi,
    List<BarisTeori> baris,
    String rujukan,
  })
  dalam;

  /// Penjelasan dari dasar sampai contoh, satu halaman masing-masing.
  final List<Uraian> uraian;
  final CobaSendiri coba;
}

/// Satu halaman penjelasan yang panjang. Jenis baru didaftarkan di [_uraian],
/// dan tampilannya di `IsiUraian`.
sealed class Uraian {
  const Uraian(this.judul);

  final String judul;
}

typedef Paragraf = List<PotonganKalimat>;

/// Perbandingan dengan kebiasaan sehari-hari. Tampil sesudah arti.
class UraianBayangan extends Uraian {
  const UraianBayangan(super.judul, this.isi);

  final List<Paragraf> isi;
}

/// Satu baris dengan keterangannya. Katanya boleh lebih dari satu.
typedef BarisUraian = ({Paragraf teks, Paragraf? ket, List<KataArab> kata});

/// Penjelasan dasar sebelum contoh.
class UraianDasar extends Uraian {
  const UraianDasar(super.judul, this.isi, this.baris);

  final List<Paragraf> isi;
  final List<BarisUraian> baris;
}

/// Cara mengerjakannya, satu per satu.
class UraianLangkah extends Uraian {
  const UraianLangkah(super.judul, this.isi, this.baris);

  final Paragraf isi;
  final List<BarisUraian> baris;
}

typedef BarisTabel = ({String nama, String arti, KataArab kata, String baca});

class UraianTabel extends Uraian {
  const UraianTabel(super.judul, this.isi, this.grup);

  final Paragraf isi;
  final List<({String? nama, List<BarisTabel> baris})> grup;
}

/// Satu potongan ayat yang diartikan kata per kata.
class UraianBedah extends Uraian {
  const UraianBedah(
    super.judul,
    this.isi, {
    required this.ayat,
    required this.baris,
    required this.penutup,
  });

  final Paragraf isi;
  final KataArab? ayat;
  final List<({String arti, String baca, KataArab kata})> baris;
  final Paragraf penutup;
}

/// Salah paham yang sering terjadi, dan yang benar.
class UraianKeliru extends Uraian {
  const UraianKeliru(super.judul, this.baris);

  final List<({Paragraf salah, Paragraf benar})> baris;
}

typedef _BacaKalimat = Paragraf Function(String teks);

List<BarisUraian> _barisUraian(
  List daftar,
  _BacaKalimat kalimat,
  Materi materi,
) => [
  for (final b in daftar)
    (
      teks: kalimat(b['teks']),
      ket: switch (b['ket']) {
        final String ket => kalimat(ket),
        _ => null,
      },
      kata: [for (final k in b['kata'] ?? const []) KataArab.baca(k, materi)],
    ),
];

final _uraian = <String, Uraian Function(Json, _BacaKalimat, Materi)>{
  'bayangan': (u, kalimat, _) =>
      UraianBayangan(u['judul'], [for (final p in u['isi']) kalimat(p)]),
  'dasar': (u, kalimat, materi) => UraianDasar(u['judul'], [
    for (final p in u['isi']) kalimat(p),
  ], _barisUraian(u['baris'] ?? const [], kalimat, materi)),
  'langkah': (u, kalimat, materi) => UraianLangkah(
    u['judul'],
    kalimat(u['isi']),
    _barisUraian(u['baris'], kalimat, materi),
  ),
  'tabel': (u, kalimat, materi) => UraianTabel(u['judul'], kalimat(u['isi']), [
    for (final g in u['grup'])
      (
        nama: g['nama'],
        baris: [
          for (final b in g['baris'])
            (
              nama: b['nama'],
              arti: b['arti'],
              kata: KataArab.baca(b['kata'], materi),
              baca: b['baca'],
            ),
        ],
      ),
  ]),
  'bedah': (u, kalimat, materi) => UraianBedah(
    u['judul'],
    kalimat(u['isi']),
    ayat: _kata(u['ayat'], materi),
    baris: [
      for (final b in u['baris'])
        (
          arti: b['arti'],
          baca: b['baca'],
          kata: KataArab.baca(b['kata'], materi),
        ),
    ],
    penutup: kalimat(u['penutup']),
  ),
  'keliru': (u, kalimat, _) => UraianKeliru(u['judul'], [
    for (final b in u['baris'])
      (salah: kalimat(b['salah']), benar: kalimat(b['benar'])),
  ]),
};

KataArab? _kata(Object? json, Materi materi) => switch (json) {
  final Json k => KataArab.baca(k, materi),
  _ => null,
};

/// Yang bisa diketuk di halaman coba.
sealed class PilihanCoba {
  const PilihanCoba();
}

/// Tulisan Indonesia, kata Arab, atau keduanya.
class Ubin extends PilihanCoba {
  const Ubin({this.teks, this.kata});

  final String? teks;
  final KataArab? kata;
}

/// Gambar kitab. Bentuknya mengikuti [nomor].
class Kitab extends PilihanCoba {
  const Kitab(this.nomor);

  final int nomor;
}

/// Satu permintaan di halaman coba.
class RondeCoba {
  const RondeCoba({
    required this.minta,
    required this.ajak,
    required this.pilihan,
    required this.benar,
    required this.salah,
    required this.nama,
    required this.kata,
    required this.isi,
  });

  final String minta;

  /// Petunjuk sebelum ada yang diketuk.
  final String ajak;
  final List<PilihanCoba> pilihan;

  /// Nomor [pilihan] yang benar. Kosong berarti hanya yang dipilih di ronde
  /// sebelumnya.
  final Set<int>? benar;

  /// Petunjuk kalau keliru. Kosong kalau semua pilihannya benar.
  final String? salah;

  /// Judul, contoh, dan penjelasan setelah benar.
  final String nama;
  final KataArab? kata;
  final String isi;
}

/// Bidang `coba`. Jenis baru didaftarkan di [_jenis].
class CobaSendiri {
  const CobaSendiri({required this.judul, required this.ronde});

  factory CobaSendiri.baca(Json json, Materi materi) {
    final baca =
        _jenis[json['jenis']] ??
        (throw FormatException('Coba ${json['jenis']} belum terdaftar'));
    final List ronde = json['ronde'];
    return CobaSendiri(
      judul: json['judul'],
      ronde: [
        for (final (i, Json r) in ronde.cast<Json>().indexed)
          _ronde(r, materi, baca(ronde, i, materi)),
      ],
    );
  }

  final String judul;
  final List<RondeCoba> ronde;
}

typedef _IsiRonde = ({List<PilihanCoba> pilihan, Set<int>? benar});

RondeCoba _ronde(Json json, Materi materi, _IsiRonde isi) => RondeCoba(
  minta: json['minta'],
  ajak: json['ajak'],
  pilihan: isi.pilihan,
  benar: isi.benar,
  salah: json['salah'],
  nama: json['nama'],
  kata: _kata(json['kata'], materi),
  isi: json['isi'],
);

const _jumlahKitab = 6;

final _jenis = <String, _IsiRonde Function(List ronde, int ke, Materi)>{
  'ubin': (ronde, ke, materi) => (
    pilihan: [
      // Ronde kedua boleh memakai ubin ronde pertama.
      for (final u in ronde[ke]['ubin'] ?? ronde.first['ubin'])
        Ubin(teks: u['teks'], kata: _kata(u['kata'], materi)),
    ],
    benar: {...ronde[ke]['benar']},
  ),
  'kitab': (ronde, ke, _) => (
    pilihan: [for (var i = 0; i < _jumlahKitab; i++) Kitab(i)],
    benar: ke == 0 ? {for (var i = 0; i < _jumlahKitab; i++) i} : null,
  ),
};

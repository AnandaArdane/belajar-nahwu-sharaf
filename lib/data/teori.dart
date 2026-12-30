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
  final CobaSendiri coba;
}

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

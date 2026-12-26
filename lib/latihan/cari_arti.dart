import 'package:material_ui/material_ui.dart';

import '../data/ayat.dart';
import '../data/isian.dart';
import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/garis_putus.dart';
import '../komponen/kartu.dart';
import '../komponen/kerangka_soal.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';
import '../komponen/umpan_balik.dart';
import 'latihan.dart';

/// Mencari satu kata di ayatnya dari artinya. Dijawab dengan satu ketukan.
class LatihanCariArti extends Latihan {
  const LatihanCariArti._(this._soal);

  factory LatihanCariArti.baca(Json json, Materi materi, String pelajaran) =>
      LatihanCariArti._([
        for (final Json s in json['soal'])
          _Soal.baca(s, latihan: json, materi: materi, pelajaran: pelajaran),
      ]);

  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  @override
  String kataSoal(int soal) => _soal[soal].kata[_soal[soal].kunci].teks;

  @override
  String namaSoal(int soal) => _soal[soal].arti;

  @override
  Widget tampilkan(int soal, Giliran giliran) =>
      SoalCari._(_soal[soal], giliran: giliran);
}

class _Soal {
  const _Soal({
    required this.id,
    required this.judul,
    required this.arti,
    required this.letak,
    required this.kata,
    required this.kunci,
    required this.benar,
    required this.terjemahan,
    required this.pelajaran,
  });

  factory _Soal.baca(
    Json json, {
    required Json latihan,
    required Materi materi,
    required String pelajaran,
  }) {
    final ayat = Ayat.baca(json['ayat'], materi);
    final String arti = json['arti'];
    final Json kenal = json['kenal'];
    final kunci = [for (final i in ayat.kata.indexed) ayat.lokasi(i.$1)]
        .indexOf(json['cari']);
    if (kunci < 0) {
      throw FormatException('Kata ${json['cari']} tidak ada di ayatnya');
    }
    return _Soal(
      id: json['id'],
      judul: isiKalimat(latihan['judul'], {'arti': arti}),
      arti: arti,
      letak: letakAyat([ayat]),
      kata: [
        for (final (i, kata) in ayat.kata.indexed)
          _Kata.baca(
            kata,
            kenal[ayat.lokasi(i)],
            latihan: latihan,
            materi: materi,
          ),
      ],
      kunci: kunci,
      benar: isiKalimat(latihan['benar'], {
        'kata': _tanpaWaqaf(ayat.kata[kunci]),
        'arti': arti,
      }),
      terjemahan: _pecah(json['terjemahan'], arti),
      pelajaran: pelajaran,
    );
  }

  final String id;
  final String judul;
  final String arti;
  final String letak;
  final List<_Kata> kata;

  /// Nomor kata yang dicari di [kata], mulai dari 0.
  final int kunci;
  final String benar;

  /// Terjemahan ayatnya. Bagian tengahnya [arti], yang ditebalkan.
  final (String, String, String) terjemahan;

  /// Pelajaran yang memuat soal ini.
  final String pelajaran;
}

/// [arti] sebagai kata utuh di [teks]. Pemeriksa data menjamin hanya ada satu.
(String, String, String) _pecah(String teks, String arti) {
  final letak = RegExp(
    '(?<![\\p{L}\\p{M}-])${RegExp.escape(arti)}(?![\\p{L}\\p{M}-])',
    caseSensitive: false,
    unicode: true,
  ).firstMatch(teks);
  if (letak == null) throw FormatException('Arti $arti tidak ada di: $teks');
  return (teks.substring(0, letak.start), letak[0]!, teks.substring(letak.end));
}

/// Tanda waqaf ikut di kata sebelumnya, dipisah spasi.
String _tanpaWaqaf(String kata) => kata.split(' ').first;

/// Satu kata di ayat, dan penjelasannya kalau kata itu keliru diketuk.
class _Kata {
  const _Kata(
    this.teks, {
    required this.belum,
    this.artinya,
    this.diajarkan = const {},
  });

  factory _Kata.baca(
    String teks,
    Json? kenal, {
    required Json latihan,
    required Materi materi,
  }) => _Kata(
    teks,
    belum: isiKalimat(latihan['belum'], {'pilihan': _tanpaWaqaf(teks)}),
    artinya: kenal == null
        ? null
        : isiKalimat(latihan['salah'], {
            'pilihan': _tanpaWaqaf(teks),
            'artinya': kenal['teks'],
          }),
    diajarkan: {
      for (final id in kenal?['dari'] ?? const [])
        materi.kosakata(id)['pelajaran'],
    },
  );

  final String teks;
  final String belum;

  /// Kosong kalau katanya tidak ada di kosakata.
  final String? artinya;

  /// Pelajaran yang harus lulus dulu supaya [artinya] boleh disebut.
  final Set<String> diajarkan;

  String penjelasan(bool Function(String pelajaran) sudah) =>
      diajarkan.every(sudah) ? artinya ?? belum : belum;
}

/// Satu soal yang sedang tampil.
class SoalCari extends StatefulWidget {
  const SoalCari._(this._soal, {required this.giliran});

  final _Soal _soal;
  final Giliran giliran;

  /// Nomor [UbinKata] yang dicari, mulai dari 0.
  int get kunci => _soal.kunci;

  @override
  State<SoalCari> createState() => _KeadaanCari();
}

class _KeadaanCari extends State<SoalCari> {
  bool _dijawab = false;

  /// Tetap kosong kalau pengguna belum yakin.
  int? _pilih;

  bool get _benar => _pilih == widget._soal.kunci;

  void _jawab(int? pilih) {
    setState(() {
      _dijawab = true;
      _pilih = pilih;
    });
    widget.giliran.jawab(benar: _benar);
  }

  bool _sudah(String pelajaran) =>
      widget.giliran.diajarkan?.call(pelajaran) ??
      bandingkanPelajaran(pelajaran, widget._soal.pelajaran) <= 0;

  UmpanBalik _umpan() {
    final SoalCari(_soal: soal, :giliran) = widget;
    if (!_dijawab) {
      return UmpanBalik(
        judul: giliran.putaran && giliran.diulang
            ? 'Coba sekali lagi'
            : 'Cari di ayat ini',
        isi: giliran.petunjuk(
          'Kalau ragu, jangan menebak. Ketuk tombol di bawah.',
        ),
      );
    }
    return UmpanBalik(
      judul: _benar
          ? 'Benar'
          : _pilih == null
          ? 'Tidak apa-apa'
          : 'Belum tepat',
      isi: [
        if (_pilih case final pilih? when !_benar)
          soal.kata[pilih].penjelasan(_sudah),
        soal.benar,
        if (!_benar) 'Soal ini muncul lagi di akhir.',
      ].join(' '),
      tambahan: _ArtiAyat(soal.terjemahan),
      tandai: giliran.tandai,
    );
  }

  @override
  Widget build(BuildContext context) {
    final soal = widget._soal;
    final Giliran(:terakhir, :teksAkhir, :lanjut) = widget.giliran;
    return KerangkaSoal(
      judul: soal.judul,
      isi: _kartu(),
      umpan: _umpan(),
      tombol: !_dijawab
          ? Tombol(
              'Saya belum yakin',
              gaya: GayaTombol.garis,
              ketuk: () => _jawab(null),
            )
          : _benar && terakhir && teksAkhir != null
          ? Tombol(teksAkhir, gaya: GayaTombol.maju, ketuk: lanjut)
          : Tombol('Lanjut', ketuk: lanjut),
    );
  }

  Widget _kartu() {
    const jenis = JenisKartu.netral;
    final soal = widget._soal;
    final huruf = HurufArab.untukFrasa([for (final k in soal.kata) k.teks]);
    return KartuKata(
      jenis: jenis,
      tinggi: 206,
      jarak: const EdgeInsets.fromLTRB(10, 18, 10, 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          Semantics(
            container: true,
            label: 'Kata di ayat',
            explicitChildNodes: true,
            child: Wrap(
              textDirection: TextDirection.rtl,
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, kata) in soal.kata.indexed)
                  UbinKata(
                    kata.teks,
                    huruf: huruf,
                    keadaan: !_dijawab
                        ? null
                        : i == soal.kunci
                        ? true
                        : i == _pilih
                        ? false
                        : null,
                    ketuk: _dijawab ? null : () => _jawab(i),
                  ),
              ],
            ),
          ),
          Text(soal.letak, style: Huruf.kecil.copyWith(color: jenis.redup)),
        ],
      ),
    );
  }
}

/// Satu kata di ayat yang bisa diketuk.
class UbinKata extends StatelessWidget {
  const UbinKata(
    this.teks, {
    super.key,
    this.huruf,
    required this.keadaan,
    required this.ketuk,
  });

  final String teks;

  /// Huruf untuk seluruh ayatnya. Kosong kalau dipilih per kata.
  final HurufArab? huruf;

  /// Benar atau keliru. Kosong kalau tidak ditandai.
  final bool? keadaan;
  final VoidCallback? ketuk;

  static const _lengkung = 16.0;
  static const _tepi = 3.0;

  @override
  Widget build(BuildContext context) {
    final (latar, tulisan) = switch (keadaan) {
      null => (Warna.unguSedang, Warna.latar),
      true => (Warna.kuning, Warna.ungu),
      false => (Warna.pudar, Warna.ungu),
    };
    return Semantics(
      button: true,
      enabled: ketuk != null,
      selected: keadaan != null,
      child: CustomPaint(
        foregroundPainter: keadaan == false
            ? const GarisPutus(
                tebal: _tepi,
                lengkung: _lengkung,
                warna: Warna.garisKeliru,
              )
            : null,
        child: Material(
          color: latar,
          borderRadius: BorderRadius.circular(_lengkung),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: ketuk,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  12 + _tepi,
                  _tepi,
                  12 + _tepi,
                  4 + _tepi,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TeksArab(
                      [PotonganArab(teks)],
                      ukuran: 31,
                      tinggi: 1.6,
                      warna: tulisan,
                      huruf: huruf ?? HurufArab.bertanwin(teks),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtiAyat extends StatelessWidget {
  const _ArtiAyat(this.terjemahan);

  final (String, String, String) terjemahan;

  @override
  Widget build(BuildContext context) {
    final (sebelum, arti, sesudah) = terjemahan;
    return KartuKeterangan(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Arti ayat',
            style: Huruf.label.copyWith(
              fontWeight: FontWeight.w400,
              color: Warna.tintaRedup,
            ),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: sebelum),
                TextSpan(
                  text: arti,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: sesudah),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

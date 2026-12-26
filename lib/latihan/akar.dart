import 'package:material_ui/material_ui.dart';

import '../data/isian.dart';
import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/garis_putus.dart';
import '../komponen/kerangka_panel.dart';
import '../komponen/kerangka_ungu.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';
import 'latihan.dart';

/// Detektif akar: memilih tiga huruf akar dari huruf-huruf satu kata.
class LatihanAkar extends Latihan {
  const LatihanAkar._(this.judul, this.petunjuk, this._soal);

  factory LatihanAkar.baca(Json json, Materi materi) =>
      LatihanAkar._(json['judul'], json['petunjuk'], [
        for (final Json s in json['soal'])
          _Soal.baca(s, materi, penjelasan: json['penjelasan']),
      ]);

  final String judul;

  /// Tampil sampai ketiga hurufnya dipilih.
  final String petunjuk;
  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  @override
  String kataSoal(int soal) => _soal[soal].kata;

  @override
  String namaSoal(int soal) => judul;

  @override
  bool get kepalaUngu => true;

  @override
  Widget tampilkan(int soal, Giliran giliran) => _SoalAkar(
    judul: judul,
    petunjuk: petunjuk,
    soal: _soal[soal],
    giliran: giliran,
  );
}

const _jumlahAkar = 3;

class _Soal {
  const _Soal({
    required this.id,
    required this.kata,
    required this.huruf,
    required this.akar,
    required this.penjelasan,
  });

  factory _Soal.baca(Json json, Materi materi, {required String penjelasan}) {
    final huruf = [...json['huruf'] as List].cast<String>();
    final akar = (json['akar'] as String).split(' ');
    // Tanpa ini, soalnya tidak akan pernah bisa dijawab benar.
    final sisa = [...huruf];
    if (akar.length != _jumlahAkar || !akar.every(sisa.remove)) {
      throw FormatException('Akar ${json['id']} tidak ada di hurufnya');
    }
    return _Soal(
      id: json['id'],
      kata: KataArab.baca(json['kata'], materi).teks,
      huruf: huruf,
      akar: akar,
      penjelasan: isiKalimat(penjelasan, {
        // Spasinya tidak bisa menjadi akhir baris, supaya akarnya tidak terpisah.
        'akar': akar.join('\u00A0'),
        'seakar': '${json['seakar']}',
      }),
    );
  }

  final String id;
  final String kata;

  /// Semua huruf [kata] tanpa harakat, mulai dari kanan.
  final List<String> huruf;
  final List<String> akar;
  final String penjelasan;
}

class _SoalAkar extends StatefulWidget {
  const _SoalAkar({
    required this.judul,
    required this.petunjuk,
    required this.soal,
    required this.giliran,
  });

  final String judul;
  final String petunjuk;
  final _Soal soal;
  final Giliran giliran;

  @override
  State<_SoalAkar> createState() => _SoalAkarState();
}

class _SoalAkarState extends State<_SoalAkar> {
  /// Nomor huruf yang dipilih, menurut urutannya.
  final _pilih = <int>[];

  bool get _dijawab => _pilih.length == _jumlahAkar;

  /// Yang dibandingkan hurufnya, karena satu huruf bisa muncul dua kali.
  bool get _benar {
    final _Soal(:huruf, :akar) = widget.soal;
    return _dijawab && _pilih.indexed.every((p) => huruf[p.$2] == akar[p.$1]);
  }

  void _ketuk(int i) {
    setState(() => _pilih.add(i));
    if (_dijawab) widget.giliran.jawab(benar: _benar);
  }

  @override
  Widget build(BuildContext context) {
    final _SoalAkar(:judul, :petunjuk, :soal, :giliran) = widget;
    final akhir = giliran.teksAkhir;
    return KerangkaUngu(
      judul: TextSpan(text: judul),
      tinggiKepala: 392,
      tinggiPanel: 214,
      soal: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          // Mengecil kalau lebih lebar dari layarnya.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: TeksArab(
              [PotonganArab(soal.kata)],
              ukuran: 54,
              tinggi: 1.7,
              warna: Warna.latar,
            ),
          ),
          Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10,
            children: [
              for (var i = 0; i < _jumlahAkar; i++)
                _Kotak(
                  i + 1,
                  huruf: i < _pilih.length ? soal.huruf[_pilih[i]] : null,
                ),
            ],
          ),
        ],
      ),
      isi: Padding(
        padding: const EdgeInsets.fromLTRB(27, 24, 27, 12),
        child: Wrap(
          textDirection: TextDirection.rtl,
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (i, huruf) in soal.huruf.indexed)
              _Huruf(
                huruf,
                dipilih: _pilih.contains(i),
                ketuk: _dijawab || _pilih.contains(i) ? null : () => _ketuk(i),
              ),
          ],
        ),
      ),
      panel: !_dijawab
          ? PetunjukPolos(
              giliran.petunjuk(petunjuk),
              tombol: TombolTeks(
                'Hapus huruf terakhir',
                gaya: Huruf.isi.copyWith(
                  fontWeight: FontWeight.w600,
                  // Tinggi barisnya 20, supaya garis bawahnya jatuh tepat di
                  // satu piksel seperti di desain.
                  height: 20 / 16,
                ),
                redup: 0.45,
                ketuk: _pilih.isEmpty
                    ? null
                    : () => setState(_pilih.removeLast),
              ),
            )
          : PanelHasil(
              judul: _benar ? 'Benar' : 'Belum tepat',
              benar: _benar,
              isi: _benar
                  ? soal.penjelasan
                  : '${soal.penjelasan} Soal ini muncul lagi di akhir.',
              // Akarnya satu-satunya kata Arab di penjelasannya.
              gayaArab: const TextStyle(fontWeight: FontWeight.w700),
              tandai: giliran.tandai,
              ulang: giliran.ulang,
              teksLanjut: giliran.terakhir && _benar && akhir != null
                  ? akhir
                  : 'Lanjut',
              lanjut: giliran.lanjut,
            ),
    );
  }
}

/// Tempat satu huruf akar. Bergaris putus-putus selama masih kosong.
class _Kotak extends StatelessWidget {
  const _Kotak(this.nomor, {required this.huruf});

  final int nomor;
  final String? huruf;

  static const _lengkung = 16.0;

  @override
  Widget build(BuildContext context) {
    final huruf = this.huruf;
    return Semantics(
      container: true,
      label: 'Huruf akar $nomor${huruf == null ? ', kosong' : ''}',
      child: CustomPaint(
        foregroundPainter: huruf == null
            ? const GarisPutus(
                tebal: 3,
                lengkung: _lengkung,
                warna: Warna.kuning,
              )
            : null,
        child: Container(
          width: 80,
          height: 84,
          padding: const EdgeInsets.fromLTRB(3, 3, 3, 5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: huruf == null ? null : Warna.kuning,
            borderRadius: BorderRadius.circular(_lengkung),
          ),
          child: huruf == null ? null : _tulisan(huruf, 37),
        ),
      ),
    );
  }
}

class _Huruf extends StatelessWidget {
  const _Huruf(this.huruf, {required this.dipilih, required this.ketuk});

  final String huruf;
  final bool dipilih;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      enabled: ketuk != null,
      selected: dipilih,
      child: Opacity(
        opacity: dipilih ? 0.25 : 1,
        child: Material(
          color: Warna.pudar,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: ketuk,
            child: Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.only(bottom: 2),
              alignment: Alignment.center,
              child: _tulisan(huruf, 30),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mengecil kalau huruf di ponselnya terlalu besar untuk kotaknya.
Widget _tulisan(String huruf, double ukuran) => FittedBox(
  fit: BoxFit.scaleDown,
  child: TeksArab(
    [PotonganArab(huruf)],
    ukuran: ukuran,
    tinggi: 1,
    warna: Warna.ungu,
  ),
);

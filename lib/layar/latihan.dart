import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../gaya/warna.dart';
import '../komponen/kepala_latihan.dart';
import '../latihan/antrean.dart';
import '../latihan/latihan.dart';

/// Menjalankan [latihan] satu per satu sampai semua soalnya dijawab benar.
class LayarLatihan extends StatefulWidget {
  const LayarLatihan(
    this.latihan, {
    super.key,
    required this.keluar,
    required this.selesai,
    this.teksAkhir,
    this.tandai,
  }) : assert(latihan.length > 0);

  final List<Latihan> latihan;
  final VoidCallback keluar;

  /// Dipanggil setelah soal terakhir, dengan id soal yang pernah keliru.
  final ValueChanged<Set<String>> selesai;

  /// Lihat [Giliran.teksAkhir].
  final String? teksAkhir;

  /// Menandai soal yang meragukan menurut id-nya.
  final ValueChanged<String>? tandai;

  @override
  State<LayarLatihan> createState() => _LayarLatihanState();
}

class _LayarLatihanState extends State<LayarLatihan> {
  final _keliru = <String>{};
  int _ke = 0;
  late Antrean _antrean = _mulai();

  /// Nomor giliran, supaya soal yang diulang tidak membawa jawaban lamanya.
  int _giliran = 0;

  /// Hasil soal yang sekarang. Kosong selama belum dijawab.
  bool? _benar;

  bool _selesai = false;

  Latihan get _latihan => widget.latihan[_ke];

  Antrean _mulai() => Antrean(_latihan.idSoal.length);

  void _jawab({required bool benar}) {
    if (_benar == null) setState(() => _benar = benar);
  }

  void _catatKeliru() {
    if (_benar == false) _keliru.add(_latihan.idSoal[_antrean.sekarang]);
  }

  void _ulang() {
    if (_selesai) return;
    _catatKeliru();
    setState(() {
      _giliran++;
      _benar = null;
    });
  }

  void _lanjut() {
    final benar = _benar;
    if (benar == null || _selesai) return;
    _catatKeliru();
    if (benar && _antrean.terakhir && _ke == widget.latihan.length - 1) {
      // Soal terakhir tetap tampil sampai layar berikutnya dibuka.
      _selesai = true;
      widget.selesai(_keliru);
      return;
    }
    setState(() {
      _antrean.lanjut(benar: benar);
      if (_antrean.habis) {
        _ke++;
        _antrean = _mulai();
      }
      _giliran++;
      _benar = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final banyak = widget.latihan.length > 1;
    final soal = _antrean.sekarang;
    final tandai = widget.tandai;
    final ungu = _latihan.kepalaUngu;
    return AnnotatedRegion(
      // Ikon jam dan baterai tetap terbaca di atas ungu.
      value: ungu ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: ungu ? Warna.ungu : null,
        // Jarak bawahnya diurus tampilan soal, supaya panelnya sampai ke tepi layar.
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Satu latihan dihitung per soal, beberapa latihan per latihan.
              KepalaLatihan(
                nama: banyak ? 'Latihan' : 'Soal selesai:',
                maju: banyak
                    ? _ke + 1
                    : _antrean.selesai + (_benar == true ? 1 : 0),
                dari: banyak ? widget.latihan.length : _antrean.jumlah,
                keluar: widget.keluar,
                ungu: ungu,
              ),
              Expanded(
                child: KeyedSubtree(
                  key: ValueKey(_giliran),
                  child: _latihan.tampilkan(
                    soal,
                    Giliran(
                      terakhir: _antrean.terakhir,
                      teksAkhir: _ke == widget.latihan.length - 1
                          ? widget.teksAkhir
                          : null,
                      jawab: _jawab,
                      lanjut: _lanjut,
                      ulang: _ulang,
                      tandai: tandai == null
                          ? null
                          : () => tandai(_latihan.idSoal[soal]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

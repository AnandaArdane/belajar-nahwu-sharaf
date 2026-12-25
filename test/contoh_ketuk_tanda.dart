import 'package:belajar_nahwu_sharaf/data/ketuk_tanda.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/warna.dart';
import 'package:belajar_nahwu_sharaf/komponen/ketuk_tanda.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:material_ui/material_ui.dart';

/// Memasang soal `ketuk-tanda` satu per satu, dengan baris atas seperti di
/// desain. Kerangka yang sebenarnya `LayarLatihan`.
class ContohKetukTanda extends StatefulWidget {
  const ContohKetukTanda(
    this.latihan, {
    super.key,
    this.mulai = 0,
    this.kepala,
    this.lapor,
    this.tandai,
  });

  final LatihanKetukTanda latihan;
  final int mulai;

  /// Pengganti baris atas latihan, untuk papan desain yang memakai baris lain.
  final Widget? kepala;
  final void Function(String id, bool pernahKeliru)? lapor;
  final Penanda? tandai;

  @override
  State<ContohKetukTanda> createState() => _ContohKetukTandaState();
}

class _ContohKetukTandaState extends State<ContohKetukTanda> {
  late int _ke = widget.mulai;
  bool _benar = false;

  @override
  Widget build(BuildContext context) {
    final semua = widget.latihan.soal;
    final soal = semua[_ke];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            widget.kepala ??
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 18, 20, 6),
                  child: Row(
                    spacing: 5,
                    children: [
                      TombolSilang(
                        nama: 'Keluar dari latihan',
                        ketuk: () => setState(() => _ke = 0),
                      ),
                      const SizedBox(),
                      for (final warna in [Warna.kuning, Warna.pudar])
                        Expanded(
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: warna,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            Expanded(
              child: KetukTanda(
                widget.latihan,
                soal,
                key: ValueKey(soal.id),
                giliran: Giliran(
                  maju: (_) {},
                  catatKata: (_) {},
                  terakhir: _ke == semua.length - 1,
                  teksAkhir: null,
                  jawab: ({required benar}) => _benar = benar,
                  lanjut: () {
                    widget.lapor?.call(soal.id, !_benar);
                    setState(() => _ke = (_ke + 1) % semua.length);
                  },
                  ulang: () {},
                  tandai: widget.tandai?.soal(soal.id, soal.kata.teks),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

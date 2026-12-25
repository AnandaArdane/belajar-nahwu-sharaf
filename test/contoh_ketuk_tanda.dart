import 'package:belajar_nahwu_sharaf/data/ketuk_tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/warna.dart';
import 'package:belajar_nahwu_sharaf/komponen/ketuk_tanda.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:material_ui/material_ui.dart';

/// Memasang soal `ketuk-tanda` satu per satu, dengan baris atas seperti di
/// desain. Baris atas dan urutan soal yang sebenarnya dikerjakan di task A5.
class ContohKetukTanda extends StatefulWidget {
  const ContohKetukTanda(
    this.latihan, {
    super.key,
    this.mulai = 0,
    this.kepala,
    this.lapor,
  });

  final LatihanKetukTanda latihan;
  final int mulai;

  /// Pengganti baris atas latihan, untuk papan desain yang memakai baris lain.
  final Widget? kepala;
  final void Function(String id, bool pernahKeliru)? lapor;

  @override
  State<ContohKetukTanda> createState() => _ContohKetukTandaState();
}

class _ContohKetukTandaState extends State<ContohKetukTanda> {
  late int _ke = widget.mulai;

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
                terakhir: _ke == semua.length - 1,
                tandai: () {},
                selesai: (pernahKeliru) {
                  widget.lapor?.call(soal.id, pernahKeliru);
                  setState(() => _ke = (_ke + 1) % semua.length);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

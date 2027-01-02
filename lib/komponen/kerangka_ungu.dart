import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'kalimat.dart';
import 'kerangka_panel.dart';

/// Susunan layar soal yang bagian atasnya ungu: judul dan [soal] di atas,
/// pilihan di tengah, dan panel di bawah. Panelnya selalu terlihat, dan yang
/// lain bergulir kalau tidak muat.
///
/// Latihan yang memakainya mengisi `Latihan.kepalaUngu`, supaya baris kemajuan
/// di atasnya ikut ungu.
class KerangkaUngu extends StatelessWidget {
  const KerangkaUngu({
    super.key,
    required this.judul,
    required this.soal,
    required this.isi,
    required this.panel,
    required this.tinggiKepala,
    required this.tinggiPanel,
  });

  /// Sebagian katanya boleh diwarnai.
  final InlineSpan judul;

  /// Di tengah bagian ungu, di bawah [judul]. Tidak boleh memuat
  /// `LayoutBuilder`, karena tingginya diukur lebih dulu.
  final Widget soal;
  final Widget isi;

  /// [PetunjukPolos] sebelum soal selesai, lalu [PanelHasil].
  final Widget panel;

  /// Tinggi bagian ungu di desain, termasuk baris kemajuan. Di layar pendek
  /// berkurang, dan bertambah kalau isinya tidak muat.
  final double tinggiKepala;

  /// Bertambah kalau tulisannya tidak muat.
  final double tinggiPanel;

  // Tinggi layar di desain dan tinggi `KepalaLatihan`.
  static const _tinggiLayar = 844.0;
  static const _barisKemajuan = 72.0;
  static const _lengkung = 28.0;

  @override
  Widget build(BuildContext context) {
    // Putihnya mulai di bawah tepi atas. Kalau tepat di tepinya, di layar yang
    // pikselnya pecahan tampak garis tipis di bawah baris kemajuan.
    return DiAtasPutih(
      mulai: _lengkung,
      child: LayoutBuilder(
        builder: (context, batas) {
          final tinggi = batas.maxHeight;
          final skala = min(1, tinggi / (_tinggiLayar - _barisKemajuan));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: DiAtasPutih(
                    mulai: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _kepala((tinggiKepala - _barisKemajuan) * skala),
                        isi,
                      ],
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  // Setinggi di desain kalau layarnya juga.
                  minHeight: max(
                    min(tinggiPanel, tinggi * KerangkaPanel.panelTerkecil),
                    tinggiPanel * skala,
                  ),
                  maxHeight: tinggi * KerangkaPanel.panelTerbesar,
                ),
                child: panel,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _kepala(double tinggiTerkecil) => Container(
    constraints: BoxConstraints(minHeight: tinggiTerkecil),
    decoration: const BoxDecoration(
      color: Warna.ungu,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(_lengkung)),
    ),
    child: IntrinsicHeight(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            // Di desain 4 di atas. Flutter membulatkan tinggi baris ke atas.
            padding: const EdgeInsets.fromLTRB(20, 3, 20, 1),
            child: Semantics(
              header: true,
              child: Text.rich(
                judul,
                style: Huruf.judulBagian.copyWith(
                  fontSize: 22,
                  color: Warna.latar,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(child: soal),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Latar putih yang baru [mulai] sekian piksel di bawah tepi atasnya.
class DiAtasPutih extends StatelessWidget {
  const DiAtasPutih({super.key, required this.mulai, required this.child});

  final double mulai;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        top: mulai,
        child: const ColoredBox(color: Warna.latar),
      ),
      child,
    ],
  );
}

/// Petunjuk tanpa kotak selama soal dikerjakan, dengan [tombol] di bawahnya
/// kalau ada.
class PetunjukPolos extends StatelessWidget {
  const PetunjukPolos(this.teks, {super.key, this.gayaArab, this.tombol});

  final String teks;

  /// Lihat [Kalimat.gayaArab].
  final TextStyle? gayaArab;
  final Widget? tombol;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Semantics(
                liveRegion: true,
                child: DefaultTextStyle.merge(
                  textAlign: TextAlign.center,
                  child: Kalimat(
                    [(teks: teks, istilah: null)],
                    gayaArab: gayaArab,
                    gaya: Huruf.keterangan.copyWith(color: Warna.tintaRedup),
                  ),
                ),
              ),
            ),
          ),
          ?tombol,
        ],
      ),
    );
  }
}

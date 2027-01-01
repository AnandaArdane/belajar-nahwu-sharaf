import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'ikon.dart';
import 'kalimat.dart';
import 'teks_arab.dart';
import 'tombol.dart';
import 'umpan_balik.dart';

/// Susunan layar soal dengan [isi] di tengah dan panel di bawah. Panelnya
/// selalu terlihat, dan [isi] bergulir kalau tidak muat.
class KerangkaPanel extends StatelessWidget {
  const KerangkaPanel({
    super.key,
    required this.judul,
    required this.samping,
    required this.keterangan,
    required this.isi,
    required this.panel,
    required this.tinggiPanel,
  });

  final String judul;

  /// Di kanan [judul], atau di bawahnya kalau tidak muat.
  final Widget samping;

  /// Tulisan kecil di bawah [judul].
  final String keterangan;
  final Widget isi;

  /// [PanelPetunjuk] sebelum soal selesai, lalu [PanelHasil].
  final Widget panel;

  /// Bertambah kalau tulisannya tidak muat.
  final double tinggiPanel;

  // Bagian layar yang dipakai panel, supaya [isi] tetap terlihat. Di layar
  // pendek, ruang kosong di bawah petunjuknya ikut berkurang.
  static const panelTerkecil = 0.3;
  static const panelTerbesar = 0.55;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, batas) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _kepala()),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: isi),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: min(tinggiPanel, batas.maxHeight * panelTerkecil),
                maxHeight: batas.maxHeight * panelTerbesar,
              ),
              child: panel,
            ),
          ],
        );
      },
    );
  }

  Widget _kepala() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 2,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Semantics(
              header: true,
              child: Text(
                judul,
                style: Huruf.judulLayar.copyWith(height: 1.45),
              ),
            ),
            samping,
          ],
        ),
        Text(keterangan, style: Huruf.isi.copyWith(color: Warna.tintaRedup)),
      ],
    ),
  );
}

/// Petunjuk selama soal dikerjakan.
class PanelPetunjuk extends StatelessWidget {
  const PanelPetunjuk(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      // Petunjuk yang baru dibaca dari awal lagi.
      key: ValueKey(teks),
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: 74),
        // Tinggi baris Flutter dibulatkan, jadi teks satu baris jatuh tepat di
        // setengah piksel dan turun 1 px dari desain kalau atas-bawahnya sama.
        padding: const EdgeInsets.fromLTRB(16, 13.75, 16, 14.25),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Warna.lembut,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Semantics(
          liveRegion: true,
          child: DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            child: Kalimat([(teks: teks, istilah: null)], gaya: Huruf.isi),
          ),
        ),
      ),
    );
  }
}

/// Penjelasan setelah soal selesai, dengan tombol untuk mengulang dan lanjut.
class PanelHasil extends StatelessWidget {
  const PanelHasil({
    super.key,
    required this.judul,
    this.pembuka,
    required this.isi,
    this.gayaArab,
    this.benar = true,
    this.kaidah,
    this.tambahan,
    this.tandai,
    required this.ulang,
    required this.teksLanjut,
    required this.lanjut,
  });

  final String judul;

  /// Lihat [Kalimat.pembuka].
  final String? pembuka;
  final String isi;

  /// Lihat [Kalimat.gayaArab].
  final TextStyle? gayaArab;

  /// Panelnya kuning kalau benar, dan pudar kalau keliru.
  final bool benar;

  /// Kutipan kitab berbahasa Arab di bawah [isi].
  final String? kaidah;

  /// Tulisan lebih kecil di bawah [isi], misalnya arti ayatnya.
  final String? tambahan;

  /// Lihat [UmpanBalik.tandai].
  final SoalDitandai? tandai;
  final VoidCallback ulang;
  final String teksLanjut;
  final VoidCallback lanjut;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: benar ? Warna.kuning : Warna.pudar,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: SingleChildScrollView(child: _tulisan())),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              20 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Row(
              spacing: 10,
              children: [
                TombolIkon(
                  GambarIkon.ulang,
                  nama: 'Coba soal ini lagi',
                  tebal: 2,
                  latar: Colors.transparent,
                  ketuk: ulang,
                ),
                Expanded(child: Tombol(teksLanjut, ketuk: lanjut)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tulisan() => Stack(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(right: tandai == null ? 0 : 106),
                child: Text(
                  judul,
                  style: Huruf.judulBagian.copyWith(height: 1.45),
                ),
              ),
              Kalimat(
                [(teks: isi, istilah: null)],
                pembuka: pembuka,
                gayaArab: gayaArab,
                gaya: Huruf.keterangan,
                tautkan: true,
              ),
              if (kaidah case final teks?)
                DefaultTextStyle.merge(
                  textAlign: TextAlign.center,
                  child: TeksArab(
                    [PotonganArab(teks)],
                    ukuran: 16,
                    tinggi: 1.8,
                    tebal: FontWeight.w500,
                  ),
                ),
              if (tambahan case final teks?)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(teks, style: Huruf.kecil),
                ),
            ],
          ),
        ),
      ),
      if (tandai case final soal?)
        Positioned(top: 9, right: 0, child: TombolTandai(soal, jarakKanan: 20)),
    ],
  );
}

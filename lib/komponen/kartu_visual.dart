import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'kartu.dart';
import 'label_baru.dart';
import 'teks_arab.dart';

const _tinggi = 300.0;
const _tepi = 18.0;

/// Jarak paling kecil antara keterangan dan katanya.
const _celah = 8.0;

/// Kartu di layar penjelasan. Titik di bawahnya menunjukkan [langkah] keberapa.
class KartuVisual extends StatelessWidget {
  const KartuVisual(
    this.visual, {
    super.key,
    required this.jenis,
    required this.langkah,
    required this.jumlahLangkah,
  });

  final Visual visual;
  final JenisKartu jenis;

  /// Mulai dari 0.
  final int langkah;
  final int jumlahLangkah;

  @override
  Widget build(BuildContext context) {
    return KartuKata(
      jenis: jenis,
      tinggi: _tinggi,
      child: Column(
        children: [
          Muncul(
            key: ValueKey(langkah),
            child: DenganLabelBaru(
              baru: switch (visual) {
                VisualKata(:final kata) ||
                VisualGeser(:final kata) => kata.baru,
                VisualDaftar() || VisualBanding() => false,
              },
              jenis: jenis,
              tepi: 16,
              child: Container(
                // Isinya di tengah, di atas ruang untuk titik.
                constraints: const BoxConstraints(minHeight: _tinggi - 24),
                padding: const EdgeInsets.symmetric(
                  horizontal: _tepi,
                  vertical: 12,
                ),
                alignment: Alignment.center,
                child: _isi(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 14),
            child: _Titik(langkah, jumlah: jumlahLangkah, warna: jenis.tulisan),
          ),
        ],
      ),
    );
  }

  Widget _isi() => switch (visual) {
    VisualKata(:final kata) => _KataBesar(kata, jenis: jenis),
    VisualDaftar(:final baris) => _Baris(
      baris,
      jenis: jenis,
      ukuran: baris.any((b) => b.kata.teks.contains(' ')) ? 28 : 36,
      // Di kartu netral labelnya arti kata, bukan keterangan.
      gayaLabel: jenis != JenisKartu.netral
          ? Huruf.kecil
          // Lebih kecil kalau ada label "Baru", supaya tetap sebaris.
          : baris.any((b) => b.kata.baru)
          ? Huruf.isi.copyWith(fontWeight: FontWeight.w600)
          : Huruf.tombol,
    ),
    VisualBanding(:final baris) => _Baris(
      baris,
      jenis: jenis,
      ukuran: _semuaBaloo(baris) ? 46 : 50,
      gayaLabel: jenis.terang
          ? Huruf.kecil.copyWith(fontWeight: FontWeight.w600)
          : Huruf.kecil,
    ),
    VisualGeser(:final kata, :final baris) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Center(child: KataKartu(kata, jenis: jenis, ukuran: 56)),
        for (final (i, b) in baris.indexed)
          PanelKartu(
            jenis: jenis,
            tinggi: 66,
            child: _DuaSisi(
              kiri: Text(b.label),
              kanan: Text(
                b.teks,
                style: Huruf.tombol.copyWith(
                  color: i == baris.length - 1 ? jenis.tanda : jenis.redup,
                ),
              ),
            ),
          ),
      ],
    ),
  };
}

final _tanwin = RegExp('[\u064B-\u064D]');

/// Kalau contoh utamanya bertanwin, semua baris memakai huruf yang sama supaya
/// bentuk katanya bisa dibandingkan.
bool _semuaBaloo(List<BarisKata> baris) =>
    baris.first.kata.teks.contains(_tanwin);

class _KataBesar extends StatelessWidget {
  const _KataBesar(this.kata, {required this.jenis});

  final KataArab kata;
  final JenisKartu jenis;

  @override
  Widget build(BuildContext context) {
    final arti = kata.arti;
    final letak = Text(
      '${kata.surah} ayat ${kata.ayat}',
      textAlign: TextAlign.center,
      style: jenis == JenisKartu.netral ? TextStyle(color: jenis.redup) : null,
    );
    Widget susun(double ukuran) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        KataKartu(kata, jenis: jenis, ukuran: ukuran),
        if (arti != null)
          Text(
            arti,
            textAlign: TextAlign.center,
            style: Huruf.arti.copyWith(color: jenis.tanda),
          ),
        letak,
      ],
    );
    if (!jenis.terang) return susun(kata.teks.contains(_tanwin) ? 96 : 88);
    // Di kartu terang, bagian yang ditandai hanya terbaca di atas panel.
    return PanelKartu(
      jenis: jenis,
      tinggi: 236,
      lengkung: 20,
      child: Center(child: susun(kata.teks.contains(' ') ? 58 : 72)),
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(
    this.baris, {
    required this.jenis,
    required this.ukuran,
    required this.gayaLabel,
  });

  final List<BarisKata> baris;
  final JenisKartu jenis;
  final double ukuran;
  final TextStyle gayaLabel;

  @override
  Widget build(BuildContext context) {
    final huruf = _semuaBaloo(baris) ? HurufArab.balooBhaijaan : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (:label, :kata) in baris)
          PanelKartu(
            jenis: jenis,
            child: _DuaSisi(
              kiri: _Keterangan(
                label ?? '${kata.surah} ${kata.ayat}',
                gaya: label == null ? null : gayaLabel,
                kata: kata,
                jenis: jenis,
                ukuranKata: ukuran,
                huruf: huruf,
              ),
              kanan: KataKartu(
                kata,
                jenis: jenis,
                ukuran: ukuran,
                huruf: huruf,
              ),
            ),
          ),
      ],
    );
  }
}

/// Keterangan di kiri [kata], dengan label "Baru" di kanannya. Kalau tidak
/// muat di samping [kata], labelnya pindah ke bawah keterangan.
class _Keterangan extends StatelessWidget {
  const _Keterangan(
    this.teks, {
    required this.gaya,
    required this.kata,
    required this.jenis,
    required this.ukuranKata,
    required this.huruf,
  });

  final String teks;
  final TextStyle? gaya;
  final KataArab kata;
  final JenisKartu jenis;
  final double ukuranKata;
  final HurufArab? huruf;

  static const _jarak = 10.0;

  @override
  Widget build(BuildContext context) {
    final tulisan = Text(teks, style: gaya);
    if (!kata.baru) return tulisan;
    final label = LabelBaru(jenis: jenis);
    double lebar(InlineSpan isi) {
      final pengukur = TextPainter(
        text: isi,
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final hasil = pengukur.width;
      pengukur.dispose();
      return hasil;
    }

    final lebarTeks = lebar(
      TextSpan(
        text: teks,
        style: DefaultTextStyle.of(context).style.merge(gaya),
      ),
    );
    final lebarLabel = lebar(LabelBaru.tulisan) + 2 * LabelBaru.jarakSisi;
    final lebarKata = lebar(
      susunTeksArab(
        [PotonganArab(kata.teks)],
        ukuran: ukuranKata,
        tinggi: 1,
        huruf: huruf,
      ),
    );
    return LayoutBuilder(
      builder: (context, batas) {
        final sisa = batas.maxWidth - _celah - lebarKata;
        // Kalau katanya tetap turun ke bawah, seluruh lebarnya bisa dipakai.
        final tempat = max(lebarTeks, lebarLabel) <= sisa
            ? sisa
            : batas.maxWidth;
        if (lebarTeks + _jarak + lebarLabel > tempat) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [tulisan, label],
          );
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _jarak,
          children: [
            Flexible(child: tulisan),
            label,
          ],
        );
      },
    );
  }
}

/// Dua isi di tepi kiri dan kanan. Kalau tidak muat, yang kanan turun ke bawah.
class _DuaSisi extends StatelessWidget {
  const _DuaSisi({required this.kiri, required this.kanan});

  final Widget kiri;
  final Widget kanan;

  @override
  Widget build(BuildContext context) {
    return Align(
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: _celah,
          children: [kiri, kanan],
        ),
      ),
    );
  }
}

/// Kata di atas kartu, dengan bagian yang ditandai berwarna. Mengecil kalau
/// lebih lebar dari tempatnya, supaya tidak terpotong.
class KataKartu extends StatelessWidget {
  const KataKartu(
    this.kata, {
    super.key,
    required this.jenis,
    required this.ukuran,
    this.tinggi = 1.75,
    this.huruf,
    this.barisReadex = false,
  });

  final KataArab kata;
  final JenisKartu jenis;
  final double ukuran;

  /// Tinggi baris, sama dengan `line-height` di desain.
  final double tinggi;
  final HurufArab? huruf;

  /// Lihat [TeksArab.barisReadex].
  final bool barisReadex;

  @override
  Widget build(BuildContext context) {
    final baris = ukuran * tinggi;
    return Transform.translate(
      // Tinggi baris yang pecahan dibulatkan ke atas oleh Flutter, dan ke
      // bawah di desain.
      offset: Offset(0, (baris.floor() - baris.ceil()).toDouble()),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: TeksArab(
          [
            for (final (i, teks) in kata.bagian.indexed)
              PotonganArab(
                teks,
                warna: kata.tandai.contains(i) ? jenis.tanda : null,
              ),
          ],
          ukuran: ukuran,
          tinggi: tinggi,
          warna: jenis.tulisan,
          huruf: huruf,
          barisReadex: barisReadex,
        ),
      ),
    );
  }
}

class _Titik extends StatelessWidget {
  const _Titik(this.ke, {required this.jumlah, required this.warna});

  final int ke;
  final int jumlah;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Penjelasan ${ke + 1} dari $jumlah',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          for (var i = 0; i < jumlah; i++)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == ke ? warna : warna.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}

/// Isinya membesar sebentar saat baru tampil, seperti di desain.
class Muncul extends StatelessWidget {
  const Muncul({super.key, required this.child});

  final Widget child;

  static final _gerak = TweenSequence([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.94,
        end: 1.04,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 55,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.04,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 45,
    ),
  ]);

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 700),
      builder: (context, t, child) =>
          Transform.scale(scale: _gerak.transform(t), child: child),
      child: child,
    );
  }
}

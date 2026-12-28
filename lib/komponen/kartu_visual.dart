import 'package:flutter/widgets.dart';

import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'kartu.dart';
import 'teks_arab.dart';

const _tinggi = 300.0;
const _tepi = 18.0;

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
      gayaLabel: jenis == JenisKartu.netral ? Huruf.tombol : Huruf.kecil,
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
              kiri: label == null
                  ? Text('${kata.surah} ${kata.ayat}')
                  : Text(label, style: gayaLabel),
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
          spacing: 12,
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

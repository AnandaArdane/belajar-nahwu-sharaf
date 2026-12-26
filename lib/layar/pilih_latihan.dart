import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/kemajuan.dart';
import '../data/pelajaran.dart';
import '../data/pilihan_latihan.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/dua_kolom.dart';
import '../komponen/ikon.dart';
import '../komponen/teks_arab.dart';

/// Memilih latihan di luar sesi. Yang materinya belum dipelajari hanya
/// disebutkan tahapnya.
class LayarPilihLatihan extends StatelessWidget {
  const LayarPilihLatihan(
    this.pilihan, {
    super.key,
    required this.kemajuan,
    required this.buka,
  });

  final List<PilihanLatihan> pilihan;
  final Kemajuan kemajuan;
  final ValueChanged<BahanLatihan> buka;

  @override
  Widget build(BuildContext context) {
    final kotak = <_Terbuka>[];
    final lebar = <_Terbuka>[];
    final terkunci = <PilihanLatihan>[];
    for (final p in pilihan) {
      if ((p.kartu, p.berikutnya(kemajuan)) case (
        (:final gaya, :final kata),
        final bahan?,
      )) {
        (gaya.lebar ? lebar : kotak).add((
          pilihan: p,
          gaya: gaya,
          kata: kata,
          ketuk: () => buka(bahan),
        ));
      } else {
        terkunci.add(p);
      }
    }
    // Kotak yang tidak punya pasangan dilebarkan.
    if (kotak.length.isOdd) lebar.insert(0, kotak.removeLast());
    // Yang terbuka lebih dulu di atas. Yang setahap tetap menurut datanya.
    final tahap = {for (final p in terkunci) p.tahap}.toList()..sort();
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              // Di desain 26 dan 12. Flutter menggambar hurufnya 1 lebih bawah.
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 13),
              child: Semantics(
                header: true,
                child: Text(
                  'Mau latihan apa?',
                  style: Huruf.judulLayar.copyWith(height: 1.15),
                ),
              ),
            ),
            if (kotak.isNotEmpty || lebar.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Column(
                  spacing: 10,
                  children: [
                    if (kotak.isNotEmpty)
                      DuaKolom([for (final t in kotak) _KartuKotak(t)]),
                    for (final t in lebar) _KartuLebar(t),
                  ],
                ),
              ),
            if (terkunci.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Terbuka setelah materinya dipelajari',
                        style: Huruf.tombol.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    for (final t in tahap)
                      for (final p in terkunci)
                        if (p.tahap == t) _Terkunci(p),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Pilihan yang bisa dimulai, beserta isi kartunya.
typedef _Terbuka = ({
  PilihanLatihan pilihan,
  GayaPilihan gaya,
  List<KataArab> kata,
  VoidCallback ketuk,
});

class _Kartu extends StatelessWidget {
  const _Kartu({
    required this.latar,
    required this.tinggi,
    required this.jarak,
    required this.ketuk,
    required this.child,
  });

  final Color latar;
  final double tinggi;
  final EdgeInsets jarak;
  final VoidCallback ketuk;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: latar,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: ketuk,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: tinggi),
              child: Padding(padding: jarak, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Judul dan keterangan di dalam kartu.
class _Tulisan extends StatelessWidget {
  const _Tulisan(this.pilihan, {required this.warna});

  final PilihanLatihan pilihan;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      // Di desain 3. Flutter membulatkan tinggi baris keterangannya ke atas.
      spacing: 2,
      children: [
        Text(
          pilihan.judul,
          style: Huruf.pilihan.copyWith(fontSize: 16, color: warna),
        ),
        Text(
          pilihan.isi,
          style: Huruf.label.copyWith(
            height: 1.35,
            fontWeight: FontWeight.w400,
            color: warna,
          ),
        ),
      ],
    );
  }
}

class _KartuKotak extends StatelessWidget {
  const _KartuKotak(this.terbuka);

  final _Terbuka terbuka;

  @override
  Widget build(BuildContext context) {
    final (:pilihan, :gaya, :kata, :ketuk) = terbuka;
    return _Kartu(
      latar: gaya.latar,
      tinggi: 188,
      jarak: const EdgeInsets.all(14),
      ketuk: ketuk,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: Center(child: _Contoh(gaya, kata))),
          _Tulisan(pilihan, warna: gaya.tulisan),
        ],
      ),
    );
  }
}

class _KartuLebar extends StatelessWidget {
  const _KartuLebar(this.terbuka);

  final _Terbuka terbuka;

  @override
  Widget build(BuildContext context) {
    final (:pilihan, :gaya, :kata, :ketuk) = terbuka;
    return _Kartu(
      latar: gaya.latar,
      tinggi: 76,
      jarak: const EdgeInsets.symmetric(horizontal: 18),
      ketuk: ketuk,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: _Tulisan(pilihan, warna: gaya.tulisan)),
          Flexible(child: _Contoh(gaya, kata)),
        ],
      ),
    );
  }
}

/// Contoh hanya hiasan, jadi mengecil kalau tidak muat dan tidak dibacakan.
class _Contoh extends StatelessWidget {
  const _Contoh(this.gaya, this.kata);

  final GayaPilihan gaya;
  final List<KataArab> kata;

  @override
  Widget build(BuildContext context) {
    final warna = gaya.tulisan;
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: switch (gaya) {
          GayaPilihan.tanda => _kata(
            kata.single,
            ukuran: 38,
            warna: warna,
            tanda: Warna.kuning,
          ),
          GayaPilihan.isim => _KataDiburu(
            kata.single,
            ukuran: 28,
            latar: const ShapeDecoration(
              color: Warna.isim,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
            warna: Warna.latar,
            tepi: 6,
          ),
          GayaPilihan.fiil => _KataDiburu(
            kata.single,
            ukuran: 25,
            latar: const ShapeDecoration(
              color: Warna.fiil,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
            ),
            warna: Warna.tinta,
            tepi: 12,
          ),
          GayaPilihan.huruf => _KataDiburu(
            kata.single,
            ukuran: 28,
            latar: const ShapeDecoration(
              color: Warna.huruf,
              shape: _SegiEnam(),
            ),
            warna: Warna.tinta,
            tepi: 16,
          ),
          GayaPilihan.bentuk => _Ubin(
            latar: Warna.fiilPanel,
            lengkung: 18,
            tepi: 16,
            child: _kata(
              kata.single,
              ukuran: 34,
              warna: warna,
              tanda: Warna.fiilTanda,
            ),
          ),
          GayaPilihan.jenis => const _TigaBentuk(),
          GayaPilihan.pasangan => Row(
            textDirection: TextDirection.rtl,
            spacing: 6,
            children: [
              for (final k in kata)
                _Ubin(
                  latar: Warna.latar,
                  lengkung: 14,
                  tepi: 10,
                  child: _kata(k, ukuran: 24, warna: warna),
                ),
            ],
          ),
          GayaPilihan.harakat => Row(
            textDirection: TextDirection.rtl,
            spacing: 10,
            children: [
              _kata(kata.single, ukuran: 36, warna: warna),
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Warna.kuning,
                  shape: BoxShape.circle,
                ),
                child: TeksArab(
                  [PotonganArab(_ditandai(kata.single).join())],
                  ukuran: 24,
                  tinggi: 1,
                  warna: Warna.tinta,
                ),
              ),
            ],
          ),
          GayaPilihan.akar => Row(
            textDirection: TextDirection.rtl,
            spacing: 6,
            children: [
              for (final bagian in _ditandai(kata.single))
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: Warna.ungu,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TeksArab(
                    [PotonganArab(tanpaHarakat(bagian))],
                    ukuran: 20,
                    tinggi: 1,
                    warna: Warna.kuning,
                  ),
                ),
            ],
          ),
          GayaPilihan.kata => _kata(kata.single, ukuran: 32, warna: warna),
        },
      ),
    );
  }

  static Iterable<String> _ditandai(KataArab kata) =>
      kata.tandai.map((i) => kata.bagian[i]);

  static Widget _kata(
    KataArab kata, {
    required double ukuran,
    required Color warna,
    Color? tanda,
  }) => TeksArab(
    [
      for (final (i, teks) in kata.bagian.indexed)
        PotonganArab(teks, warna: kata.tandai.contains(i) ? tanda : null),
    ],
    ukuran: ukuran,
    tinggi: 1.75,
    warna: warna,
  );
}

/// Kata di dalam ayat, yang diburu berlatar seperti di latihannya.
class _KataDiburu extends StatelessWidget {
  const _KataDiburu(
    this.kata, {
    required this.ukuran,
    required this.latar,
    required this.warna,
    required this.tepi,
  });

  final KataArab kata;
  final double ukuran;
  final Decoration latar;

  /// Tulisan di atas [latar].
  final Color warna;

  /// Jarak di kiri dan kanan tulisannya.
  final double tepi;

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.rtl,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        for (final (i, teks) in kata.bagian.indexed)
          if (kata.tandai.contains(i))
            Container(
              padding: EdgeInsets.fromLTRB(tepi, 0, tepi, 6),
              decoration: latar,
              child: TeksArab(
                [PotonganArab(teks)],
                ukuran: ukuran,
                tinggi: 1.5,
                warna: warna,
              ),
            )
          else
            TeksArab(
              [PotonganArab(teks)],
              ukuran: ukuran,
              tinggi: 1.75,
              warna: Warna.tinta,
            ),
      ],
    );
  }
}

/// Segi enam yang ujungnya 12 di kiri dan kanan, berapa pun tingginya.
class _SegiEnam extends OutlinedBorder {
  const _SegiEnam();

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addPolygon([
        Offset(rect.left + 12, rect.top),
        Offset(rect.right - 12, rect.top),
        rect.centerRight,
        Offset(rect.right - 12, rect.bottom),
        Offset(rect.left + 12, rect.bottom),
        rect.centerLeft,
      ], true);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  OutlinedBorder copyWith({BorderSide? side}) => this;

  @override
  ShapeBorder scale(double t) => this;
}

class _Ubin extends StatelessWidget {
  const _Ubin({
    required this.latar,
    required this.lengkung,
    required this.tepi,
    required this.child,
  });

  final Color latar;
  final double lengkung;
  final double tepi;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: tepi),
    decoration: BoxDecoration(
      color: latar,
      borderRadius: BorderRadius.circular(lengkung),
    ),
    child: child,
  );
}

/// Bentuk isim, fi'il, dan huruf seperti di latihan pilah kata.
class _TigaBentuk extends StatelessWidget {
  const _TigaBentuk();

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Warna.isim,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: Warna.fiil,
          shape: BoxShape.circle,
        ),
      ),
      Transform.rotate(
        angle: pi / 4,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Warna.huruf,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
    ],
  );
}

class _Terkunci extends StatelessWidget {
  const _Terkunci(this.pilihan);

  final PilihanLatihan pilihan;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        value: 'Belum terbuka',
        child: Container(
          constraints: const BoxConstraints(minHeight: 61),
          // Tanpa ini, pembulatan tinggi baris menurunkan tulisannya.
          padding: const EdgeInsets.only(bottom: 2),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Warna.pudar)),
          ),
          child: Row(
            spacing: 12,
            children: [
              const Ikon(
                GambarIkon.gembok,
                ukuran: 18,
                warna: Warna.tintaRedup,
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pilihan.judul,
                      style: Huruf.isi.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      pilihan.isi,
                      style: Huruf.label.copyWith(
                        fontWeight: FontWeight.w400,
                        color: Warna.tintaRedup,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Tahap ${pilihan.tahap}',
                style: Huruf.kecil.copyWith(color: Warna.tintaRedup),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

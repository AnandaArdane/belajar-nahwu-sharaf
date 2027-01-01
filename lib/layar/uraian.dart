import 'package:material_ui/material_ui.dart';

import '../data/pelajaran.dart';
import '../data/teori.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kalimat.dart';
import '../komponen/kartu.dart';
import '../komponen/teks_arab.dart';
import 'teori.dart';

final _isi = Huruf.isi.copyWith(height: 24 / 16);
final _nama = Huruf.isi.copyWith(height: 21 / 16, fontWeight: FontWeight.w600);
final _ket = Huruf.kecil.copyWith(height: 19 / 14, color: Warna.tintaRedup);

const _garis = BorderSide(color: Warna.pudar, width: 2);

/// Isi satu halaman [Uraian], di bawah judulnya.
class IsiUraian extends StatelessWidget {
  const IsiUraian(this.uraian, {super.key, required this.jenis});

  final Uraian uraian;
  final JenisKartu jenis;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: switch (uraian) {
      UraianBayangan(:final isi) => [_bayangan(isi)],
      UraianDasar(:final isi, :final baris) => [
        for (final p in isi) _paragraf(p, bawah: 10),
        for (final (i, b) in baris.indexed)
          _BarisKata(
            b.teks,
            b.ket,
            kata: [for (final k in b.kata) _keping(k)],
            bergaris: i > 0,
          ),
      ],
      UraianLangkah(:final isi, :final baris) => [
        _paragraf(isi),
        for (final (i, b) in baris.indexed)
          _BarisKata(
            b.teks,
            b.ket,
            kata: [for (final k in b.kata) _polos(k)],
            depan: _Nomor(i + 1),
            bergaris: i > 0,
          ),
      ],
      UraianTabel(:final isi, :final grup) => [
        _paragraf(isi),
        _tabel(context, grup),
      ],
      UraianBedah(:final isi, :final ayat, :final baris, :final penutup) => [
        _paragraf(isi),
        if (ayat != null) _ayat(ayat),
        for (final (i, b) in baris.indexed)
          _BarisKata(
            _teks(b.arti),
            _teks(b.baca),
            kata: [_polos(b.kata)],
            bergaris: i > 0,
          ),
        const SizedBox(height: 10),
        KartuKeterangan(
          child: Kalimat(penutup, gaya: _isi.copyWith(color: Warna.tinta)),
        ),
      ],
      UraianKeliru(:final baris) => [
        for (final b in baris)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _keliru(b.salah, b.benar),
          ),
      ],
    },
  );

  Paragraf _teks(String teks) => [(teks: teks, istilah: null)];

  Widget _paragraf(Paragraf p, {double bawah = 12}) => Padding(
    padding: EdgeInsets.fromLTRB(2, 0, 2, bawah),
    child: Kalimat(p, gaya: _isi),
  );

  Widget _bayangan(List<Paragraf> isi) => KartuKata(
    jenis: jenis,
    jarak: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        for (final p in isi)
          Kalimat(
            p,
            gaya: Huruf.isi.copyWith(
              fontSize: 18,
              height: 27 / 18,
              color: jenis.tulisan,
            ),
          ),
      ],
    ),
  );

  Widget _polos(KataArab kata) =>
      KataPolos(kata, ukuran: 28, tinggi: 55 / 28, tanda: jenis.tandaPutih);

  /// Kata di atas kotak kecil, misalnya akhiran yang dikenalkan sendirian.
  Widget _keping(KataArab kata) => Container(
    constraints: const BoxConstraints(minWidth: 84),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: Warna.lembut,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: KataPolos(
        kata,
        ukuran: 26,
        tinggi: 46 / 26,
        tanda: jenis.tandaPutih,
      ),
    ),
  );

  Widget _ayat(KataArab kata) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: KartuKata(
      jenis: jenis,
      lengkung: 20,
      jarak: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text.rich(
        susunTeksArab(
          [PotonganArab(kata.teks)],
          ukuran: 28,
          tinggi: 55 / 28,
          warna: jenis.tulisan,
          huruf: HurufArab.bertanwin(kata.teks),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        locale: const Locale('ar'),
      ),
    ),
  );

  Widget _tabel(
    BuildContext context,
    List<({String? nama, List<BarisTabel> baris})> grup,
  ) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: const Border.fromBorderSide(_garis),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final g in grup) ...[
            if (g.nama case final nama?)
              Container(
                color: Warna.ungu,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(
                  nama,
                  style: Huruf.kecil.copyWith(
                    height: 20 / 14,
                    fontWeight: FontWeight.w600,
                    color: Warna.latar,
                  ),
                ),
              ),
            for (final (i, b) in g.baris.indexed)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: i > 0
                    ? const BoxDecoration(border: Border(top: _garis))
                    : null,
                child: _barisTabel(context, b),
              ),
          ],
        ],
      ),
    ),
  );

  Widget _barisTabel(BuildContext context, BarisTabel b) {
    final tulisan = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(b.nama, style: _nama),
        Text(b.arti, style: _ket),
      ],
    );
    final kata = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 96, maxWidth: 190),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KataPolos(
            b.kata,
            ukuran: 28,
            tinggi: 48 / 28,
            tanda: jenis.tandaPutih,
          ),
          Text(b.baca, textAlign: TextAlign.center, style: _ket),
        ],
      ),
    );
    return hurufBesar(context)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tulisan,
              Align(alignment: Alignment.centerLeft, child: kata),
            ],
          )
        : Row(
            spacing: 12,
            children: [
              Expanded(child: tulisan),
              kata,
            ],
          );
  }

  Widget _keliru(Paragraf salah, Paragraf benar) => KartuKeterangan(
    lengkung: 20,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Keliru', style: _ket),
        Kalimat(salah, gaya: _nama.copyWith(color: Warna.tinta)),
        const SizedBox(height: 10),
        Text('Yang benar', style: _ket),
        Kalimat(benar, gaya: _isi.copyWith(color: Warna.tinta)),
      ],
    ),
  );
}

/// Keterangan di kiri dan katanya di kanan. Kalau katanya lebih dari satu,
/// atau hurufnya diperbesar, katanya di bawah keterangan.
class _BarisKata extends StatelessWidget {
  const _BarisKata(
    this.teks,
    this.ket, {
    required this.kata,
    this.depan,
    required this.bergaris,
  });

  final Paragraf teks;
  final Paragraf? ket;
  final List<Widget> kata;
  final Widget? depan;
  final bool bergaris;

  @override
  Widget build(BuildContext context) {
    final diBawah = kata.length > 1 || hurufBesar(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      decoration: bergaris
          ? const BoxDecoration(border: Border(top: _garis))
          : null,
      child: Row(
        spacing: 12,
        children: [
          ?depan,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Kalimat(teks, gaya: _nama),
                if (ket case final ket?) Kalimat(ket, gaya: _ket),
                if (diBawah && kata.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(spacing: 12, runSpacing: 4, children: kata),
                  ),
              ],
            ),
          ),
          if (!diBawah && kata.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 170),
              child: kata.single,
            ),
        ],
      ),
    );
  }
}

class _Nomor extends StatelessWidget {
  const _Nomor(this.nomor);

  final int nomor;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.2,
    child: Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Warna.kuning,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$nomor',
        style: Huruf.isi.copyWith(
          height: 20 / 16,
          fontWeight: FontWeight.w600,
          color: Warna.ungu,
        ),
      ),
    ),
  );
}

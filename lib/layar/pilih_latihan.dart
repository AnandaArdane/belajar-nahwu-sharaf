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
    final kotak = <Widget>[];
    final lebar = <Widget>[];
    final terkunci = <PilihanLatihan>[];
    for (final p in pilihan) {
      if ((p.kartu, p.berikutnya(kemajuan)) case (
        (:final gaya, :final kata),
        final bahan?,
      )) {
        void ketuk() => buka(bahan);
        gaya == GayaPilihan.ungu
            ? lebar.add(_KartuLebar(p, kata: kata, ketuk: ketuk))
            : kotak.add(_KartuKotak(p, gaya: gaya, kata: kata, ketuk: ketuk));
      } else {
        terkunci.add(p);
      }
    }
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
                  children: [if (kotak.isNotEmpty) DuaKolom(kotak), ...lebar],
                ),
              ),
            if (terkunci.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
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
      spacing: 3,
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
  const _KartuKotak(
    this.pilihan, {
    required this.gaya,
    required this.kata,
    required this.ketuk,
  });

  final PilihanLatihan pilihan;
  final GayaPilihan gaya;
  final KataArab kata;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    final kuning = gaya == GayaPilihan.kuning;
    final tulisan = kuning ? Warna.tinta : Warna.latar;
    return _Kartu(
      latar: kuning ? Warna.kuning : Warna.isim,
      tinggi: 188,
      jarak: const EdgeInsets.all(14),
      ketuk: ketuk,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: _Contoh(
                child: kuning
                    ? _KataDiburu(kata)
                    : TeksArab(
                        [
                          for (final (i, teks) in kata.bagian.indexed)
                            PotonganArab(
                              teks,
                              warna: kata.tandai.contains(i)
                                  ? Warna.kuning
                                  : null,
                            ),
                        ],
                        ukuran: 38,
                        tinggi: 1.75,
                        warna: tulisan,
                      ),
              ),
            ),
          ),
          _Tulisan(pilihan, warna: tulisan),
        ],
      ),
    );
  }
}

/// Kata di dalam ayat, yang diburu berlatar biru seperti di latihannya.
class _KataDiburu extends StatelessWidget {
  const _KataDiburu(this.kata);

  final KataArab kata;

  @override
  Widget build(BuildContext context) {
    TeksArab tulisan(String teks, Color warna) =>
        TeksArab([PotonganArab(teks)], ukuran: 28, tinggi: 1.75, warna: warna);
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      children: [
        for (final (i, teks) in kata.bagian.indexed)
          kata.tandai.contains(i)
              ? Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Lebih besar dari di desain, supaya semua harakatnya
                    // terbaca di atas biru.
                    Positioned.fill(
                      left: -6,
                      right: -2,
                      bottom: -5,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Warna.isim,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    tulisan(teks, Warna.latar),
                  ],
                )
              : tulisan(teks, Warna.tinta),
      ],
    );
  }
}

class _KartuLebar extends StatelessWidget {
  const _KartuLebar(this.pilihan, {required this.kata, required this.ketuk});

  final PilihanLatihan pilihan;
  final KataArab kata;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    return _Kartu(
      latar: Warna.ungu,
      tinggi: 76,
      jarak: const EdgeInsets.symmetric(horizontal: 18),
      ketuk: ketuk,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: _Tulisan(pilihan, warna: Warna.latar)),
          Flexible(
            child: _Contoh(
              child: TeksArab(
                [PotonganArab(kata.teks)],
                ukuran: 32,
                tinggi: 1.75,
                warna: Warna.latar,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Contoh hanya hiasan, jadi mengecil kalau tidak muat dan tidak dibacakan.
class _Contoh extends StatelessWidget {
  const _Contoh({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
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

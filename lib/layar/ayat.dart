import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/kemajuan.dart';
import '../data/menyala.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kalimat.dart';
import '../komponen/kepala_ungu.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';

/// Membaca satu ayat di akhir sesi, tanpa soal. Kata yang sudah dipelajari
/// menyala, dan setiap kata bisa diketuk.
class LayarAyat extends StatefulWidget {
  const LayarAyat(
    this.ayat, {
    super.key,
    required this.kemajuan,
    required this.keluar,
    required this.selesai,
  });

  final AyatMenyala ayat;
  final Kemajuan kemajuan;
  final VoidCallback keluar;
  final VoidCallback selesai;

  @override
  State<LayarAyat> createState() => _LayarAyatState();
}

class _LayarAyatState extends State<LayarAyat> {
  /// Nomor kata yang diketuk. Kosong selama panelnya berisi petunjuk atau arti.
  int? _dipilih;
  bool _artiDibuka = false;

  void _lihatArti() => setState(() {
    _dipilih = null;
    _artiDibuka = true;
  });

  @override
  Widget build(BuildContext context) {
    final LayarAyat(:ayat, :kemajuan, :keluar, :selesai) = widget;
    final menyala = ayat.menyala(kemajuan);
    return AnnotatedRegion(
      value: gayaBarUngu,
      child: Scaffold(
        backgroundColor: Warna.ungu,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, batas) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(child: _kepala(menyala.length)),
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: _kata(menyala)),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  constraints: BoxConstraints(
                    minHeight: min(184, batas.maxHeight * 0.3),
                    maxHeight: max(184, batas.maxHeight * 0.4),
                  ),
                  decoration: BoxDecoration(
                    color: Warna.unguSedang,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Center(
                    heightFactor: 1,
                    child: SingleChildScrollView(
                      key: ValueKey((_dipilih, _artiDibuka)),
                      // Di desain 16. Tinggi baris Flutter dibulatkan ke atas,
                      // jadi isinya turun 1 kalau atas-bawahnya sama.
                      padding: const EdgeInsets.fromLTRB(18, 15, 18, 17),
                      child: Semantics(
                        container: true,
                        liveRegion: true,
                        child: _panel(menyala),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  child: Tombol(
                    _artiDibuka ? 'Selesai' : 'Lihat arti ayat',
                    gaya: GayaTombol.maju,
                    ketuk: _artiDibuka ? selesai : _lihatArti,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kepala(int dikenal) {
    final AyatMenyala(:surah, :nomor, :kata) = widget.ayat;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TombolSilang(nama: 'Tutup', ketuk: widget.keluar, warna: Warna.latar),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$surah ayat $nomor',
                  style: Huruf.kecil.copyWith(color: Warna.terangRedup),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    '$dikenal dari ${kata.length} kata kamu kenal',
                    style: Huruf.judulLayar.copyWith(color: Warna.latar),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Satu huruf untuk seluruh ayatnya kalau ada tanda bacaannya.
  late final _huruf = HurufArab.untukFrasa(widget.ayat.kata.map((k) => k.teks));

  Widget _kata(Set<int> menyala) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Wrap(
      textDirection: TextDirection.rtl,
      alignment: WrapAlignment.center,
      spacing: 2,
      runSpacing: 8,
      children: [
        for (final (i, k) in widget.ayat.kata.indexed)
          _Kata(
            k.teks,
            huruf: _huruf,
            dikenal: menyala.contains(i),
            dipilih: i == _dipilih,
            ketuk: () => setState(() => _dipilih = i),
          ),
      ],
    ),
  );

  Widget _panel(Set<int> menyala) {
    final AyatMenyala(:kata, :nomor, :arti) = widget.ayat;
    final putih = Huruf.isi.copyWith(color: Warna.latar);
    if (_dipilih case final i?) {
      final KataMenyala(:teks, :isi, :dari) = kata[i];
      final dikenal = menyala.contains(i);
      return DefaultTextStyle.merge(
        textAlign: TextAlign.center,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TeksArab(
              [PotonganArab(teks)],
              ukuran: 34,
              tinggi: 1.7,
              warna: dikenal ? Warna.kuning : Warna.latar,
              huruf: _huruf,
            ),
            Kalimat(
              [
                (
                  teks: dikenal ? isi : 'Kata ini belum dipelajari.',
                  istilah: null,
                ),
              ],
              gaya: Huruf.tombol.copyWith(color: Warna.latar),
              tautkan: dikenal,
            ),
            const SizedBox(height: 4),
            Kalimat([
              (
                teks: dikenal
                    ? 'Dari pelajaran “${dari.judul}”'
                    : 'Dipelajari di Tahap ${dari.tahap}: ${dari.namaTahap}',
                istilah: null,
              ),
            ], gaya: Huruf.kecil.copyWith(color: Warna.terangRedup)),
          ],
        ),
      );
    }
    if (_artiDibuka) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Arti ayat $nomor',
              style: Huruf.tombol.copyWith(color: Warna.kuning),
            ),
          ),
          const SizedBox(height: 4),
          Text(arti, style: Huruf.keterangan.copyWith(color: Warna.latar)),
        ],
      );
    }
    return Text(
      'Baca pelan-pelan. Ketuk kata untuk mengingat yang sudah dipelajari.',
      textAlign: TextAlign.center,
      style: putih,
    );
  }
}

class _Kata extends StatelessWidget {
  const _Kata(
    this.teks, {
    required this.huruf,
    required this.dikenal,
    required this.dipilih,
    required this.ketuk,
  });

  final String teks;
  final HurufArab? huruf;
  final bool dikenal;
  final bool dipilih;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    final (latar, warna) = switch ((dipilih, dikenal)) {
      (true, true) => (Warna.kuning, Warna.ungu),
      (true, false) => (Warna.unguSedang, Warna.latar),
      (false, true) => (Colors.transparent, Warna.kuning),
      (false, false) => (Colors.transparent, Warna.garisPudar),
    };
    return Semantics(
      button: true,
      selected: dipilih,
      child: Material(
        color: latar,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ketuk,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.fromLTRB(9, 0, 9, 4),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: TeksArab(
                [PotonganArab(teks)],
                ukuran: 36,
                tinggi: 1.6,
                warna: warna,
                huruf: huruf,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

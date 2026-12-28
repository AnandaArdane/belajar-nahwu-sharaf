import 'package:material_ui/material_ui.dart';

import '../data/pelajaran.dart';
import '../data/posisi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kalimat.dart';
import '../komponen/kepala_ungu.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';

/// Halaman pertama satu pelajaran: hanya judulnya, besar, dan tombol masuk.
class LayarJudul extends StatelessWidget {
  const LayarJudul(
    this.pelajaran, {
    super.key,
    required this.posisi,
    required this.keluar,
    required this.masuk,
  });

  final Pelajaran pelajaran;
  final Posisi posisi;
  final VoidCallback keluar;

  /// Membuka penjelasan singkatnya.
  final VoidCallback masuk;

  @override
  Widget build(BuildContext context) {
    final warna = _Warna.untuk(pelajaran.warna);
    return AnnotatedRegion(
      value: warna.gelap ? gayaBarUngu : gayaBarTerang,
      child: Scaffold(
        backgroundColor: warna.latar,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 18, 20, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TombolSilang(
                      nama: 'Keluar dari pelajaran',
                      ketuk: keluar,
                      warna: warna.silang,
                    ),
                    Text(
                      '${posisi.ke} dari ${posisi.setahap.length}',
                      semanticsLabel:
                          'Pelajaran ${posisi.ke} dari ${posisi.setahap.length}',
                      style: Huruf.kecil.copyWith(color: warna.tulisan),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        // Di desain 40. Flutter membulatkan tinggi baris ke atas.
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 43),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Tahap ${posisi.tahap}: ${posisi.namaTahap}',
                              style: Huruf.keterangan.copyWith(
                                color: warna.tulisan,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _Judul(pelajaran.judul, warna: warna.tulisan),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Tombol('Masuk', gaya: warna.tombol, ketuk: masuk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Judul yang mengecil kalau kata terpanjangnya tidak muat di satu baris,
/// supaya tidak ada kata yang terpotong di tengah.
class _Judul extends StatelessWidget {
  const _Judul(this.teks, {required this.warna});

  final String teks;
  final Color warna;

  /// Judul sampai sepanjang ini memakai huruf yang lebih besar.
  static const _pendek = 18;

  @override
  Widget build(BuildContext context) {
    final dasar = tanpaHarakat(teks).length <= _pendek
        ? Huruf.judulBesar.copyWith(color: warna)
        : Huruf.judulBesar.copyWith(
            fontSize: 46,
            height: 53 / 46,
            color: warna,
          );
    // Sliver di luarnya mengukur tinggi isinya, jadi di sini tidak bisa memakai
    // LayoutBuilder. Lebarnya dihitung dari layar.
    final lebar =
        MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(context).horizontal -
        40;
    final ukur = TextPainter(
      text: TextSpan(text: teks, style: dasar),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final terpanjang = ukur.minIntrinsicWidth;
    ukur.dispose();
    return Semantics(
      header: true,
      child: Kalimat(
        [(teks: teks, istilah: null)],
        gaya: terpanjang <= lebar
            ? dasar
            : dasar.copyWith(
                fontSize: dasar.fontSize! * lebar / terpanjang * 0.98,
              ),
      ),
    );
  }
}

/// Warna halaman judul menurut jenis kata pelajarannya. Pelajaran yang belum
/// membahas satu jenis kata memakai kuning, supaya berbeda dari warna aplikasi.
class _Warna {
  const _Warna.gelap(this.latar)
    : gelap = true,
      tulisan = Warna.latar,
      silang = Warna.latar,
      tombol = GayaTombol.maju;

  const _Warna.terang(this.latar)
    : gelap = false,
      tulisan = Warna.tinta,
      silang = Warna.ungu,
      tombol = GayaTombol.utama;

  factory _Warna.untuk(JenisKartu jenis) => switch (jenis) {
    JenisKartu.netral => const _Warna.terang(Warna.kuning),
    _ when jenis.terang => _Warna.terang(jenis.latar),
    _ => _Warna.gelap(jenis.latar),
  };

  final Color latar;
  final bool gelap;
  final Color tulisan;
  final Color silang;
  final GayaTombol tombol;
}

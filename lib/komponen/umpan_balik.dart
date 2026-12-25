import 'package:material_ui/material_ui.dart';

import '../data/pelajaran.dart';
import '../data/tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'ikon.dart';
import 'kalimat.dart';
import 'lembar_tandai.dart';

/// Petunjuk sebelum soal dijawab, lalu penjelasan setelahnya.
class UmpanBalik extends StatelessWidget {
  const UmpanBalik({
    super.key,
    required this.judul,
    required this.isi,
    this.tandai,
  }) : kalimat = null;

  /// Penjelasan yang istilahnya bisa diketuk.
  const UmpanBalik.berIstilah({
    super.key,
    required this.judul,
    required List<PotonganKalimat> this.kalimat,
    this.tandai,
  }) : isi = '';

  final String judul;
  final String isi;
  final List<PotonganKalimat>? kalimat;

  /// Menandai soal yang meragukan. Tombolnya hanya ada kalau ini diisi.
  final SoalDitandai? tandai;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
          child: Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: tandai == null ? 0 : 106),
                  child: Text(judul, style: Huruf.judulKecil),
                ),
                const SizedBox(height: 4),
                Kalimat(
                  kalimat ?? [(teks: isi, istilah: null)],
                  gaya: Huruf.isi,
                  jarakTooltip: 6,
                ),
              ],
            ),
          ),
        ),
        if (tandai case final soal?)
          // Lebih tinggi dari judulnya supaya mudah diketuk.
          Positioned(top: 10, right: 0, child: TombolTandai(soal)),
      ],
    );
  }
}

/// Membuka lembar tandai. Tulisannya "Ditandai" kalau soalnya sudah di daftar.
class TombolTandai extends StatelessWidget {
  const TombolTandai(this.soal, {super.key, this.jarakKanan = 22});

  final SoalDitandai soal;

  /// Bagian yang bisa diketuk di kanan tulisannya.
  final double jarakKanan;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => bukaLembarTandai(context, soal),
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, 0, jarakKanan, 0),
            child: SizedBox(
              height: 45,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  const Ikon(
                    GambarIkon.bendera,
                    ukuran: 18,
                    tebal: 2,
                    warna: Warna.tinta,
                  ),
                  ListenableBuilder(
                    listenable: soal.daftar,
                    builder: (context, _) => Text(
                      soal.alasan == null ? 'Tandai' : 'Ditandai',
                      style: Huruf.kecil,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

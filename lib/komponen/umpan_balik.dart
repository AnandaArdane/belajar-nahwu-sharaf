import 'package:material_ui/material_ui.dart';

import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'ikon.dart';
import 'kalimat.dart';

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
  final VoidCallback? tandai;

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
                  padding: EdgeInsets.only(right: tandai == null ? 0 : 84),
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
        if (tandai case final ketuk?)
          // Lebih tinggi dari judulnya supaya mudah diketuk.
          Positioned(top: 10, right: 0, child: TombolTandai(ketuk: ketuk)),
      ],
    );
  }
}

class TombolTandai extends StatelessWidget {
  const TombolTandai({super.key, required this.ketuk, this.jarakKanan = 22});

  final VoidCallback ketuk;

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
          onTap: ketuk,
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, 0, jarakKanan, 0),
            child: const SizedBox(
              height: 45,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Ikon(
                    GambarIkon.bendera,
                    ukuran: 18,
                    tebal: 2,
                    warna: Warna.tinta,
                  ),
                  Text('Tandai', style: Huruf.kecil),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

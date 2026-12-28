import 'package:material_ui/material_ui.dart';

import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../komponen/ikon.dart';
import '../komponen/kalimat.dart';
import '../komponen/kartu_visual.dart';
import '../komponen/kepala_pelajaran.dart';
import '../komponen/tombol.dart';

/// Penjelasan satu pelajaran, langkah demi langkah, sebelum cek paham.
class LayarPenjelasan extends StatefulWidget {
  const LayarPenjelasan(
    this.pelajaran, {
    super.key,
    required this.bagian,
    required this.keluar,
    required this.cek,
  });

  final Pelajaran pelajaran;
  final LetakBagian bagian;
  final VoidCallback keluar;

  /// Membuka cek paham, dari langkah terakhir atau dari "Langsung cek".
  final VoidCallback cek;

  @override
  State<LayarPenjelasan> createState() => _LayarPenjelasanState();
}

class _LayarPenjelasanState extends State<LayarPenjelasan> {
  int _ke = 0;

  void _buka(int ke) => setState(() => _ke = ke);

  @override
  Widget build(BuildContext context) {
    final Pelajaran(:langkah, :warna) = widget.pelajaran;
    final Langkah(:judul, :isi, :visual) = langkah[_ke];
    final terakhir = _ke == langkah.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KepalaPelajaran(
              materi: widget.pelajaran.pendek,
              bagian: widget.bagian,
              keluar: widget.keluar,
              pintasan: 'Langsung cek',
              ketukPintasan: widget.cek,
            ),
            Expanded(
              child: SingleChildScrollView(
                // Setiap langkah mulai dari atas lagi.
                key: ValueKey(_ke),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(judul, style: Huruf.judulLayar),
                    ),
                    const SizedBox(height: 14),
                    KartuVisual(
                      visual,
                      jenis: warna,
                      langkah: _ke,
                      jumlahLangkah: langkah.length,
                    ),
                    Padding(
                      // Di desain 18. Flutter membulatkan tinggi baris 24,65
                      // menjadi 25, jadi barisnya dimulai 1 lebih atas.
                      padding: const EdgeInsets.fromLTRB(2, 17, 2, 0),
                      child: Semantics(liveRegion: true, child: Kalimat(isi)),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                spacing: 10,
                children: [
                  if (_ke > 0)
                    TombolIkon(
                      GambarIkon.panahKiri,
                      nama: 'Penjelasan sebelumnya',
                      ketuk: () => _buka(_ke - 1),
                    ),
                  Expanded(
                    child: terakhir
                        ? Tombol(
                            'Saya paham, cek sekarang',
                            gaya: GayaTombol.maju,
                            ketuk: widget.cek,
                          )
                        : Tombol('Lanjut', ketuk: () => _buka(_ke + 1)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

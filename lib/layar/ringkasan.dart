import 'package:material_ui/material_ui.dart';

import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/dua_kolom.dart';
import '../komponen/kalimat.dart';
import '../komponen/kartu.dart';
import '../komponen/kartu_visual.dart';
import '../komponen/kepala_pelajaran.dart';
import '../komponen/label_baru.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';

/// Isi sesi dalam satu layar, setelah semua cek pahamnya lulus.
class LayarRingkasan extends StatelessWidget {
  const LayarRingkasan(
    this.ringkasan, {
    super.key,
    required this.materi,
    required this.warna,
    required this.bagian,
    required this.keluar,
    required this.bacaLagi,
    required this.namaLanjut,
    required this.lanjut,
  });

  final Ringkasan ringkasan;

  /// Lihat [Sesi.materi].
  final String materi;

  /// Warna kartunya, sama dengan pelajarannya.
  final JenisKartu warna;
  final LetakBagian bagian;
  final VoidCallback keluar;

  /// Kembali ke penjelasan pertama.
  final VoidCallback bacaLagi;

  /// Tulisan tombol di bawah, misalnya "Mulai latihan".
  final String namaLanjut;
  final VoidCallback lanjut;

  @override
  Widget build(BuildContext context) {
    final Ringkasan(:judul, :baris, :isi, :selain, :nanti) = ringkasan;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KepalaPelajaran(
              materi: materi,
              bagian: bagian,
              keluar: keluar,
              pintasan: 'Baca lagi',
              ketukPintasan: bacaLagi,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(judul, style: Huruf.judulLayar),
                    ),
                    const SizedBox(height: 14),
                    KartuKata(
                      jenis: warna,
                      jarak: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DuaKolom([
                            for (final b in baris) _Tanda(b, jenis: warna),
                          ]),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
                            child: Kalimat(isi, gaya: Huruf.isi),
                          ),
                        ],
                      ),
                    ),
                    if (selain != null) ...[
                      const SizedBox(height: 16),
                      _Selain(selain),
                    ],
                    if (nanti.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(2, 16, 2, 0),
                        child: Kalimat(nanti, gaya: Huruf.isi, jarakTooltip: 6),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Tombol(namaLanjut, gaya: GayaTombol.maju, ketuk: lanjut),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tanda extends StatelessWidget {
  const _Tanda(this.baris, {required this.jenis});

  final BarisRingkasan baris;
  final JenisKartu jenis;

  @override
  Widget build(BuildContext context) {
    final baru = baris.kata.baru;
    return DenganLabelBaru(
      baru: baru,
      jenis: jenis,
      tepi: 8,
      child: PanelKartu(
        jenis: jenis,
        // Yang berlabel lebih rapat, supaya labelnya tidak menyentuh harakat.
        tinggi: baru ? 156 : 150,
        jarak: EdgeInsets.fromLTRB(
          6,
          baru ? MediaQuery.textScalerOf(context).scale(18) + 6 : 0,
          6,
          0,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            KataKartu(
              baris.kata,
              jenis: jenis,
              ukuran: 44,
              tinggi: baru ? 1.5 : 1.75,
            ),
            Text(
              baris.teks,
              textAlign: TextAlign.center,
              style: Huruf.keterangan.copyWith(
                fontWeight: FontWeight.w600,
                height: baru ? 1.3 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Selain extends StatelessWidget {
  const _Selain(this.baris);

  final BarisRingkasan baris;

  @override
  Widget build(BuildContext context) {
    return KartuKeterangan(
      lengkung: 20,
      jarak: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        spacing: 14,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: TeksArab(
                [PotonganArab(baris.kata.teks)],
                ukuran: 34,
                tinggi: 1.75,
              ),
            ),
          ),
          Expanded(child: Text(baris.teks, style: Huruf.isi)),
        ],
      ),
    );
  }
}

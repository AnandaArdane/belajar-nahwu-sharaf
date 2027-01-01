import 'package:material_ui/material_ui.dart';

import '../data/kemajuan.dart';
import '../data/pelajaran.dart';
import '../data/posisi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kalimat.dart';
import '../komponen/kartu.dart';
import '../komponen/kartu_visual.dart';
import '../komponen/kotak_tanda.dart';
import '../komponen/tombol.dart';

/// Penjelasan singkat setelah halaman judul: gambaran materinya, satu contoh
/// kata, dan yang akan dipelajari.
class LayarPengantar extends StatelessWidget {
  const LayarPengantar(
    this.pelajaran, {
    super.key,
    required this.posisi,
    required this.kemajuan,
    required this.keluar,
    required this.mulai,
  });

  final Pelajaran pelajaran;
  final Posisi posisi;
  final Kemajuan kemajuan;
  final VoidCallback keluar;

  /// Membuka penjelasan pertama.
  final VoidCallback mulai;

  @override
  Widget build(BuildContext context) {
    final Pelajaran(:judul, :gambaran, :poin, :warna) = pelajaran;
    final bekal = posisi.sebelum == null
        ? (label: 'Ini pelajaran pertama', isi: 'Cukup bisa membaca al-Quran')
        : switch (posisi.sudahDipelajari(kemajuan)) {
            final judul? => (label: 'Sudah dipelajari', isi: judul),
            null => null,
          };
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Kepala(posisi, kemajuan: kemajuan, keluar: keluar),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Tahap ${posisi.tahap}: ${posisi.namaTahap}',
                      style: _redup,
                    ),
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: _polos(
                        judul,
                        Huruf.judulLayar.copyWith(fontSize: 28),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _polos(gambaran, Huruf.isi.copyWith(height: 1.5)),
                    const SizedBox(height: 14),
                    Muncul(child: _Contoh(pelajaran.kata, jenis: warna)),
                    // Di desain 16. Flutter membulatkan tinggi baris ke atas.
                    const SizedBox(height: 15),
                    Semantics(
                      header: true,
                      child: const Text(
                        'Yang akan kamu pelajari',
                        style: Huruf.tombol,
                      ),
                    ),
                    const SizedBox(height: 2),
                    for (final (i, teks) in poin.indexed)
                      _Poin(
                        i + 1,
                        teks,
                        warna: warna.terang ? warna.tanda : warna.latar,
                      ),
                    if (bekal != null) ...[
                      const SizedBox(height: 14),
                      _Bekal(bekal.label, isi: bekal.isi),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Tombol('Mulai belajar', ketuk: mulai),
            ),
          ],
        ),
      ),
    );
  }
}

final _redup = Huruf.kecil.copyWith(color: Warna.tintaRedup);

/// Keluar, dan satu ruas untuk setiap pelajaran di tahap ini.
class _Kepala extends StatelessWidget {
  const _Kepala(this.posisi, {required this.kemajuan, required this.keluar});

  final Posisi posisi;
  final Kemajuan kemajuan;
  final VoidCallback keluar;

  @override
  Widget build(BuildContext context) {
    final Posisi(:id, :ke, :setahap) = posisi;
    // Baris ini tidak bisa dilipat, jadi pembesaran hurufnya dibatasi.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 18, 20, 6),
        child: Row(
          spacing: 10,
          children: [
            TombolSilang(nama: 'Keluar dari pelajaran', ketuk: keluar),
            Expanded(
              child: Row(
                spacing: 4,
                children: [
                  for (final p in setahap)
                    Expanded(
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: p == id
                              ? Warna.ungu
                              : kemajuan.sudahLulus(p)
                              ? Warna.kuning
                              : Warna.pudar,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              '$ke dari ${setahap.length}',
              semanticsLabel: 'Pelajaran $ke dari ${setahap.length}',
              style: _redup,
            ),
          ],
        ),
      ),
    );
  }
}

/// Kata pertama yang dibahas, dengan arti atau letak ayatnya.
class _Contoh extends StatelessWidget {
  const _Contoh(this.kata, {required this.jenis});

  final KataArab kata;
  final JenisKartu jenis;

  @override
  Widget build(BuildContext context) {
    final isi = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KataKartu(
          kata,
          jenis: jenis,
          ukuran: 58,
          tinggi: 1.6,
          barisReadex: true,
        ),
        Text(
          kata.arti ?? '${kata.surah} ayat ${kata.ayat}',
          textAlign: TextAlign.center,
        ),
      ],
    );
    return KartuKata(
      jenis: jenis,
      lengkung: 24,
      child: Container(
        constraints: const BoxConstraints(minHeight: 148),
        // Di desain tepat di tengah. Flutter membulatkan tinggi baris ke atas.
        padding: jenis.terang
            ? const EdgeInsets.all(12)
            : const EdgeInsets.fromLTRB(14, 4, 14, 6),
        alignment: Alignment.center,
        // Di kartu terang, bagian yang ditandai hanya terbaca di atas panel.
        child: jenis.terang
            ? PanelKartu(
                jenis: jenis,
                tinggi: 124,
                jarak: const EdgeInsets.fromLTRB(14, 4, 14, 6),
                child: Center(heightFactor: 1, child: isi),
              )
            : isi,
      ),
    );
  }
}

class _Poin extends StatelessWidget {
  const _Poin(this.nomor, this.teks, {required this.warna});

  final int nomor;
  final String teks;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 42),
      alignment: Alignment.centerLeft,
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: warna, width: 2),
            ),
            child: Text(
              '$nomor',
              // Lingkarannya tetap, jadi angkanya tidak ikut diperbesar.
              textScaler: TextScaler.noScaling,
              style: Huruf.kecil.copyWith(
                fontWeight: FontWeight.w700,
                color: warna,
              ),
            ),
          ),
          Expanded(child: _polos(teks, Huruf.isi)),
        ],
      ),
    );
  }
}

/// Yang sudah dimiliki sebelum pelajaran ini.
class _Bekal extends StatelessWidget {
  const _Bekal(this.label, {required this.isi});

  final String label;
  final String isi;

  @override
  Widget build(BuildContext context) {
    return KartuKeterangan(
      lengkung: 16,
      jarak: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        spacing: 12,
        children: [
          const KotakTanda.selesai(ukuran: 30),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  style: Huruf.label.copyWith(
                    height: 1.3,
                    fontWeight: FontWeight.w400,
                    color: Warna.tintaRedup,
                  ),
                ),
                _polos(
                  isi,
                  Huruf.keterangan.copyWith(
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kalimat dari data yang tidak berisi istilah untuk diketuk.
Widget _polos(String teks, TextStyle gaya) =>
    Kalimat([(teks: teks, istilah: null)], gaya: gaya);

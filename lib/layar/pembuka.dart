import 'package:material_ui/material_ui.dart';

import '../data/kemajuan.dart';
import '../data/pelajaran.dart';
import '../data/posisi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/ikon.dart';
import '../komponen/kalimat.dart';
import '../komponen/kartu.dart';
import '../komponen/kartu_visual.dart';
import '../komponen/kotak_tanda.dart';
import '../komponen/tombol.dart';

/// Halaman awal satu pelajaran: letaknya di tahap, bekal dari pelajaran
/// sebelumnya, dan tujuannya.
class LayarPembuka extends StatelessWidget {
  const LayarPembuka(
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
    final sudah = posisi.sudahDipelajari(kemajuan);
    final (judul, isi) = posisi.sebelum == null
        ? (
            'Mulai dari sini',
            'Cukup bisa membaca al-Quran. Belum ada yang terlewat.',
          )
        : (
            'Kamu sampai di sini',
            sudah == null ? null : 'Bekal untuk pelajaran ini sudah lengkap.',
          );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Kepala(posisi, kemajuan: kemajuan, keluar: keluar),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Tahap ${posisi.tahap}: ${posisi.namaTahap}',
                      style: _redup,
                    ),
                    Semantics(
                      header: true,
                      child: Text(judul, style: Huruf.judulLayar),
                    ),
                    if (isi != null) ...[
                      const SizedBox(height: 6),
                      Text(isi, style: Huruf.isi),
                    ],
                    // Di desain 18. Flutter membulatkan tinggi baris di atasnya ke
                    // bawah.
                    const SizedBox(height: 19),
                    if (sudah != null)
                      _Titik(
                        tanda: const KotakTanda.selesai(),
                        child: _Tetangga(
                          'Sudah dipelajari',
                          judul: sudah.judul,
                          inti: sudah.inti,
                        ),
                      ),
                    _Titik(
                      tanda: const _TandaSekarang(),
                      garis: posisi.sesudah != null,
                      child: Muncul(child: _Sekarang(pelajaran)),
                    ),
                    if (posisi.sesudah case final sesudah?)
                      _Titik(
                        tanda: const KotakTanda(
                          tepi: BorderSide(color: Warna.garisPudar, width: 2),
                          child: Ikon(
                            GambarIkon.gembok,
                            ukuran: 18,
                            warna: Warna.tintaRedup,
                          ),
                        ),
                        garis: false,
                        child: _Tetangga('Berikutnya', judul: sesudah),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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

/// Satu perhentian: [tanda] di kiri, dan [garis] ke perhentian berikutnya.
class _Titik extends StatelessWidget {
  const _Titik({required this.tanda, this.garis = true, required this.child});

  final Widget tanda;
  final bool garis;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 34),
          padding: EdgeInsets.only(left: 48, bottom: garis ? 18 : 0),
          child: child,
        ),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: 34,
          child: Column(
            children: [
              tanda,
              if (garis)
                Expanded(
                  child: Container(
                    width: 4,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: Warna.pudar,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TandaSekarang extends StatelessWidget {
  const _TandaSekarang();

  @override
  Widget build(BuildContext context) {
    return const KotakTanda(
      latar: Warna.ungu,
      child: DecoratedBox(
        decoration: BoxDecoration(color: Warna.kuning, shape: BoxShape.circle),
        child: SizedBox.square(dimension: 12),
      ),
    );
  }
}

/// Pelajaran sebelum atau sesudahnya.
class _Tetangga extends StatelessWidget {
  const _Tetangga(this.label, {required this.judul, this.inti});

  final String label;
  final String judul;
  final String? inti;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: _redup),
        _polos(judul, Huruf.tombol.copyWith(height: 1.3)),
        if (inti case final inti?) ...[
          const SizedBox(height: 2),
          _polos(
            inti,
            Huruf.keterangan.copyWith(height: 1.4, color: Warna.tintaRedup),
          ),
        ],
      ],
    );
  }
}

class _Sekarang extends StatelessWidget {
  const _Sekarang(this.pelajaran);

  final Pelajaran pelajaran;

  @override
  Widget build(BuildContext context) {
    final Pelajaran(:warna, :kata, :judul, :tujuan) = pelajaran;
    final tulisan = Center(child: KataKartu(kata, jenis: warna, ukuran: 64));
    return KartuKata(
      jenis: warna,
      lengkung: 24,
      jarak: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Sekarang'),
          // Di kartu terang, bagian yang ditandai hanya terbaca di atas panel.
          if (warna.terang)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: PanelKartu(jenis: warna, child: tulisan),
            )
          else
            tulisan,
          const SizedBox(height: 4),
          _polos(judul, Huruf.judulBagian.copyWith(color: warna.tulisan)),
          // Di desain 4, sisanya pembulatan tinggi baris seperti di atas.
          const SizedBox(height: 5),
          _polos(tujuan, Huruf.isi.copyWith(height: 1.4, color: warna.tulisan)),
        ],
      ),
    );
  }
}

/// Kalimat dari data yang tidak berisi istilah untuk diketuk.
Widget _polos(String teks, TextStyle gaya) =>
    Kalimat([(teks: teks, istilah: null)], gaya: gaya);

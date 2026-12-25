import 'package:material_ui/material_ui.dart';

import '../data/kemajuan.dart';
import '../data/sesi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/tombol.dart';
import 'sesi.dart';

/// Baru bagian "Sesi hari ini" dari papan Beranda. Bagian lainnya, termasuk
/// Ulang dan Ayat, dikerjakan di task B7.
class LayarBeranda extends StatelessWidget {
  const LayarBeranda(this.sesi, {super.key, required this.kemajuan});

  /// Semua sesi, menurut urutan kurikulum.
  final List<Sesi> sesi;
  final Kemajuan kemajuan;

  void _buka(BuildContext context, Sesi sesi) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (context) => LayarSesi(
        sesi,
        kemajuan: kemajuan,
        keluar: () => Navigator.pop(context),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ListenableBuilder(
            listenable: kemajuan,
            builder: (context, _) {
              // Kalau semuanya sudah selesai, sesi terakhir bisa diulang.
              final sekarang = sesi.firstWhere(
                (s) => !s.sudahSelesai(kemajuan),
                orElse: () => sesi.last,
              );
              final lulus = sekarang.sudahLulus(kemajuan);
              final selesai = sekarang.sudahSelesai(kemajuan);
              final mulai = sekarang.pelajaran.any(
                (p) => kemajuan.sudahLulus(p.id),
              );
              return SesiHariIni(
                keterangan: selesai ? 'Selesai' : null,
                bagian: [
                  (
                    nama: 'Belajar',
                    isi:
                        sekarang.ringkasan?.judul ??
                        sekarang.pelajaran.first.judul,
                    menyala: true,
                  ),
                  if (sekarang.latihan case final latihan
                      when latihan.isNotEmpty)
                    (
                      nama: 'Latihan',
                      isi: '${latihan.length} jenis',
                      menyala: lulus,
                    ),
                ],
                tombol: selesai
                    ? 'Ulangi sesi'
                    : mulai
                    ? 'Lanjutkan sesi'
                    : 'Mulai sesi',
                ketuk: () => _buka(context, sekarang),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Bagian sesi. [menyala] kalau sudah sampai di sana.
typedef BagianSesi = ({String nama, String isi, bool menyala});

/// Isi sesi berikutnya dan tombol untuk memulainya.
class SesiHariIni extends StatelessWidget {
  const SesiHariIni({
    super.key,
    this.keterangan,
    required this.bagian,
    required this.tombol,
    required this.ketuk,
  });

  /// Tulisan kecil di kanan judul.
  final String? keterangan;
  final List<BagianSesi> bagian;
  final String tombol;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    final keterangan = this.keterangan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 12,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Sesi hari ini',
                  style: Huruf.judulBagian.copyWith(height: 1.45),
                ),
              ),
            ),
            if (keterangan != null)
              Text(
                keterangan,
                style: Huruf.kecil.copyWith(color: Warna.tintaRedup),
              ),
          ],
        ),
        // Di desain 14. Flutter membulatkan tinggi baris 30,45 menjadi 31.
        const SizedBox(height: 13),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [for (final b in bagian) Expanded(child: _Bagian(b))],
        ),
        const SizedBox(height: 16),
        Tombol(tombol, panah: true, ketuk: ketuk),
      ],
    );
  }
}

class _Bagian extends StatelessWidget {
  const _Bagian(this.isi);

  final BagianSesi isi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isi.menyala ? Warna.kuning : Warna.pudar,
            width: 5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isi.nama,
            style: Huruf.keterangan.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            isi.isi,
            style: Huruf.label.copyWith(
              color: Warna.tintaRedup,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

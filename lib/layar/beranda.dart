import 'package:material_ui/material_ui.dart';

import '../data/jalur.dart';
import '../data/kemajuan.dart';
import '../data/menyala.dart';
import '../data/pemuat.dart';
import '../data/sesi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kepala_ungu.dart';
import '../komponen/pekan_ini.dart';
import '../komponen/teks_menyala.dart';
import '../komponen/tombol.dart';

/// Kata yang sudah menyala, sesi berikutnya, dan hari belajar pekan ini.
class LayarBeranda extends StatelessWidget {
  const LayarBeranda(
    this.isi, {
    super.key,
    required this.kemajuan,
    required this.hariIni,
    required this.buka,
  });

  final Isi isi;
  final Kemajuan kemajuan;
  final DateTime hariIni;
  final ValueChanged<Sesi> buka;

  @override
  Widget build(BuildContext context) {
    final surah = isi.surah.sekarang(kemajuan);
    return TampilanBeranda(
      surah: surah.nama,
      kata: surah.kata,
      menyala: surah.menyala(kemajuan),
      sesi: _sesi(isi.jalur),
      pekan: PekanIni(hariIni: hariIni, belajar: kemajuan.belajarPada),
    );
  }

  SesiHariIni _sesi(Jalur jalur) {
    final sesi = jalur.sekarang(kemajuan);
    final selesai = sesi.sudahSelesai(kemajuan);
    final mulai = sesi.pelajaran.any((p) => kemajuan.sudahLulus(p.id));
    return SesiHariIni(
      keterangan: selesai ? 'Selesai' : 'sekitar ${sesi.menit} menit',
      // Ulang dan Ayat menyusul setelah layarnya ada.
      bagian: [
        if (sesi is Penutup)
          (nama: 'Penutup', isi: sesi.judul, menyala: true)
        else ...[
          (
            nama: 'Belajar',
            isi: sesi.ringkasan?.judul ?? sesi.pelajaran.first.judul,
            menyala: true,
          ),
          if (sesi.latihan case final latihan when latihan.isNotEmpty)
            (
              nama: 'Latihan',
              isi: '${latihan.length} jenis',
              menyala: sesi.sudahLulus(kemajuan),
            ),
        ],
      ],
      tombol: selesai
          ? 'Ulangi sesi'
          : mulai
          ? 'Lanjutkan sesi'
          : 'Mulai sesi',
      ketuk: () => buka(sesi),
    );
  }
}

/// Susunan Beranda. Isinya sudah dihitung.
class TampilanBeranda extends StatelessWidget {
  const TampilanBeranda({
    super.key,
    required this.surah,
    required this.kata,
    required this.menyala,
    required this.sesi,
    required this.pekan,
  });

  /// Nama surahnya.
  final String surah;
  final List<String> kata;

  /// Nomor [kata] yang menyala, mulai dari 0.
  final Set<int> menyala;
  final SesiHariIni sesi;
  final PekanIni pekan;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KepalaUngu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          '${menyala.length} dari ${kata.length} kata\n'
                          'sudah menyala',
                          style: Huruf.judulLayar.copyWith(
                            height: 1.15,
                            color: Warna.latar,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      'Surah\n$surah',
                      textAlign: TextAlign.end,
                      style: Huruf.kecil.copyWith(color: Warna.terangRedup),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TeksMenyala(kata, menyala: menyala),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: sesi,
          ),
          Padding(
            // Di desain 18, ditambah selisih pembulatan tinggi baris di atasnya.
            padding: const EdgeInsets.fromLTRB(20, 19, 20, 12),
            child: pekan,
          ),
        ],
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

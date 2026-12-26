import 'package:material_ui/material_ui.dart';

import '../data/jadwal_ulang.dart';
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
import '../latihan/ulang.dart';

/// Kata yang sudah menyala, sesi berikutnya, dan hari belajar pekan ini.
class LayarBeranda extends StatelessWidget {
  const LayarBeranda(
    this.isi, {
    super.key,
    required this.kemajuan,
    required this.hariIni,
    required this.buka,
    required this.bukaUlang,
    required this.bukaAyat,
  });

  final Isi isi;
  final Kemajuan kemajuan;
  final DateTime hariIni;
  final ValueChanged<Sesi> buka;
  final VoidCallback bukaUlang;
  final ValueChanged<AyatMenyala> bukaAyat;

  @override
  Widget build(BuildContext context) {
    final surah = isi.surah.sekarang(kemajuan);
    return TampilanBeranda(
      surah: surah.nama,
      kata: surah.kata,
      menyala: surah.menyala(kemajuan),
      sesi: _sesi(),
      pekan: PekanIni(
        hariIni: hariIni,
        belajar: kemajuan.belajarPada,
        libur: kemajuan.liburPada,
        gantiLibur: kemajuan.gantiLibur,
      ),
    );
  }

  SesiHariIni _sesi() {
    final jalur = isi.jalur;
    final ulang = isi.ulang;
    final jadwal = ulang.jadwal(kemajuan);
    final tempo = jadwal.jatuhTempo;
    final berikutnya = jalur.sekarang(kemajuan);
    // Ulangan adalah bagian sesi sesudah latihan. Jadi sesi yang selesai hari
    // ini tetap tampil sampai ulangannya selesai juga.
    final sesi = tempo.isEmpty
        ? berikutnya
        : jalur.sesi.lastWhere(_selesaiHariIni, orElse: () => berikutnya);
    final selesai = sesi.sudahSelesai(kemajuan);
    final mengulang = selesai && tempo.isNotEmpty;
    final mulai = sesi.pelajaran.any((p) => kemajuan.sudahLulus(p.id));
    final ayat = isi.surah.ayatUntuk(sesi, kemajuan, jalur.sesi.indexOf(sesi));
    return SesiHariIni(
      keterangan: mengulang
          ? 'sekitar ${BahanUlang.menit(tempo.length)} menit'
          : selesai
          ? 'Selesai'
          : 'sekitar ${sesi.menit} menit',
      bagian: [
        if (sesi is Penutup)
          BagianSesi('Penutup', sesi.judul, menyala: true)
        else ...[
          BagianSesi(
            'Belajar',
            sesi.ringkasan?.judul ?? sesi.pelajaran.first.judul,
            menyala: true,
          ),
          if (sesi.latihan case final latihan when latihan.isNotEmpty)
            BagianSesi(
              'Latihan',
              '${latihan.length} jenis',
              menyala: sesi.sudahLulus(kemajuan),
            ),
        ],
        if (jadwal.bahan.isNotEmpty)
          BagianSesi(
            'Ulang',
            tempo.isEmpty
                ? kapanUlang(jadwal.berikutnya.keys.first)
                : ulang.jumlah(tempo),
            menyala: mengulang,
            ketuk: bukaUlang,
          ),
        if (ayat != null)
          BagianSesi(
            'Ayat',
            '${ayat.surah} ${ayat.nomor}',
            menyala: selesai,
            ketuk: () => bukaAyat(ayat),
          ),
      ],
      tombol: mengulang
          ? 'Mulai ulangan'
          : selesai
          ? 'Ulangi sesi'
          : mulai
          ? 'Lanjutkan sesi'
          : 'Mulai sesi',
      ketuk: mengulang ? bukaUlang : () => buka(sesi),
    );
  }

  bool _selesaiHariIni(Sesi sesi) =>
      switch (kemajuan.pelajaran(sesi.idLatihan).latihan) {
        final waktu? =>
          sesi.sudahSelesai(kemajuan) && tanggal(waktu) == tanggal(hariIni),
        null => false,
      };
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

/// Satu bagian sesi, misalnya "Ulang" berisi "8 kata".
class BagianSesi {
  const BagianSesi(this.nama, this.isi, {required this.menyala, this.ketuk});

  final String nama;
  final String isi;

  /// Sudah sampai di bagian ini.
  final bool menyala;

  /// Membuka bagian ini langsung. Kosong kalau hanya lewat tombol sesinya.
  final VoidCallback? ketuk;
}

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
    final kotak = Container(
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
    final ketuk = isi.ketuk;
    if (ketuk == null) return kotak;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ketuk,
        child: kotak,
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/jadwal_ulang.dart';
import '../data/kemajuan.dart';
import '../data/menyala.dart';
import '../data/pemuat.dart';
import '../data/sesi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/ikon.dart';
import '../komponen/kepala_ungu.dart';
import '../komponen/pekan_ini.dart';
import '../komponen/teks_menyala.dart';
import '../komponen/tombol.dart';
import '../latihan/ulang.dart';
import 'putaran.dart';

/// Kata yang sudah menyala, sesi berikutnya, dan hari belajar pekan ini.
class LayarBeranda extends StatelessWidget {
  const LayarBeranda(
    this.isi, {
    super.key,
    required this.kemajuan,
    required this.hariIni,
    required this.buka,
    required this.bukaUlang,
    required this.latihan,
    required this.bukaAyat,
  });

  final Isi isi;
  final Kemajuan kemajuan;
  final DateTime hariIni;
  final ValueChanged<Sesi> buka;
  final VoidCallback bukaUlang;

  /// Memulai putaran latihan.
  final VoidCallback latihan;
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
    final jadwal = isi.ulang.jadwal(kemajuan);
    final tempo = jadwal.jatuhTempo;
    final sekarang = jalur.sekarang(kemajuan);
    final besok = jalur.besok(kemajuan);
    // Ulangan adalah bagian sesi sesudah latihan. Jadi sesi yang selesai hari
    // ini tetap tampil sampai ulangannya selesai juga, walaupun sesi berikutnya
    // sudah boleh dibuka.
    final sesi = switch (jalur.sebelumSekarang(kemajuan)) {
      final lalu? when besok != null => lalu,
      final lalu? when tempo.isNotEmpty && _selesaiHariIni(lalu) => lalu,
      _ => sekarang,
    };
    final selesai = sesi.sudahSelesai(kemajuan);
    final mengulang = selesai && tempo.isNotEmpty;
    final putaran = kemajuan.putaranHariIni;
    final cukup = selesai && !mengulang && putaran >= putaranCukup;
    final ayat = isi.surah.ayatUntuk(sesi, kemajuan, jalur.sesi.indexOf(sesi));
    return SesiHariIni(
      judul: mengulang
          ? 'Tinggal ulangan'
          : cukup
          ? 'Cukup untuk hari ini'
          : selesai
          ? 'Sesi hari ini selesai'
          : 'Sesi hari ini',
      keterangan: mengulang
          ? isi.ulang.jumlah(tempo)
          : cukup
          ? '$putaran putaran'
          : selesai
          ? null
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
            tempo.isNotEmpty
                ? isi.ulang.jumlah(tempo)
                : selesai && kemajuan.ulanganHariIni
                ? 'Selesai'
                : kapanUlang(jadwal.berikutnya.keys.first),
            menyala: selesai && tempo.isEmpty,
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
          ? 'Latihan lagi'
          : sesi.sudahMulai(kemajuan)
          ? 'Lanjutkan sesi'
          : 'Mulai sesi',
      gaya: cukup ? GayaTombol.garis : GayaTombol.utama,
      ketuk: mengulang
          ? bukaUlang
          : selesai
          ? latihan
          : () => buka(sesi),
      besok: besok?.judul,
    );
  }

  bool _selesaiHariIni(Sesi sesi) =>
      switch (kemajuan.pelajaran(sesi.idLatihan).latihanPertama) {
        final waktu? => tanggal(waktu) == tanggal(hariIni),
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

/// Isi sesi hari ini dan tombol untuk langkah berikutnya.
class SesiHariIni extends StatelessWidget {
  const SesiHariIni({
    super.key,
    this.judul = 'Sesi hari ini',
    this.keterangan,
    required this.bagian,
    required this.tombol,
    this.gaya = GayaTombol.utama,
    required this.ketuk,
    this.besok,
  });

  final String judul;

  /// Tulisan kecil di kanan judul.
  final String? keterangan;
  final List<BagianSesi> bagian;
  final String tombol;
  final GayaTombol gaya;
  final VoidCallback ketuk;

  /// Judul sesi yang terbuka besok. Kosong kalau tidak ada.
  final String? besok;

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
                  judul,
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
        Tombol(tombol, gaya: gaya, panah: true, ketuk: ketuk),
        if (besok case final judul?) ...[
          const SizedBox(height: 10),
          _Besok(judul),
        ],
      ],
    );
  }
}

/// Sesi yang terbuka besok. Hanya pemberitahuan, jadi tidak bisa diketuk.
class _Besok extends StatelessWidget {
  const _Besok(this.judul);

  final String judul;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: const BoxDecoration(
          color: Warna.lembut,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: Row(
          spacing: 10,
          children: [
            const Ikon(GambarIkon.gembok, ukuran: 18, warna: Warna.tintaRedup),
            Expanded(
              child: Text(
                judul,
                style: Huruf.keterangan.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              'Terbuka besok',
              style: Huruf.kecil.copyWith(color: Warna.tintaRedup),
            ),
          ],
        ),
      ),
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

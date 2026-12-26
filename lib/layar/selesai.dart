import 'package:material_ui/material_ui.dart';

import '../data/kemajuan.dart';
import '../data/menyala.dart';
import '../data/sesi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/daftar_ulang.dart';
import '../komponen/kepala_ungu.dart';
import '../komponen/teks_menyala.dart';
import '../komponen/tombol.dart';
import '../latihan/ulang.dart';

/// Hasil satu sesi: kata yang baru menyala dan yang diulang besok.
class LayarSelesai extends StatelessWidget {
  const LayarSelesai({
    super.key,
    required this.surah,
    required this.kata,
    required this.menyala,
    required this.baru,
    this.ulang = const [],
    this.besok = false,
    this.adaUlangan = false,
    required this.selesai,
    required this.lanjut,
  });

  factory LayarSelesai.dari(
    List<SurahMenyala> surah, {
    required BahanUlang ulang,
    required Sesi sesi,
    required Kemajuan kemajuan,
    required bool pertama,
    required bool besok,
    required VoidCallback selesai,
    required VoidCallback latihan,
    required VoidCallback mulaiUlang,
  }) {
    final jadwal = ulang.jadwal(kemajuan);
    final adaUlangan = jadwal.jatuhTempo.isNotEmpty;
    final tampil = pertama
        ? surah.untuk(sesi, kemajuan)
        : surah.sekarang(kemajuan);
    return LayarSelesai(
      surah: tampil.nama,
      kata: tampil.kata,
      menyala: tampil.menyala(kemajuan),
      baru: pertama ? tampil.dari(sesi) : const {},
      ulang: ulang.menurutNama(jadwal.berikutnya[1] ?? const []),
      besok: pertama && besok,
      adaUlangan: adaUlangan,
      selesai: selesai,
      lanjut: adaUlangan ? mulaiUlang : latihan,
    );
  }

  /// Nama surahnya.
  final String surah;
  final List<String> kata;

  /// Nomor [kata] yang menyala, mulai dari 0. [baru] termasuk di dalamnya.
  final Set<int> menyala;
  final Set<int> baru;

  /// Yang diulang besok. Kosong kalau tidak ada.
  final List<BarisUlang> ulang;

  /// Sesi berikutnya terbuka besok.
  final bool besok;

  /// Masih ada ulangan yang jatuh tempo hari ini.
  final bool adaUlangan;
  final VoidCallback selesai;

  /// Membuka ulangan kalau [adaUlangan], atau putaran latihan.
  final VoidCallback lanjut;

  @override
  Widget build(BuildContext context) {
    final (judul, warna) = baru.isEmpty
        ? ('Sesi hari ini', 'selesai')
        : ('${baru.length} kata baru', 'menyala');
    return AnnotatedRegion(
      value: gayaBarUngu,
      child: Scaffold(
        backgroundColor: Warna.ungu,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 45, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text.rich(
                          TextSpan(
                            text: '$judul\n',
                            children: [
                              TextSpan(
                                text: warna,
                                style: const TextStyle(color: Warna.kuning),
                              ),
                            ],
                          ),
                          style: Huruf.judulLayar.copyWith(
                            fontSize: 34,
                            height: 1.1,
                            color: Warna.latar,
                          ),
                        ),
                      ),
                      // Di desain 44, 14, dan 6. Flutter membulatkan tinggi
                      // baris 51,6 menjadi 52, jadi selisihnya dibagi.
                      const SizedBox(height: 12),
                      TeksMenyala(
                        kata,
                        menyala: menyala,
                        baru: baru,
                        tinggi: 2.15,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${menyala.length} dari ${kata.length} kata di $surah',
                        textAlign: TextAlign.center,
                        style: Huruf.isi.copyWith(color: Warna.terangRedup),
                      ),
                      const SizedBox(height: 14),
                      const Spacer(),
                      if (ulang.isNotEmpty)
                        DaftarUlang(
                          'Diulang besok',
                          ulang,
                          tinggi: 54,
                          terbanyak: 5,
                        ),
                      if (besok) ...[
                        const SizedBox(height: 14),
                        Text(
                          'Besok ada pelajaran baru. Hari ini kuatkan dulu '
                          'yang tadi.',
                          style: Huruf.isi.copyWith(color: Warna.latar),
                        ),
                      ],
                      const SizedBox(height: 14),
                      DuaTombol(
                        Tombol(
                          'Selesai',
                          gaya: GayaTombol.garisTerang,
                          ketuk: selesai,
                        ),
                        Tombol(
                          adaUlangan ? 'Mulai ulangan' : 'Latihan lagi',
                          gaya: GayaTombol.maju,
                          ketuk: lanjut,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

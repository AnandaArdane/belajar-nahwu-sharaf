import 'package:material_ui/material_ui.dart';

import '../data/kemajuan.dart';
import '../data/menyala.dart';
import '../data/pelajaran.dart';
import '../data/sesi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kepala_ungu.dart';
import '../komponen/teks_arab.dart';
import '../komponen/teks_menyala.dart';
import '../komponen/tombol.dart';

/// Yang akan diulang, misalnya "Tanda ال" dengan contoh ٱلْبَيْتِ.
typedef BarisUlang = ({String nama, KataArab kata});

/// Hasil satu sesi: kata yang baru menyala dan yang diulang besok.
class LayarSelesai extends StatelessWidget {
  const LayarSelesai({
    super.key,
    required this.surah,
    required this.kata,
    required this.menyala,
    required this.baru,
    this.ulang = const [],
    required this.selesai,
  });

  factory LayarSelesai.dari(
    List<SurahMenyala> surah, {
    required Sesi sesi,
    required Kemajuan kemajuan,
    required bool pertama,
    required VoidCallback selesai,
  }) {
    // Surah yang baru habis menyala tetap ditampilkan di sini, walaupun Beranda
    // sudah pindah ke surah berikutnya.
    final tampil = surah.firstWhere(
      (s) => pertama && s.dari(sesi).isNotEmpty,
      orElse: () => surah.sekarang(kemajuan),
    );
    return LayarSelesai(
      surah: tampil.nama,
      kata: tampil.kata,
      menyala: tampil.menyala(kemajuan),
      baru: pertama ? tampil.dari(sesi) : const {},
      selesai: selesai,
    );
  }

  /// Nama surahnya.
  final String surah;
  final List<String> kata;

  /// Nomor [kata] yang menyala, mulai dari 0. [baru] termasuk di dalamnya.
  final Set<int> menyala;
  final Set<int> baru;

  /// Kosong selama jadwal ulangnya belum ada.
  final List<BarisUlang> ulang;
  final VoidCallback selesai;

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
                      if (ulang.isNotEmpty) _Ulang(ulang),
                      const SizedBox(height: 14),
                      Tombol('Selesai', gaya: GayaTombol.maju, ketuk: selesai),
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

class _Ulang extends StatelessWidget {
  const _Ulang(this.baris);

  final List<BarisUlang> baris;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
      decoration: const BoxDecoration(
        color: Warna.unguSedang,
        borderRadius: BorderRadius.all(Radius.circular(22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Diulang besok',
              style: Huruf.tombol.copyWith(color: Warna.latar),
            ),
          ),
          for (final (i, b) in baris.indexed)
            Container(
              // Garisnya menambah tinggi baris, sama dengan di desain.
              constraints: BoxConstraints(minHeight: i == 0 ? 54 : 55),
              decoration: i == 0
                  ? null
                  : const BoxDecoration(
                      border: Border(top: BorderSide(color: Warna.ungu)),
                    ),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    // Tanpa jarak ini, pembulatan tinggi baris menurunkannya.
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        b.nama,
                        style: Huruf.isi.copyWith(color: Warna.latar),
                      ),
                    ),
                  ),
                  TeksArab(
                    [PotonganArab(b.kata.teks)],
                    ukuran: 22,
                    tinggi: 1,
                    tebal: HurufArab.untuk(b.kata.teks) == HurufArab.readexPro
                        ? FontWeight.w500
                        : FontWeight.w600,
                    warna: Warna.latar,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

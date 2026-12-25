import 'package:material_ui/material_ui.dart';

import '../data/jadwal_ulang.dart';
import '../data/kemajuan.dart';
import '../data/tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/daftar_ulang.dart';
import '../komponen/kepala_ungu.dart';
import '../komponen/tombol.dart';
import '../latihan/ulang.dart';
import 'latihan.dart';

/// Ulangan hari ini: soal yang jatuh tempo, lalu hasilnya.
class LayarUlang extends StatefulWidget {
  const LayarUlang(
    this.bahan, {
    super.key,
    required this.kemajuan,
    required this.tanda,
    required this.keluar,
    required this.belajar,
  });

  final BahanUlang bahan;
  final Kemajuan kemajuan;
  final DaftarTanda tanda;

  /// Kembali ke Beranda, juga sebelum ulangannya selesai.
  final VoidCallback keluar;

  /// Membuka jalur belajar, kalau tidak ada yang diulang.
  final VoidCallback belajar;

  @override
  State<LayarUlang> createState() => _LayarUlangState();
}

class _LayarUlangState extends State<LayarUlang> {
  // Soalnya tetap selama layar ini terbuka, walaupun jadwalnya berubah setiap
  // kali dijawab.
  late final JadwalUlang _jadwal = widget.bahan.jadwal(widget.kemajuan);
  late final List<SoalUlang> _soal = widget.bahan.soal(_jadwal);

  /// Id soal yang pernah keliru. Terisi setelah ulangannya selesai.
  Set<String>? _keliru;

  void _selesai(Set<String> keliru) {
    widget.kemajuan.catatUlanganSelesai();
    setState(() => _keliru = keliru);
  }

  @override
  Widget build(BuildContext context) {
    final LayarUlang(:bahan, :kemajuan, :tanda, :keluar, :belajar) = widget;
    if (_soal.isEmpty) {
      return LayarUlangKosong(
        // Yang masih lama tidak perlu ditulis semua.
        berikutnya: [...bahan.menurutHari(_jadwal.berikutnya).take(3)],
        belajar: belajar,
      );
    }
    if (_keliru case final keliru?) {
      final id = {for (final s in _soal) s.id};
      return LayarUlangSelesai(
        ingat: id.difference(keliru).length,
        jumlah: bahan.jumlah(id),
        berikutnya: bahan.menurutHari({
          for (final MapEntry(:key, :value)
              in bahan.jadwal(kemajuan).berikutnya.entries)
            if (value.where(id.contains).toList() case final ini
                when ini.isNotEmpty)
              key: ini,
        }),
        selesai: keluar,
      );
    }
    return LayarLatihan(
      [LatihanUlang(_soal, jeda: (id) => kemajuan.jedaKalauBenar(_jadwal, id))],
      tandai: Penanda(tanda, const AsalSoal('ulang', 'Ulangan harian')),
      teksAkhir: 'Lihat hasilnya',
      keluar: keluar,
      dijawab: (id, {required benar}) =>
          kemajuan.catatUlang(_jadwal, id, benar: benar),
      selesai: _selesai,
    );
  }
}

/// Hasil ulangan, dan kapan setiap katanya muncul lagi.
class LayarUlangSelesai extends StatelessWidget {
  const LayarUlangSelesai({
    super.key,
    required this.ingat,
    required this.jumlah,
    required this.berikutnya,
    required this.selesai,
  });

  /// Banyaknya yang benar tanpa pernah keliru.
  final int ingat;

  /// Misalnya "8 kata".
  final String jumlah;
  final List<BarisUlang> berikutnya;
  final VoidCallback selesai;

  @override
  Widget build(BuildContext context) => _Halaman(
    judul: '$ingat dari $jumlah',
    kuning: 'masih kamu ingat',
    isi:
        'Yang keliru datang lagi besok. Yang benar datang lagi setelah jeda '
        'yang lebih lama.',
    daftar: DaftarUlang('Muncul lagi', berikutnya),
    tombol: 'Lanjut',
    ketuk: selesai,
  );
}

/// Dibuka saat belum ada yang jatuh tempo.
class LayarUlangKosong extends StatelessWidget {
  const LayarUlangKosong({
    super.key,
    required this.berikutnya,
    required this.belajar,
  });

  final List<BarisUlang> berikutnya;
  final VoidCallback belajar;

  @override
  Widget build(BuildContext context) => _Halaman(
    judul: 'Tidak ada ulangan',
    kuning: 'hari ini',
    isi:
        'Semua kata masih dalam masa jedanya. Kamu bisa langsung belajar hal '
        'baru.',
    daftar: DaftarUlang('Berikutnya', berikutnya),
    tombol: 'Lanjut belajar',
    ketuk: belajar,
  );
}

class _Halaman extends StatelessWidget {
  const _Halaman({
    required this.judul,
    required this.kuning,
    required this.isi,
    required this.daftar,
    required this.tombol,
    required this.ketuk,
  });

  final String judul;

  /// Baris kedua judulnya.
  final String kuning;
  final String isi;
  final Widget daftar;
  final String tombol;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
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
                                text: kuning,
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
                      const SizedBox(height: 14),
                      Text(isi, style: Huruf.isi.copyWith(color: Warna.latar)),
                      // Di desain 20. Flutter membulatkan tinggi baris di atasnya.
                      const SizedBox(height: 19),
                      daftar,
                      const SizedBox(height: 14),
                      const Spacer(),
                      Tombol(tombol, gaya: GayaTombol.maju, ketuk: ketuk),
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

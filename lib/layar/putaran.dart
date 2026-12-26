import 'package:material_ui/material_ui.dart';

import '../data/jalur.dart';
import '../data/kemajuan.dart';
import '../data/tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/daftar_ulang.dart';
import '../komponen/halaman_hasil.dart';
import '../komponen/tombol.dart';
import '../latihan/putaran.dart';
import '../latihan/ulang.dart';
import 'latihan.dart';

/// Banyaknya putaran sehari sampai berhenti menjadi pilihan utama.
const putaranCukup = 3;

/// Putaran latihan sesudah sesi hari ini, lalu hasilnya. Bisa diulang terus.
class LayarPutaran extends StatefulWidget {
  const LayarPutaran(
    this.bahan, {
    super.key,
    required this.jalur,
    required this.ulang,
    required this.kemajuan,
    required this.tanda,
    required this.keluar,
  });

  final BahanPutaran bahan;

  /// Untuk sesi yang terbuka besok.
  final Jalur jalur;

  /// Untuk yang diulang besok.
  final BahanUlang ulang;
  final Kemajuan kemajuan;
  final DaftarTanda tanda;

  /// Kembali ke Beranda, juga sebelum putarannya selesai.
  final VoidCallback keluar;

  @override
  State<LayarPutaran> createState() => _LayarPutaranState();
}

class _LayarPutaranState extends State<LayarPutaran> {
  // Soalnya tetap selama putarannya berjalan, walaupun kemajuannya berubah.
  late LatihanPutaran _latihan = _susun();

  /// Benar tidaknya jawaban pertama setiap soal, menurut id-nya.
  final _langsung = <String, bool>{};

  /// Ada kata yang keliru di dalam soal yang sedang tampil.
  bool _kataKeliru = false;

  /// Id soal dan kata yang pernah keliru. Terisi setelah putarannya selesai.
  Set<String>? _keliru;

  LatihanPutaran _susun() =>
      LatihanPutaran(widget.bahan.susun(widget.kemajuan));

  void _jawab(String id, {required bool benar}) {
    _langsung.putIfAbsent(id, () => benar && !_kataKeliru);
    _kataKeliru = false;
    widget.kemajuan.catatJawabanPutaran(id, benar: benar);
  }

  void _catatKata(String id) {
    _kataKeliru = true;
    widget.kemajuan.catatKataKeliru(id);
  }

  void _selesai(Set<String> keliru) {
    widget.kemajuan.catatPutaranSelesai();
    setState(() => _keliru = keliru);
  }

  void _lagi() => setState(() {
    _latihan = _susun();
    _langsung.clear();
    _kataKeliru = false;
    _keliru = null;
  });

  @override
  Widget build(BuildContext context) {
    final LayarPutaran(:jalur, :ulang, :kemajuan, :tanda, :keluar) = widget;
    final keliru = _keliru;
    if (keliru == null) {
      return LayarLatihan(
        [_latihan],
        key: ObjectKey(_latihan),
        putaran: true,
        diajarkan: (pelajaran) => kemajuan.pelajaran(pelajaran).lulus != null,
        tandai: Penanda(tanda, const AsalSoal('putaran', 'Putaran latihan')),
        teksAkhir: 'Lihat hasilnya',
        keluar: keluar,
        dijawab: _jawab,
        kataKeliru: _catatKata,
        selesai: _selesai,
      );
    }
    final benar = _langsung.values.where((b) => b).length;
    final jumlah = _latihan.soal.length;
    final putaran = kemajuan.putaranHariIni;
    if (putaran < putaranCukup) {
      return LayarPutaranSelesai(
        benar: benar,
        jumlah: jumlah,
        ulang: ulang.menurutNama(keliru),
        lagi: _lagi,
        cukup: keluar,
      );
    }
    final jadwal = ulang.jadwal(kemajuan);
    final besok = [...jadwal.jatuhTempo, ...?jadwal.berikutnya[1]];
    return LayarPutaranCukup(
      putaran: putaran,
      benar: benar,
      jumlah: jumlah,
      pelajaran: jalur.besok(kemajuan)?.judul,
      ulangan: besok.isEmpty ? null : ulang.jumlah(besok),
      lagi: _lagi,
      cukup: keluar,
    );
  }
}

/// Hasil satu putaran.
class LayarPutaranSelesai extends StatelessWidget {
  const LayarPutaranSelesai({
    super.key,
    required this.benar,
    required this.jumlah,
    required this.ulang,
    required this.lagi,
    required this.cukup,
  });

  /// Banyaknya soal yang benar pada jawaban pertama.
  final int benar;
  final int jumlah;

  /// Yang keliru di putaran ini. Kosong kalau tidak ada.
  final List<BarisUlang> ulang;
  final VoidCallback lagi;
  final VoidCallback cukup;

  @override
  Widget build(BuildContext context) => HalamanHasil(
    judul: '$benar dari $jumlah soal',
    kuning: 'langsung benar',
    isi: ulang.isEmpty
        ? 'Tidak ada yang perlu diulang dari putaran ini.'
        : 'Yang keliru sudah kamu betulkan, dan muncul lagi besok.',
    daftar: ulang.isEmpty
        ? null
        : DaftarUlang('Diulang besok', ulang, tinggi: 54, terbanyak: 5),
    tombol: [
      Tombol('Satu putaran lagi', gaya: GayaTombol.maju, ketuk: lagi),
      Tombol(
        'Cukup untuk hari ini',
        gaya: GayaTombol.garisTerang,
        ketuk: cukup,
      ),
    ],
  );
}

/// Hasil putaran ketiga dan sesudahnya. Berhenti menjadi pilihan utama.
class LayarPutaranCukup extends StatelessWidget {
  const LayarPutaranCukup({
    super.key,
    required this.putaran,
    required this.benar,
    required this.jumlah,
    required this.pelajaran,
    required this.ulangan,
    required this.lagi,
    required this.cukup,
  });

  /// Banyaknya putaran yang selesai hari ini.
  final int putaran;

  /// Banyaknya soal yang benar pada jawaban pertama.
  final int benar;
  final int jumlah;

  /// Judul sesi yang terbuka besok. Kosong kalau tidak ada.
  final String? pelajaran;

  /// Misalnya "4 soal". Kosong kalau besok tidak ada ulangan.
  final String? ulangan;
  final VoidCallback lagi;
  final VoidCallback cukup;

  @override
  Widget build(BuildContext context) {
    final besok = [
      if (pelajaran case final judul?) ('Pelajaran baru', judul),
      if (ulangan case final jumlah?) ('Ulangan', jumlah),
    ];
    return HalamanHasil(
      judul: '$putaran putaran selesai,',
      kuning: 'sudah cukup',
      isi:
          'Di putaran ini $benar dari $jumlah soal langsung benar. Kamu boleh '
          'berhenti di sini, atau lanjut kalau masih mau.',
      daftar: besok.isEmpty
          ? null
          : Padding(
              // Tiga baris di atasnya dibulatkan Flutter lebih pendek 1.
              padding: const EdgeInsets.only(top: 1),
              child: _Besok(besok),
            ),
      tombol: [
        Tombol('Cukup untuk hari ini', gaya: GayaTombol.maju, ketuk: cukup),
        Tombol('Satu putaran lagi', gaya: GayaTombol.garisTerang, ketuk: lagi),
      ],
    );
  }
}

class _Besok extends StatelessWidget {
  const _Besok(this.baris);

  final List<(String, String)> baris;

  @override
  Widget build(BuildContext context) {
    return KotakHasil(
      judul: 'Besok',
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (nama, isi)) in baris.indexed)
            Container(
              constraints: BoxConstraints(minHeight: i == 0 ? 54 : 55),
              // Tanpa jarak bawah, pembulatannya menurunkan tulisannya.
              padding: const EdgeInsets.only(bottom: 2),
              decoration: i == 0
                  ? null
                  : const BoxDecoration(
                      border: Border(top: BorderSide(color: Warna.ungu)),
                    ),
              // Kalau tidak cukup sebaris, isinya pindah ke bawah namanya.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runAlignment: WrapAlignment.center,
                spacing: 14,
                children: [
                  Text(nama, style: Huruf.isi.copyWith(color: Warna.latar)),
                  Text(
                    isi,
                    style: Huruf.isi.copyWith(
                      color: Warna.latar,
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

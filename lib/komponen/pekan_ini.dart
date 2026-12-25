import 'package:flutter/widgets.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'kotak_tanda.dart';

const _nama = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Ahd'];

/// Hari belajar dari Senin sampai Ahad.
class PekanIni extends StatelessWidget {
  const PekanIni({super.key, required this.hariIni, required this.belajar});

  final DateTime hariIni;

  /// Apakah pengguna belajar di tanggal itu.
  final bool Function(DateTime hari) belajar;

  /// Jumat. Belum bisa diganti, karena layar pengaturannya belum didesain.
  static const _libur = DateTime.friday;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (i, nama) in _nama.indexed)
              Flexible(
                child: _Hari(nama, i + 1, hariIni: hariIni, belajar: belajar),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Jumat hari liburmu. Runtutan tetap aman.',
          style: Huruf.label.copyWith(
            color: Warna.tintaRedup,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _Hari extends StatelessWidget {
  const _Hari(
    this.nama,
    this.nomor, {
    required this.hariIni,
    required this.belajar,
  });

  final String nama;

  /// 1 untuk Senin, sama dengan [DateTime.weekday].
  final int nomor;
  final DateTime hariIni;
  final bool Function(DateTime hari) belajar;

  @override
  Widget build(BuildContext context) {
    // Bukan ditambah 24 jam, karena panjang hari bisa berubah di sebagian negara.
    final tanggal = DateTime(
      hariIni.year,
      hariIni.month,
      hariIni.day + nomor - hariIni.weekday,
    );
    final sudah = belajar(tanggal);
    final sekarang = nomor == hariIni.weekday;
    final libur = nomor == PekanIni._libur;
    return Semantics(
      container: true,
      label: [
        nama,
        if (sekarang) 'hari ini',
        if (sudah) 'sudah belajar' else if (libur) 'libur',
      ].join(', '),
      excludeSemantics: true,
      child: Column(
        spacing: 4,
        children: [
          if (sudah)
            const KotakTanda.selesai(ukuran: 32)
          else if (sekarang)
            const KotakTanda(
              ukuran: 32,
              tepi: BorderSide(color: Warna.ungu, width: 3),
            )
          else if (libur)
            const KotakTanda(ukuran: 32, putus: true)
          else
            const KotakTanda(ukuran: 32, latar: Warna.lembut),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              nama,
              style: Huruf.label.copyWith(
                color: Warna.tintaRedup,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

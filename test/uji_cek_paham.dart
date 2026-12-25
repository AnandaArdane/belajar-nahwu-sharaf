import 'dart:math';

import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/layar/cek_paham.dart';
import 'package:belajar_nahwu_sharaf/layar/penjelasan.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Penjelasan lalu cek paham untuk semua pelajaran di `data/`, berurutan.
/// Silang kembali ke pelajaran pertama. Kalau aplikasi ditutup lalu dibuka
/// lagi, mulainya dari pelajaran pertama yang belum lulus.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final pemuat = Pemuat(rootBundle);
  runApp(
    AlurUji([
      for (final id in await pemuat.daftarPelajaran())
        await pemuat.pelajaran(id),
    ], await Kemajuan.buka()),
  );
}

/// Hanya untuk mencoba. Alur yang sebenarnya disambungkan di task A7.
class AlurUji extends StatefulWidget {
  const AlurUji(this.semua, this.kemajuan, {super.key});

  final List<Pelajaran> semua;
  final Kemajuan kemajuan;

  @override
  State<AlurUji> createState() => _AlurUjiState();
}

class _AlurUjiState extends State<AlurUji> {
  /// Kalau semuanya sudah lulus, dari awal lagi.
  late int _ke = max(
    0,
    widget.semua.indexWhere((p) => !widget.kemajuan.sudahLulus(p.id)),
  );
  bool _cek = false;

  void _buka(int ke, {bool cek = false}) => setState(() {
    _ke = ke;
    _cek = cek;
  });

  @override
  Widget build(BuildContext context) {
    final semua = widget.semua;
    final terakhir = _ke == semua.length - 1;
    final bagian = (ke: _ke * 2 + (_cek ? 2 : 1), dari: semua.length * 2);
    return MaterialApp(
      theme: temaAplikasi,
      home: _cek
          ? LayarCekPaham(
              semua[_ke],
              key: ValueKey(_ke),
              bagian: bagian,
              keluar: () => _buka(0),
              bacaLagi: () => _buka(_ke),
              namaLanjut: terakhir ? 'Ulangi dari awal' : 'Lanjut',
              lulus: () => widget.kemajuan.catatLulus(semua[_ke].id),
              lanjut: () => _buka(terakhir ? 0 : _ke + 1),
            )
          : LayarPenjelasan(
              semua[_ke],
              key: ValueKey(_ke),
              bagian: bagian,
              keluar: () => _buka(0),
              cek: () => _buka(_ke, cek: true),
            ),
    );
  }
}

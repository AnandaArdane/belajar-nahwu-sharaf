import 'dart:convert';

import 'package:belajar_nahwu_sharaf/data/ketuk_tanda.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'contoh_ketuk_tanda.dart';

/// Membuka latihan ketuk di pelajaran 2.3. Setelah kata terakhir, mulai lagi.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final materi = await Pemuat(rootBundle).materi;
  final pelajaran = jsonDecode(
    await rootBundle.loadString('data/pelajaran/2.3.json'),
  );
  final latihan = (pelajaran['latihan'] as List).firstWhere(
    (l) => l['jenis'] == 'ketuk-tanda',
  );
  runApp(
    MaterialApp(
      theme: temaAplikasi,
      home: ContohKetukTanda(
        LatihanKetukTanda.baca(latihan, materi, pelajaran: '2.3'),
      ),
    ),
  );
}

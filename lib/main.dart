import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/kemajuan.dart';
import 'data/pemuat.dart';
import 'gaya/tema.dart';
import 'komponen/kepala_ungu.dart';
import 'layar/utama.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(BelajarApp(await Pemuat(rootBundle).isi(), await Kemajuan.buka()));
}

class BelajarApp extends StatelessWidget {
  const BelajarApp(
    this.isi,
    this.kemajuan, {
    super.key,
    this.jam = DateTime.now,
  });

  static const nama = 'Belajar Nahwu Sharaf';

  final Isi isi;
  final Kemajuan kemajuan;

  /// Hanya diganti di tes.
  final DateTime Function() jam;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: nama,
      debugShowCheckedModeBanner: false,
      theme: temaAplikasi,
      // Layar berkepala ungu menggantinya sendiri.
      builder: (context, layar) =>
          AnnotatedRegion(value: gayaBarTerang, child: layar!),
      home: LayarUtama(isi, kemajuan: kemajuan, jam: jam),
    );
  }
}

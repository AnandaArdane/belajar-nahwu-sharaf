import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/kemajuan.dart';
import 'data/pemuat.dart';
import 'data/sesi.dart';
import 'gaya/tema.dart';
import 'layar/beranda.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(BelajarApp(await Pemuat(rootBundle).sesi(), await Kemajuan.buka()));
}

class BelajarApp extends StatelessWidget {
  const BelajarApp(this.sesi, this.kemajuan, {super.key});

  static const nama = 'Belajar Nahwu Sharaf';

  final List<Sesi> sesi;
  final Kemajuan kemajuan;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: nama,
      debugShowCheckedModeBanner: false,
      theme: temaAplikasi,
      home: LayarBeranda(sesi, kemajuan: kemajuan),
    );
  }
}

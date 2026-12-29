import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/kemajuan.dart';
import 'data/pemuat.dart';
import 'data/tanda.dart';
import 'gaya/tema.dart';
import 'komponen/kamus_istilah.dart';
import 'komponen/kepala_ungu.dart';
import 'layar/utama.dart';

/// Versi development untuk meninjau isi, dipasang terpisah dari versi biasa.
/// Lihat docs/rilis-apk.md.
const versiDev = bool.fromEnvironment('VERSI_DEV');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    BelajarApp(
      await Pemuat(rootBundle, bebas: versiDev).isi(),
      await Kemajuan.buka(),
      await DaftarTanda.buka(),
    ),
  );
}

class BelajarApp extends StatelessWidget {
  const BelajarApp(
    this.isi,
    this.kemajuan,
    this.tanda, {
    super.key,
    this.jam = DateTime.now,
  });

  static const nama = 'Belajar Nahwu Sharaf';

  final Isi isi;
  final Kemajuan kemajuan;
  final DaftarTanda tanda;

  /// Hanya diganti di tes.
  final DateTime Function() jam;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: nama,
      debugShowCheckedModeBanner: false,
      theme: temaAplikasi,
      // Layar berkepala ungu menggantinya sendiri.
      builder: (context, layar) => AnnotatedRegion(
        value: gayaBarTerang,
        child: ListenableBuilder(
          listenable: kemajuan,
          builder: (context, layar) => KamusIstilah(
            isi.materi,
            pelajaran: isi.jalur.terakhirLulus(kemajuan),
            child: layar!,
          ),
          child: layar,
        ),
      ),
      home: LayarUtama(isi, kemajuan: kemajuan, tanda: tanda, jam: jam),
    );
  }
}

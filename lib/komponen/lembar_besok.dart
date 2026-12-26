import 'package:flutter/widgets.dart';

import '../gaya/huruf.dart';
import 'lembar.dart';

/// Menjelaskan kenapa sesi berikutnya belum bisa dibuka hari ini, dan
/// menawarkan [latihan].
Future<void> bukaLembarBesok(
  BuildContext context, {
  required VoidCallback latihan,
}) => bukaLembar(
  context,
  IsiLembar(
    judul: 'Terbuka besok',
    keterangan:
        'Satu sesi baru setiap hari, supaya yang tadi sempat kamu kuatkan. '
        'Hari ini kamu boleh latihan sebanyak yang kamu mau.',
    gayaKeterangan: Huruf.isi,
    teksBatal: 'Tutup',
    lebarTombol: const (178, 162),
    teksSimpan: 'Latihan lagi',
    simpan: latihan,
  ),
);

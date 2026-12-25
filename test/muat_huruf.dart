import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tanpa ini, tes menggambar huruf sebagai kotak.
Future<void> muatHuruf() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (huruf, berkas) in [
    (HurufArab.readexPro, 'ReadexPro'),
    (HurufArab.balooBhaijaan, 'BalooBhaijaan2'),
  ]) {
    await (FontLoader(
      huruf.keluarga,
    )..addFont(rootBundle.load('aset/font/$berkas.ttf'))).load();
  }
}

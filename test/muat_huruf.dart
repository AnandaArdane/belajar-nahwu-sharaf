import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Berkas setiap huruf di `aset/font`.
const berkasHuruf = [
  (HurufArab.readexPro, 'ReadexPro'),
  (HurufArab.balooBhaijaan, 'BalooBhaijaan2'),
  (HurufArab.notoSansArabic, 'NotoSansArabic'),
];

/// Tanpa ini, tes menggambar huruf sebagai kotak.
Future<void> muatHuruf() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (huruf, berkas) in berkasHuruf) {
    await (FontLoader(
      huruf.keluarga,
    )..addFont(rootBundle.load('aset/font/$berkas.ttf'))).load();
  }
}

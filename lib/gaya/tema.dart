import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'warna.dart';

final temaAplikasi = ThemeData(
  fontFamily: Huruf.keluarga,
  scaffoldBackgroundColor: Warna.latar,
  colorScheme: const ColorScheme.light(
    primary: Warna.ungu,
    onPrimary: Warna.latar,
    secondary: Warna.kuning,
    onSecondary: Warna.ungu,
    surface: Warna.latar,
    onSurface: Warna.tinta,
  ),
  textTheme: TextTheme(
    headlineMedium: Huruf.judulLayar,
    titleLarge: Huruf.judulBagian,
    titleMedium: Huruf.judulKecil,
    bodyLarge: Huruf.penjelasan,
    bodyMedium: Huruf.isi,
    bodySmall: Huruf.kecil,
    labelLarge: Huruf.tombol,
    labelSmall: Huruf.label,
  ).apply(bodyColor: Warna.tinta, displayColor: Warna.tinta),
);

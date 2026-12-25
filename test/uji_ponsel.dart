import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'contoh_teks_arab.dart';

/// Membuka halaman uji teks Arab di ponsel. Cara menjalankannya ada di `docs/teks-arab.md`.
void main() {
  const contoh = String.fromEnvironment('CONTOH');
  final data = jsonDecode(utf8.decode(base64.decode(contoh)));
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: SafeArea(
          child: SingleChildScrollView(child: ContohTeksArab(data)),
        ),
      ),
    ),
  );
}

import 'dart:convert';

import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:material_ui/material_ui.dart';

import 'contoh_gaya.dart';

/// Membuka layar contoh gaya di ponsel. Cara menjalankannya ada di `docs/gaya-dasar.md`.
void main() {
  const contoh = String.fromEnvironment('CONTOH');
  final data = jsonDecode(utf8.decode(base64.decode(contoh)));
  runApp(
    MaterialApp(
      theme: temaAplikasi,
      home: Scaffold(
        body: SafeArea(child: SingleChildScrollView(child: ContohGaya(data))),
      ),
    ),
  );
}

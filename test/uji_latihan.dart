import 'dart:convert';

import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Isi berkas pelajaran atau penutup dalam base64, supaya berkas mana pun bisa
/// dicoba. Perintahnya ada di `docs/kerangka-latihan.md`.
const _berkas = String.fromEnvironment('berkas');

/// Menjalankan latihan dari satu berkas, dan mengulang dari awal setelah habis.
void main() => runApp(const _Uji());

class _Uji extends StatefulWidget {
  const _Uji();

  @override
  State<_Uji> createState() => _UjiState();
}

class _UjiState extends State<_Uji> {
  final _latihan = _muat();
  int _putaran = 0;

  static Future<List<Latihan>> _muat() async {
    WidgetsFlutterBinding.ensureInitialized();
    return bacaLatihan(
      jsonDecode(utf8.decode(base64Decode(_berkas))),
      await Pemuat(rootBundle).materi,
    );
  }

  void _ulang() => setState(() => _putaran++);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: temaAplikasi,
      home: FutureBuilder(
        future: _latihan,
        builder: (context, muatan) {
          if (muatan.hasError) {
            return Scaffold(body: Center(child: Text('${muatan.error}')));
          }
          final latihan = muatan.data;
          if (latihan == null) return const Scaffold();
          return LayarLatihan(
            latihan,
            key: ValueKey(_putaran),
            keluar: _ulang,
            selesai: (_) => _ulang(),
          );
        },
      ),
    );
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';

/// Berkas [contoh] dan semua berkas bank yang punya latihan [jenis], masing-masing
/// hanya dengan latihan itu.
Iterable<Json> denganLatihan(String jenis, String contoh) sync* {
  for (final berkas in [File(contoh), ...Directory('data/bank').listSync()]) {
    if (berkas is! File || !berkas.path.endsWith('.json')) continue;
    final Json json = jsonDecode(berkas.readAsStringSync());
    final latihan = [
      for (final l in json['latihan'])
        if (l['jenis'] == jenis) l,
    ];
    if (latihan.isNotEmpty) yield {...json, 'latihan': latihan};
  }
}

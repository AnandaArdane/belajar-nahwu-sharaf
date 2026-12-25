import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';

Json bacaJson(String berkas) => jsonDecode(File(berkas).readAsStringSync());

/// Judul semua pelajaran di kurikulum menurut id-nya.
Map<String, String> judulKurikulum() => {
  for (final Json p in bacaJson('kurikulum/kurikulum.json')['pelajaran'])
    p['id']: p['judul'],
};

/// Materi aplikasi, ditambah istilah yang pelajarannya belum ada di `data/`.
Materi materiUji() {
  final istilah = bacaJson('data/materi/istilah.json');
  return Materi(
    surah: bacaJson('data/materi/surah.json'),
    syarat: bacaJson('data/materi/syarat.json'),
    istilah: {
      ...istilah,
      'istilah': <String, dynamic>{
        ...istilah['istilah'],
        ...bacaJson('test/data/istilah.json'),
      },
    },
    kosakata: [
      for (final berkas in Directory('data/kosakata').listSync())
        if (berkas.path.endsWith('.json')) bacaJson(berkas.path),
    ],
  );
}

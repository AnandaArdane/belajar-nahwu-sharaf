import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/jalur.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';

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

/// Isi aplikasi seandainya hanya sesi yang memuat [pelajaran] yang berkasnya
/// ada, supaya tesnya tidak berubah saat pelajaran lain ditambah.
Isi hanyaSesi(Isi isi, String pelajaran) => (
  jalur: Jalur([
    for (final t in isi.jalur.tahap)
      TahapJalur(
        nomor: t.nomor,
        nama: t.nama,
        isi: t.isi,
        jenis: t.jenis,
        sesi: [
          for (final s in t.sesi)
            SesiJalur(
              s.judul,
              (s.sesi?.pelajaran.any((p) => p.id == pelajaran) ?? false)
                  ? s.sesi
                  : null,
            ),
        ],
      ),
  ]),
  surah: isi.surah,
  sumber: isi.sumber,
  ulang: isi.ulang,
  latihan: isi.latihan,
  putaran: isi.putaran,
);

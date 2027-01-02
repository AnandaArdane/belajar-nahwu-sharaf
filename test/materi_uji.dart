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

/// Materi aplikasi. Ringkasan istilah [tanpaRingkasan] dibuang, kalau diisi.
Materi materiUji({String? tanpaRingkasan}) {
  final istilah = bacaJson('data/materi/istilah.json');
  if (tanpaRingkasan != null) {
    final Json isi = istilah['istilah'][tanpaRingkasan];
    isi
      ..remove('arti')
      ..remove('contoh');
  }
  return Materi(
    surah: bacaJson('data/materi/surah.json'),
    syarat: bacaJson('data/materi/syarat.json'),
    istilah: istilah,
    kosakata: [
      for (final berkas in Directory('data/kosakata').listSync())
        if (berkas.path.endsWith('.json')) bacaJson(berkas.path),
    ],
  );
}

/// Contoh 3.3 berwarna fi'il dan 4.2 berwarna huruf dari `test/data/teori`,
/// untuk papan yang pelajarannya belum ada. Penjelasan dan cek pahamnya
/// dipinjam dari contoh lain dengan warna yang sama.
Pelajaran pelajaranTeori(String warna, Materi materi) => Pelajaran.baca({
  ...bacaJson('test/data/pelajaran/$warna.json'),
  ...bacaJson('test/data/teori/$warna.json'),
}, materi);

/// Isi aplikasi seandainya hanya sesi yang memuat [pelajaran] yang berkasnya
/// ada, supaya tesnya tidak berubah saat pelajaran lain ditambah.
Isi hanyaSesi(Isi isi, String pelajaran) => (
  materi: isi.materi,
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

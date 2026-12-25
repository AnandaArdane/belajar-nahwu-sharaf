import 'dart:convert';

import 'package:flutter/services.dart';

import '../latihan/daftar.dart';
import '../latihan/latihan.dart';
import 'pelajaran.dart';
import 'sesi.dart';

/// Membaca berkas `data/` yang ikut di dalam aplikasi. Berkas baru di folder
/// yang terdaftar di `pubspec.yaml` langsung terbaca tanpa mengubah kode.
class Pemuat {
  Pemuat(this._bundel);

  static const _pelajaran = 'data/pelajaran/';
  static const _kosakata = 'data/kosakata/';

  final AssetBundle _bundel;

  late final Future<List<String>> _berkas = AssetManifest.loadFromAssetBundle(
    _bundel,
  ).then((m) => m.listAssets().where((b) => b.endsWith('.json')).toList());

  late final Future<Materi> materi = _bacaMateri();

  /// Id semua pelajaran yang sudah punya berkas, menurut urutan kurikulum.
  Future<List<String>> daftarPelajaran() async => [
    for (final b in await _berkas)
      if (b.startsWith(_pelajaran))
        b.substring(_pelajaran.length, b.length - '.json'.length),
  ]..sort(bandingkanPelajaran);

  /// Semua pelajaran yang ada, sudah dikelompokkan menjadi sesi.
  Future<List<Sesi>> sesi() async => susunSesi([
    for (final id in await daftarPelajaran())
      (await pelajaran(id), await latihan(id)),
  ]);

  Future<Pelajaran> pelajaran(String id) async =>
      Pelajaran.baca(await _baca('$_pelajaran$id.json'), await materi);

  /// Bidang `latihan` di berkas pelajaran.
  Future<List<Latihan>> latihan(String id) async =>
      bacaLatihan(await _baca('$_pelajaran$id.json'), await materi);

  Future<Materi> _bacaMateri() async {
    final kosakata = (await _berkas).where((b) => b.startsWith(_kosakata));
    return Materi(
      surah: await _baca('data/materi/surah.json'),
      istilah: await _baca('data/materi/istilah.json'),
      kosakata: await Future.wait(kosakata.map(_baca)),
      syarat: await _baca('data/materi/syarat.json'),
    );
  }

  Future<Json> _baca(String berkas) async =>
      jsonDecode(await _bundel.loadString(berkas));
}

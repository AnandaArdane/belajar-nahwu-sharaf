import 'dart:convert';

import 'package:flutter/services.dart';

import '../latihan/daftar.dart';
import '../latihan/latihan.dart';
import '../latihan/putaran.dart';
import '../latihan/ulang.dart';
import 'jalur.dart';
import 'menyala.dart';
import 'pelajaran.dart';
import 'pilihan_latihan.dart';
import 'sesi.dart';
import 'sumber.dart';

/// Isi aplikasi dari folder `data/`.
typedef Isi = ({
  Materi materi,
  Jalur jalur,
  List<SurahMenyala> surah,
  List<PilihanLatihan> latihan,
  List<SumberData> sumber,
  BahanUlang ulang,
  BahanPutaran putaran,
});

/// Membaca berkas `data/` yang ikut di dalam aplikasi. Berkas baru di folder
/// yang terdaftar di `pubspec.yaml` langsung terbaca tanpa mengubah kode.
class Pemuat {
  Pemuat(this._bundel, {this.bebas = false});

  static const _pelajaran = 'data/pelajaran/';
  static const _bank = 'data/bank/';
  static const _penutup = 'data/penutup/';
  static const _kosakata = 'data/kosakata/';

  final AssetBundle _bundel;

  /// Diteruskan ke [Jalur.bebas].
  final bool bebas;

  late final Future<List<String>> _berkas = AssetManifest.loadFromAssetBundle(
    _bundel,
  ).then((m) => m.listAssets().where((b) => b.endsWith('.json')).toList());

  late final Future<Materi> materi = _bacaMateri();

  /// Id semua pelajaran yang sudah punya berkas, menurut urutan kurikulum.
  Future<List<String>> daftarPelajaran() => _daftar(_pelajaran);

  Future<List<String>> _daftar(String folder) async => [
    for (final b in await _berkas)
      if (b.startsWith(folder))
        b.substring(folder.length, b.length - '.json'.length),
  ]..sort(bandingkanPelajaran);

  /// Semua yang diperlukan aplikasi.
  Future<Isi> isi() async {
    final materi = await this.materi;
    final judul = await _judul();
    final jalur = Jalur.baca(
      await _baca('data/materi/jalur.json'),
      {
        for (final id in await daftarPelajaran())
          id: (await pelajaran(id), await latihan(id)),
      },
      judul: judul,
      penutup: await penutup(),
      bebas: bebas,
    );
    final bank = await this.bank();
    return (
      materi: materi,
      jalur: jalur,
      surah: bacaMenyala(
        await _baca('data/materi/menyala.json'),
        materi,
        asal: (id) {
          final tahap = jalur.tahapDari(id);
          return (
            id: id,
            judul: judul[id]!,
            tahap: tahap.nomor,
            namaTahap: tahap.nama,
          );
        },
      ),
      latihan: bacaPilihanLatihan(
        await _baca('data/materi/latihan.json'),
        materi,
        jalur: jalur,
        berkas: {
          for (final id in await daftarPelajaran())
            id: await _baca('$_pelajaran$id.json'),
        },
      ),
      sumber: bacaSumber(await _baca('data/materi/sumber.json')),
      ulang: BahanUlang(materi, jalur.sesi, bank),
      putaran: BahanPutaran(jalur.sesi, bank),
    );
  }

  Future<Pelajaran> pelajaran(String id) async =>
      Pelajaran.baca(await _baca('$_pelajaran$id.json'), await materi);

  /// Bidang `latihan` di berkas pelajaran.
  Future<List<Latihan>> latihan(String id) async =>
      bacaLatihan(await _baca('$_pelajaran$id.json'), await materi);

  /// Soal tambahan untuk putaran latihan, menurut id pelajaran yang membuatnya
  /// boleh ditanyakan.
  Future<Map<String, List<Latihan>>> bank() async => {
    for (final id in await _daftar(_bank))
      id: bacaLatihan(await _baca('$_bank$id.json'), await materi),
  };

  /// Semua penutup yang sudah punya berkas, menurut nomor tahapnya.
  Future<Map<int, Penutup>> penutup() async {
    final materi = await this.materi;
    final json = await Future.wait([
      for (final b in await _berkas)
        if (b.startsWith(_penutup)) _baca(b),
    ]);
    return {
      for (final j in json) j['tahap']: Penutup.baca(j, bacaLatihan(j, materi)),
    };
  }

  /// Judul semua pelajaran di kurikulum, termasuk yang berkasnya belum ada.
  Future<Map<String, String>> _judul() async => {
    for (final Json p in (await _baca('kurikulum/kurikulum.json'))['pelajaran'])
      p['id']: p['judul'],
  };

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

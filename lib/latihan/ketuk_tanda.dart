import 'package:flutter/widgets.dart';

import '../data/ketuk_tanda.dart';
import '../data/pelajaran.dart';
import '../komponen/ketuk_tanda.dart';
import 'latihan.dart';

/// Mengetuk bagian kata yang menjadi tandanya.
class JenisKetukTanda extends Latihan {
  const JenisKetukTanda(this._isi);

  factory JenisKetukTanda.baca(
    Json json,
    Materi materi, {
    required String pelajaran,
  }) => JenisKetukTanda(
    LatihanKetukTanda.baca(json, materi, pelajaran: pelajaran),
  );

  final LatihanKetukTanda _isi;

  @override
  List<String> get idSoal => [for (final s in _isi.soal) s.id];

  @override
  String kataSoal(int soal) => _isi.soal[soal].kata.teks;

  @override
  String namaSoal(int soal) => _isi.soal[soal].nama;

  @override
  Widget tampilkan(int soal, Giliran giliran) =>
      KetukTanda(_isi, _isi.soal[soal], giliran: giliran);
}

import 'package:flutter/widgets.dart';

import '../data/isian.dart';
import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kartu.dart';
import 'latihan.dart';
import 'soal_beruntun.dart';

/// Memilih kata Arab dari artinya.
class LatihanPilihArab extends Latihan {
  const LatihanPilihArab._(this.judul, this._soal);

  factory LatihanPilihArab.baca(Json json, Materi materi) =>
      LatihanPilihArab._(json['judul'], [
        for (final Json s in json['soal'])
          _Soal.baca(
            s,
            benar: json['benar'],
            salah: json['salah'],
            materi: materi,
          ),
      ]);

  final String judul;
  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  @override
  String kataSoal(int soal) => _soal[soal].pilihan[_soal[soal].kunci];

  @override
  String namaSoal(int soal) => _soal[soal].arti;

  @override
  Widget tampilkan(int soal, Giliran giliran) {
    final s = _soal[soal];
    return SoalBeruntun(
      judul: judul,
      kartu: _KartuArti(s.arti),
      arab: true,
      pilihan: s.pilihan,
      kunci: s.kunci,
      benar: s.benar,
      salah: s.salah,
      keliru: '${s.benar} Soal ini muncul lagi di akhir.',
      giliran: giliran,
    );
  }
}

class _Soal {
  const _Soal({
    required this.id,
    required this.arti,
    required this.pilihan,
    required this.kunci,
    required this.benar,
    required this.salah,
  });

  factory _Soal.baca(
    Json json, {
    required String benar,
    required String salah,
    required Materi materi,
  }) {
    final kata = [for (final id in json['pilihan']) materi.kosakata(id)];
    final int kunci = json['jawab'];
    final String arti = json['arti'];
    // Contohnya dari ayat yang memakai arti ini.
    final Json contoh = (kata[kunci]['arti'] as List).firstWhere(
      (a) => a['arti'] == arti,
      orElse: () => throw FormatException('Arti $arti tidak ada di kosakata'),
    );
    final [surah, ayat, ...] = (contoh['lokasi'] as String).split(':');
    return _Soal(
      id: json['id'],
      arti: arti,
      pilihan: [for (final k in kata) k['ar']],
      kunci: kunci,
      benar: isiKalimat(benar, {
        'kata': kata[kunci]['ar'],
        'arti': arti,
        'letak': '${materi.surah(surah)} ayat $ayat',
      }),
      salah: [
        for (final k in kata)
          isiKalimat(salah, {
            'pilihan': k['ar'],
            'artinya': k['arti'][0]['arti'],
          }),
      ],
    );
  }

  final String id;
  final String arti;

  /// Tulisan Arabnya.
  final List<String> pilihan;
  final int kunci;
  final String benar;

  /// Arti setiap pilihan, untuk penjelasan kalau pilihan itu keliru.
  final List<String> salah;
}

class _KartuArti extends StatelessWidget {
  const _KartuArti(this.arti);

  final String arti;

  @override
  Widget build(BuildContext context) {
    const jenis = JenisKartu.netral;
    return KartuKata(
      jenis: jenis,
      tinggi: 206,
      jarak: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Artinya', style: Huruf.kecil.copyWith(color: jenis.redup)),
          // Satu kata yang panjang mengecil, bukan terpenggal.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              arti,
              textAlign: TextAlign.center,
              style: Huruf.artiBesar.copyWith(color: jenis.tulisan),
            ),
          ),
        ],
      ),
    );
  }
}

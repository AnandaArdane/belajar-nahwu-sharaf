import 'package:flutter/widgets.dart';

import '../data/isian.dart';
import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kartu.dart';
import '../komponen/teks_arab.dart';
import 'latihan.dart';
import 'soal_beruntun.dart';

/// Memilih arti kata yang menyala di dalam ayatnya.
class LatihanArtiAyat extends Latihan {
  const LatihanArtiAyat._(this.judul, this._soal);

  factory LatihanArtiAyat.baca(Json json, Materi materi) {
    final ayat = [for (final Json a in json['ayat']) _Ayat.baca(a, materi)];
    return LatihanArtiAyat._(json['judul'], [
      for (final Json s in json['soal'])
        _Soal.baca(s, ayat: ayat, benar: json['benar'], materi: materi),
    ]);
  }

  final String judul;
  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  @override
  Widget tampilkan(int soal, Giliran giliran) {
    final s = _soal[soal];
    return SoalBeruntun(
      judul: judul,
      kartu: _KartuAyat(s.ayat, nyala: s.nyala),
      pilihan: s.pilihan,
      kunci: s.kunci,
      penjelasan: s.penjelasan,
      giliran: giliran,
    );
  }
}

class _Ayat {
  const _Ayat(this.awalan, this.awal, this.kata, this.letak);

  factory _Ayat.baca(Json json, Materi materi) {
    // "1:2", atau "2:30:1-5" kalau hanya sebagian ayatnya.
    final [surah, ayat, ...sisa] = (json['lokasi'] as String).split(':');
    return _Ayat(
      '$surah:$ayat:',
      sisa.isEmpty ? 1 : int.parse(sisa.first.split('-').first),
      [...json['kata']],
      '${materi.surah(surah)} ayat $ayat',
    );
  }

  /// Bagian depan lokasi semua katanya, misalnya "1:2:".
  final String awalan;

  /// Nomor kata pertama di [kata].
  final int awal;
  final List<String> kata;
  final String letak;
}

class _Soal {
  const _Soal({
    required this.id,
    required this.ayat,
    required this.nyala,
    required this.pilihan,
    required this.kunci,
    required this.penjelasan,
  });

  factory _Soal.baca(
    Json json, {
    required List<_Ayat> ayat,
    required String benar,
    required Materi materi,
  }) {
    final String lokasi = json['nyala'];
    final a = ayat.firstWhere(
      (a) => lokasi.startsWith(a.awalan),
      orElse: () => throw FormatException('Ayat untuk $lokasi tidak ada'),
    );
    final nomor = lokasi
        .substring(a.awalan.length)
        .split('-')
        .map((n) => int.parse(n) - a.awal);
    final (dari, sampai) = (nomor.first, nomor.last);
    final pilihan = [
      for (final p in json['pilihan'])
        p is String
            ? materi.kosakata(p)['arti'][0]['arti'] as String
            : p['teks'] as String,
    ];
    final int kunci = json['jawab'];
    return _Soal(
      id: json['id'],
      ayat: a,
      nyala: (dari: dari, sampai: sampai),
      pilihan: pilihan,
      kunci: kunci,
      penjelasan: isiKalimat('$benar ${json['alasan']}', {
        // Tanda waqaf ikut di kata sebelumnya, dipisah spasi.
        'kata': a.kata
            .sublist(dari, sampai + 1)
            .map((k) => k.split(' ').first)
            .join(' '),
        'kunci': pilihan[kunci],
      }),
    );
  }

  final String id;
  final _Ayat ayat;
  final ({int dari, int sampai}) nyala;
  final List<String> pilihan;
  final int kunci;
  final String penjelasan;
}

class _KartuAyat extends StatelessWidget {
  const _KartuAyat(this.ayat, {required this.nyala});

  final _Ayat ayat;
  final ({int dari, int sampai}) nyala;

  @override
  Widget build(BuildContext context) {
    const jenis = JenisKartu.netral;
    return KartuKata(
      jenis: jenis,
      tinggi: 206,
      jarak: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Wrap(
            textDirection: TextDirection.rtl,
            alignment: WrapAlignment.center,
            spacing: 2,
            runSpacing: 6,
            children: [
              for (final (i, kata) in ayat.kata.indexed)
                _kata(kata, menyala: i >= nyala.dari && i <= nyala.sampai),
            ],
          ),
          Text(ayat.letak, style: Huruf.kecil.copyWith(color: jenis.redup)),
        ],
      ),
    );
  }

  Widget _kata(String kata, {required bool menyala}) => Container(
    padding: const EdgeInsets.fromLTRB(7, 0, 7, 4),
    decoration: BoxDecoration(
      color: menyala ? Warna.kuning : null,
      borderRadius: BorderRadius.circular(12),
    ),
    child: TeksArab(
      [PotonganArab(kata)],
      ukuran: 31,
      tinggi: 1.75,
      warna: menyala ? Warna.ungu : Warna.latar,
    ),
  );
}

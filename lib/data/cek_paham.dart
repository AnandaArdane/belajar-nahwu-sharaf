import 'isian.dart';
import 'pelajaran.dart';

enum JenisCek {
  /// Pilihannya kata dari ayat.
  pilihKata,

  /// Satu kata di kartu, pilihannya arti.
  pilihArti,
}

typedef PilihanCek = ({
  String teks,

  /// Penjelasan lengkap kalau pilihan ini yang diketuk.
  String umpan,
});

class SoalCek {
  const SoalCek({
    required this.id,
    this.kata,
    required this.pilihan,
    required this.jawab,
  });

  final String id;

  /// Kata yang ditanyakan. Hanya ada di [JenisCek.pilihArti].
  final KataArab? kata;
  final List<PilihanCek> pilihan;

  /// Nomor pilihan yang benar, mulai dari 0.
  final int jawab;

  /// Kata yang ditanyakan, atau kata yang benar kalau pilihannya kata.
  String get kataUtama => kata?.teks ?? pilihan[jawab].teks;

  /// Penjelasan jawabannya, juga untuk yang mengetuk "Saya belum yakin".
  String get penjelasan => pilihan[jawab].umpan;
}

/// Bidang `cek` di berkas pelajaran. Jenis baru didaftarkan di [_jenis], dan
/// tampilannya di `LayarCekPaham`.
class CekPaham {
  const CekPaham({
    required this.jenis,
    required this.tanya,
    required this.lulus,
    required this.soal,
  });

  factory CekPaham.baca(Json json, Materi materi) {
    final (jenis, baca) =
        _jenis[json['jenis']] ??
        (throw FormatException('Cek paham ${json['jenis']} belum terdaftar'));
    return CekPaham(
      jenis: jenis,
      tanya: json['tanya'],
      lulus: json['lulus'],
      soal: [for (final Json s in json['soal']) baca(json, s, materi)],
    );
  }

  final JenisCek jenis;
  final String tanya;

  /// Penjelasan setelah lulus.
  final String lulus;
  final List<SoalCek> soal;
}

final _jenis =
    <String, (JenisCek, SoalCek Function(Json cek, Json soal, Materi))>{
      'pilih-kata': (JenisCek.pilihKata, _bacaPilihKata),
      'pilih-arti': (JenisCek.pilihArti, _bacaPilihArti),
    };

SoalCek _bacaPilihKata(Json cek, Json soal, Materi materi) {
  final List pilihan = soal['pilihan'];
  final int jawab = soal['jawab'];
  final benar = isiKalimat(cek['benar'], {'kunci': pilihan[jawab]['teks']});
  return SoalCek(
    id: soal['id'],
    jawab: jawab,
    pilihan: [
      for (final (i, p) in pilihan.indexed)
        (
          teks: p['teks'],
          umpan: i == jawab
              ? _gabung([benar, soal['alasan']])
              : _gabung([
                  p['alasan'] ??
                      isiKalimat(cek['salah'], {'pilihan': p['teks']}),
                  benar,
                ]),
        ),
    ],
  );
}

SoalCek _bacaPilihArti(Json cek, Json soal, Materi materi) {
  final pilihan = [
    for (final p in soal['pilihan'])
      if (p is String)
        (
          teks: materi.kosakata(p)['arti'].first['arti'] as String,
          katanya: materi.kosakata(p)['ar'] as String,
          alasan: null,
        )
      else
        (
          teks: p['teks'] as String,
          katanya: '',
          alasan: p['alasan'] as String?,
        ),
  ];
  final int jawab = soal['jawab'];
  final kata = KataArab.baca({'kosakata': soal['kata']}, materi);
  final benar = isiKalimat(cek['benar'], {
    'kata': kata.teks,
    'kunci': pilihan[jawab].teks,
  });
  return SoalCek(
    id: soal['id'],
    kata: kata,
    jawab: jawab,
    pilihan: [
      for (final (i, p) in pilihan.indexed)
        (
          teks: p.teks,
          umpan: _gabung([
            benar,
            i == jawab
                ? soal['alasan']
                : p.alasan ??
                      isiKalimat(cek['salah'], {
                        'pilihan': p.teks,
                        'katanya': p.katanya,
                      }),
          ]),
        ),
    ],
  );
}

String _gabung(List<String?> kalimat) => kalimat.nonNulls.join(' ');

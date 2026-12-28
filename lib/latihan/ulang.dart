import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/jadwal_ulang.dart';
import '../data/kemajuan.dart';
import '../data/pelajaran.dart';
import '../data/sesi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/daftar_ulang.dart';
import '../komponen/kartu.dart';
import '../komponen/teks_arab.dart';
import 'latihan.dart';
import 'pasang_arti.dart';
import 'soal_beruntun.dart';

/// Satu kosakata yang diulang.
class KataUlang {
  const KataUlang({
    required this.teks,
    required this.arti,
    required this.letak,
    this.ingat,
  });

  final String teks;

  /// Semua artinya. Yang pertama dipakai di soal.
  final List<String> arti;

  /// Misalnya "al-Baqarah ayat 2".
  final String letak;

  /// Pengingat artinya, dari latihan pasangkan arti. Kosong kalau katanya belum
  /// ada di sana.
  final String? ingat;

  /// Artinya sama, atau yang satu memuat yang lain, misalnya "mengetahui" dan
  /// "yang mengetahui". Yang mirip tidak boleh menjadi pengecoh.
  bool mirip(KataUlang lain) => arti.any(
    (a) => lain.arti.any(
      (b) => ' $a '.contains(' $b ') || ' $b '.contains(' $a '),
    ),
  );
}

/// Soal di ulangan. Id-nya sama dengan di [JadwalUlang].
sealed class SoalUlang {
  const SoalUlang(this.id);

  final String id;
}

/// Memilih arti satu kata.
class SoalKata extends SoalUlang {
  const SoalKata(
    super.id,
    this.kata, {
    required this.pilihan,
    required this.kunci,
  });

  final KataUlang kata;
  final List<String> pilihan;

  /// Nomor pilihan yang benar, mulai dari 0.
  final int kunci;
}

/// Soal latihan yang pernah keliru, dikerjakan lagi dengan tampilan aslinya.
class SoalLatihan extends SoalUlang {
  const SoalLatihan(super.id, this.latihan, this.nomor, {this.materi});

  final Latihan latihan;
  final int nomor;

  /// Lihat [Sesi.materi].
  final String? materi;

  String get kata => latihan.kataSoal(nomor);
  String get nama => latihan.namaSoal(nomor);
  Type get jenis => latihan.runtimeType;
  bool get kepalaUngu => latihan.kepalaUnguSoal(nomor);

  Widget tampilkan(Giliran giliran) => latihan.tampilkan(nomor, giliran);
}

/// Semua soal di [latihan] milik [pelajaran].
Iterable<SoalLatihan> soalLatihan(
  String pelajaran,
  Iterable<Latihan> latihan, {
  String? materi,
}) sync* {
  for (final l in latihan) {
    for (final (nomor, soal) in l.idSoal.indexed) {
      yield SoalLatihan(idUlangSoal(pelajaran, soal), l, nomor, materi: materi);
    }
  }
}

/// Semua kosakata dan soal latihan yang bisa diulang, dari berkas data.
class BahanUlang {
  /// [bank] adalah bank soal menurut id pelajarannya. Soalnya muncul di putaran
  /// latihan, dan di sini setelah keliru.
  BahanUlang(
    Materi materi,
    Iterable<Sesi> sesi, [
    Map<String, List<Latihan>> bank = const {},
  ]) : _pelajaran = materi.pelajaranKosakata,
       _soal = {
         for (final s in sesi)
           for (final soal in soalLatihan(s.idLatihan, s.latihan))
             soal.id: soal,
         for (final MapEntry(:key, :value) in bank.entries)
           for (final soal in soalLatihan(key, value)) soal.id: soal,
       } {
    final ingat = {
      for (final s in sesi)
        for (final l in s.latihan.whereType<LatihanPasangArti>()) ...l.ingat,
    };
    for (final id in _pelajaran.keys) {
      final json = materi.kosakata(id);
      final kata = KataArab.baca({'kosakata': id}, materi);
      _kata[idUlangKata(id)] = KataUlang(
        teks: kata.teks,
        arti: [for (final a in json['arti']) a['arti']],
        letak: '${kata.surah} ayat ${kata.ayat}',
        ingat: ingat[id],
      );
    }
  }

  /// Paling banyak soal dalam satu ulangan. Sisanya tetap jatuh tempo.
  static const batas = 20;

  /// Perkiraan lamanya, dibulatkan ke atas ke kelipatan lima menit.
  static int menit(int jumlah) => (min(jumlah, batas) * 15 / 300).ceil() * 5;

  final Map<String, String> _pelajaran;
  final Map<String, KataUlang> _kata = {};
  final Map<String, SoalLatihan> _soal;

  /// Jadwal hari ini. Bahan yang berkasnya sudah tidak ada dilewati, juga kata
  /// yang belum punya pengecoh.
  JadwalUlang jadwal(Kemajuan kemajuan) {
    final semua = kemajuan.jadwalUlang(_pelajaran);
    final kata = [for (final id in semua.bahan.keys) ?_kata[id]];
    return JadwalUlang(semua.hari, {
      for (final MapEntry(key: id, :value) in semua.bahan.entries)
        if (_soal.containsKey(id) ||
            (_kata[id] != null && kata.any((k) => !k.mirip(_kata[id]!))))
          id: value,
    });
  }

  /// Soal ulangan hari ini. Pengecohnya hanya arti yang sudah diajarkan.
  List<SoalUlang> soal(JadwalUlang jadwal) {
    // Di hari yang sama, pilihannya sama.
    final acak = Random(
      jadwal.hari.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
    );
    final diajarkan = [for (final id in jadwal.bahan.keys) ?_kata[id]];
    return [
      for (final id in jadwal.jatuhTempo.take(batas))
        _soal[id] ?? _tanyaArti(id, diajarkan, acak),
    ];
  }

  SoalKata _tanyaArti(String id, List<KataUlang> diajarkan, Random acak) {
    final kata = _kata[id]!;
    final arti = kata.arti.first;
    final pengecoh = {
      for (final k in diajarkan)
        if (!k.mirip(kata)) k.arti.first,
    }.toList()..shuffle(acak);
    final pilihan = [arti, ...pengecoh.take(3)]..shuffle(acak);
    return SoalKata(id, kata, pilihan: pilihan, kunci: pilihan.indexOf(arti));
  }

  /// Kata Arab untuk [id], di daftar yang muncul lagi.
  String teks(String id) => _kata[id]?.teks ?? _soal[id]!.kata;

  /// Misalnya "8 kata", atau "8 soal" kalau ada soal latihannya.
  String jumlah(Iterable<String> id) =>
      '${id.length} ${id.any(_soal.containsKey) ? 'soal' : 'kata'}';

  /// [id] menurut yang dilatih, misalnya "Tanda ال". Soal latihan lebih dulu,
  /// dan semua kosakata menjadi satu baris.
  List<BarisUlang> menurutNama(Iterable<String> id) {
    final hasil = <String, List<String>>{};
    for (final i in id) {
      if (_soal[i] case final soal?) (hasil[soal.nama] ??= []).add(soal.kata);
    }
    final kata = [for (final i in id) ?_kata[i]?.teks];
    return [
      for (final MapEntry(:key, :value) in hasil.entries)
        (nama: key, kata: value),
      if (kata.isNotEmpty) (nama: '${kata.length} kata', kata: kata),
    ];
  }

  /// [bahan] dari [JadwalUlang.berikutnya], satu baris untuk setiap harinya.
  List<BarisUlang> menurutHari(Map<int, List<String>> bahan) => [
    for (final MapEntry(:key, :value) in bahan.entries)
      (nama: kapanUlang(key), kata: [for (final id in value) teks(id)]),
  ];
}

/// "Besok" atau "3 hari lagi".
String kapanUlang(int sisa) => sisa == 1 ? 'Besok' : '$sisa hari lagi';

/// Semua soal ulangan hari ini sebagai satu latihan.
class LatihanUlang extends Latihan {
  const LatihanUlang(this.soal, {required this.jeda});

  final List<SoalUlang> soal;

  /// Sisa hari sampai soal ini muncul lagi kalau dijawab benar, menurut id-nya.
  final int Function(String id) jeda;

  @override
  List<String> get idSoal => [for (final s in soal) s.id];

  @override
  String kataSoal(int soal) => switch (this.soal[soal]) {
    SoalKata(:final kata) => kata.teks,
    SoalLatihan(:final kata) => kata,
  };

  @override
  bool kepalaUnguSoal(int soal) => switch (this.soal[soal]) {
    SoalKata() => false,
    final SoalLatihan soal => soal.kepalaUngu,
  };

  @override
  Widget tampilkan(int soal, Giliran giliran) => switch (this.soal[soal]) {
    final SoalLatihan soal => soal.tampilkan(giliran),
    SoalKata(:final id, :final kata, :final pilihan, :final kunci) =>
      SoalBeruntun(
        judul: 'Masih ingat artinya?',
        kartu: _KartuKata(kata),
        pilihan: pilihan,
        kunci: kunci,
        benar: 'Kata ini muncul lagi ${kapanUlang(jeda(id)).toLowerCase()}.',
        keliru: [
          '${kata.teks} berarti ${pilihan[kunci]}.',
          ?kata.ingat,
          'Muncul lagi di akhir.',
        ].join(' '),
        giliran: giliran,
      ),
  };
}

class _KartuKata extends StatelessWidget {
  const _KartuKata(this.kata);

  final KataUlang kata;

  @override
  Widget build(BuildContext context) {
    const jenis = JenisKartu.netral;
    return KartuKata(
      jenis: jenis,
      tinggi: 206,
      jarak: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: TeksArab(
              [PotonganArab(kata.teks)],
              ukuran: 68,
              tinggi: 1.75,
              warna: jenis.tulisan,
            ),
          ),
          Text(kata.letak, style: Huruf.kecil.copyWith(color: jenis.redup)),
        ],
      ),
    );
  }
}

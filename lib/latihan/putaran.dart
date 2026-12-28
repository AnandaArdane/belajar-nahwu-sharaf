import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/jadwal_ulang.dart';
import '../data/kemajuan.dart';
import '../data/sesi.dart';
import 'latihan.dart';
import 'ulang.dart';

/// Soal dari satu sesi atau satu berkas bank soal, dan saat materinya selesai
/// dipelajari.
typedef _Materi = ({
  DateTime? Function(Kemajuan) dipelajari,
  List<SoalLatihan> soal,
});

/// Semua soal yang bisa muncul di putaran latihan: latihan setiap sesi dan
/// penutup, ditambah [bank] menurut id pelajarannya.
class BahanPutaran {
  BahanPutaran(Iterable<Sesi> sesi, Map<String, List<Latihan>> bank)
    : _materi = [
        for (final s in sesi)
          (
            dipelajari: s.dipelajari,
            soal: soalLatihan(
              s.idLatihan,
              s.latihan,
              materi: s.materi,
            ).toList(),
          ),
        for (final MapEntry(key: id, value: latihan) in bank.entries)
          (
            dipelajari: (kemajuan) => kemajuan.pelajaran(id).lulus,
            soal: soalLatihan(
              id,
              latihan,
              materi: sesi.where((s) => s.memuat(id)).firstOrNull?.materi,
            ).toList(),
          ),
      ];

  /// Banyaknya soal dalam satu putaran, kalau bahannya cukup.
  static const jumlah = 10;

  // Isi satu putaran. Sisanya materi hari ini.
  static const _pernahKeliru = 2;
  static const _sebelumnya = 3;

  /// Paling banyak soal sejenis berturut-turut.
  static const _beruntun = 2;

  final List<_Materi> _materi;

  /// Menyusun satu putaran dari materi yang sudah dipelajari. Hasilnya sama
  /// selama kemajuannya sama.
  List<SoalLatihan> susun(Kemajuan kemajuan) {
    final hari = kemajuan.hariIni;
    final acak = Random(
      hari.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay * 100 +
          kemajuan.putaranHariIni,
    );
    final hariIni = <SoalLatihan>[];
    final sebelumnya = <SoalLatihan>[];
    for (final m in _materi) {
      if (m.dipelajari(kemajuan) case final waktu?) {
        (tanggal(waktu) == hari ? hariIni : sebelumnya).addAll(m.soal);
      }
    }
    final baru = _urutkan(hariIni, kemajuan, acak);
    final lama = _urutkan(sebelumnya, kemajuan, acak);
    final keliru = _urutkan(
      [
        for (final s in [...hariIni, ...sebelumnya])
          if (kemajuan.pernahKeliru(s.id)) s,
      ],
      kemajuan,
      acak,
    );

    final pilihan = <SoalLatihan>{...keliru.take(_pernahKeliru)};
    void tambah(List<SoalLatihan> dari, int sampai) => pilihan.addAll(
      dari
          .where((s) => !pilihan.contains(s))
          .take(sampai - pilihan.length)
          .toList(),
    );
    // Yang pernah keliru dan belum cukup diisi materi sebelumnya. Materi
    // sebelumnya dan materi hari ini saling mengisi.
    tambah(lama, _pernahKeliru + _sebelumnya);
    tambah(baru, jumlah);
    tambah(lama, jumlah);

    return _selangSeling(_imbangkan([...pilihan], [baru, lama]), acak);
  }

  /// Yang belum pernah muncul lebih dulu, lalu yang paling lama tidak muncul.
  /// Yang sama-sama belum muncul diacak, dan yang jawabannya sama disebar.
  static List<SoalLatihan> _urutkan(
    List<SoalLatihan> soal,
    Kemajuan kemajuan,
    Random acak,
  ) {
    final ke = <String, int>{};
    final urutan = {
      for (final s in [...soal]..shuffle(acak))
        s: (
          waktu: kemajuan.terakhirMuncul(s.id) ?? 0,
          ke: ke.update(s.nama.toLowerCase(), (n) => n + 1, ifAbsent: () => 0),
        ),
    };
    final hasil = [...urutan.keys];
    // Urutannya tidak bergantung pada pengurutan yang stabil.
    final letak = {for (final (i, s) in hasil.indexed) s: i};
    return hasil..sort((a, b) {
      final (x, y) = (urutan[a]!, urutan[b]!);
      if (x.waktu != y.waktu) return x.waktu - y.waktu;
      return x.ke != y.ke ? x.ke - y.ke : letak[a]! - letak[b]!;
    });
  }

  /// Mengganti sebagian jenis yang terlalu banyak dengan jenis lain di [bahan],
  /// supaya tidak lebih dari [_beruntun] soal sejenis yang bersambung.
  static List<SoalLatihan> _imbangkan(
    List<SoalLatihan> pilihan,
    List<List<SoalLatihan>> bahan,
  ) {
    final batas = _beruntun * (pilihan.length + 1) ~/ (_beruntun + 1);
    for (final jenis in {for (final s in pilihan) s.jenis}) {
      while (pilihan.where((s) => s.jenis == jenis).length > batas) {
        final (letak, pengganti) = _pengganti(pilihan, bahan, jenis);
        if (pengganti == null) break;
        pilihan[letak] = pengganti;
      }
    }
    return pilihan;
  }

  /// Soal terakhir berjenis [jenis] yang bisa diganti, sedapat mungkin dengan
  /// soal dari kelompok materi yang sama.
  static (int, SoalLatihan?) _pengganti(
    List<SoalLatihan> pilihan,
    List<List<SoalLatihan>> bahan,
    Type jenis,
  ) {
    SoalLatihan? cari(List<SoalLatihan> dari) =>
        dari.where((s) => s.jenis != jenis && !pilihan.contains(s)).firstOrNull;
    int terakhir(bool Function(SoalLatihan) syarat) =>
        pilihan.lastIndexWhere((s) => s.jenis == jenis && syarat(s));
    for (final kelompok in bahan) {
      final letak = terakhir(kelompok.contains);
      if (cari(kelompok) case final s? when letak >= 0) return (letak, s);
    }
    for (final kelompok in bahan) {
      if (cari(kelompok) case final s?) return (terakhir((_) => true), s);
    }
    return (-1, null);
  }

  /// Mengacak urutannya, lalu menyelingi jenisnya.
  static List<SoalLatihan> _selangSeling(List<SoalLatihan> soal, Random acak) {
    final sisa = <Type, List<SoalLatihan>>{};
    for (final s in soal..shuffle(acak)) {
      (sisa[s.jenis] ??= []).add(s);
    }
    final hasil = <SoalLatihan>[];
    while (hasil.length < soal.length) {
      final akhir = hasil.reversed.take(_beruntun).map((s) => s.jenis).toList();
      final penuh = akhir.length == _beruntun && akhir.toSet().length == 1
          ? akhir.first
          : null;
      final ada = [
        for (final MapEntry(:key, :value) in sisa.entries)
          if (value.isNotEmpty) key,
      ];
      final boleh = [...ada.where((j) => j != penuh)];
      // Yang paling banyak tersisa dulu, supaya tidak menumpuk di akhir.
      final jenis = (boleh.isEmpty ? ada : boleh).reduce(
        (a, b) => sisa[b]!.length > sisa[a]!.length ? b : a,
      );
      hasil.add(sisa[jenis]!.removeLast());
    }
    return hasil;
  }
}

/// Satu putaran sebagai satu latihan. Setiap soalnya memakai tampilan aslinya.
class LatihanPutaran extends Latihan {
  const LatihanPutaran(this.soal);

  final List<SoalLatihan> soal;

  @override
  List<String> get idSoal => [for (final s in soal) s.id];

  @override
  String kataSoal(int soal) => this.soal[soal].kata;

  @override
  String namaSoal(int soal) => this.soal[soal].nama;

  @override
  String? materiSoal(int soal) => this.soal[soal].materi;

  @override
  bool kepalaUnguSoal(int soal) => this.soal[soal].kepalaUngu;

  @override
  Widget tampilkan(int soal, Giliran giliran) =>
      this.soal[soal].tampilkan(giliran);
}

import 'package:flutter/widgets.dart';

import '../data/pelajaran.dart';
import '../komponen/kartu.dart';
import '../komponen/kerangka_soal.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';
import '../komponen/umpan_balik.dart';
import 'latihan.dart';

/// Memasangkan lima kata dengan artinya. Satu soal adalah satu babak.
class LatihanPasangArti extends Latihan {
  const LatihanPasangArti._(this.judul, this._soal);

  factory LatihanPasangArti.baca(Json json, Materi materi) =>
      LatihanPasangArti._(json['judul'], [
        for (final Json s in json['soal']) _Babak.baca(s, materi),
      ]);

  final String judul;
  final List<_Babak> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  /// Kata pertama di kolomnya.
  @override
  String kataSoal(int soal) => _soal[soal].kata.first.teks;

  /// Pengingat arti menurut id kosakatanya.
  Map<String, String> get ingat => {
    for (final s in _soal)
      for (final k in s.kata) k.id: k.ingat,
  };

  @override
  ({String nama, int jumlah}) hitungan(int soal) =>
      (nama: 'Kata terpasang:', jumlah: _soal[soal].arti.length);

  @override
  Widget tampilkan(int soal, Giliran giliran) =>
      _SoalPasang(judul: judul, babak: _soal[soal], giliran: giliran);
}

/// Satu kata dari kosakata, dengan pengingat artinya.
class _Kata {
  const _Kata({
    required this.id,
    required this.teks,
    required this.arti,
    required this.ingat,
  });

  final String id;
  final String teks;
  final String arti;
  final String ingat;
}

class _Babak {
  const _Babak({required this.id, required this.arti, required this.kata});

  factory _Babak.baca(Json json, Materi materi) {
    final Json ingat = json['ingat'];
    final semua = {
      for (final String id in json['arti'])
        id: _Kata(
          id: id,
          teks: materi.kosakata(id)['ar'],
          arti: materi.kosakata(id)['arti'][0]['arti'],
          ingat:
              ingat[id] ??
              (throw FormatException('Pengingat $id di ${json['id']} kosong')),
        ),
    };
    final kata = [...json['kata']];
    // Kalau kedua kolom berbeda, babaknya tidak akan pernah bisa selesai.
    if (semua.length != 5 ||
        kata.length != 5 ||
        !semua.keys.toSet().containsAll(kata) ||
        kata.toSet().length != 5) {
      throw FormatException('Kedua kolom ${json['id']} harus lima kata sama');
    }
    return _Babak(
      id: json['id'],
      arti: [...semua.values],
      kata: [for (final id in kata) semua[id]!],
    );
  }

  final String id;

  /// Kata yang sama di kedua kolom, dengan urutan berbeda.
  final List<_Kata> arti;
  final List<_Kata> kata;
}

/// Yang terakhir terjadi, untuk menentukan penjelasannya.
enum _Hasil { memilih, cocok, keliru, ragu }

class _SoalPasang extends StatefulWidget {
  const _SoalPasang({
    required this.judul,
    required this.babak,
    required this.giliran,
  });

  final String judul;
  final _Babak babak;
  final Giliran giliran;

  @override
  State<_SoalPasang> createState() => _SoalPasangState();
}

class _SoalPasangState extends State<_SoalPasang> {
  final _cocok = <_Kata>{};

  /// Yang keliru atau belum yakin, menurut urutan terjadinya.
  final _perluDiulang = <_Kata>{};

  _Kata? _arti;
  _Kata? _kata;
  _Hasil _hasil = _Hasil.memilih;

  bool get _habis => _cocok.length == widget.babak.kata.length;

  void _ketuk({_Kata? arti, _Kata? kata}) {
    // Setelah ada hasil, ketukan berikutnya memulai pasangan baru.
    if (_hasil == _Hasil.memilih) {
      arti ??= _arti;
      kata ??= _kata;
    }
    setState(() {
      _arti = arti;
      _kata = kata;
      _hasil = arti == null || kata == null
          ? _Hasil.memilih
          : arti == kata
          ? _Hasil.cocok
          : _Hasil.keliru;
    });
    if (_hasil == _Hasil.cocok) _pasangkan(kata!);
    if (_hasil == _Hasil.keliru) _catatKeliru(kata!);
  }

  /// Membuka pasangan yang sedang dicari, atau kata pertama yang belum
  /// terpasang.
  void _belumYakin() {
    final kata = [
      ?_kata,
      ?_arti,
      ...widget.babak.kata,
    ].firstWhere((k) => !_cocok.contains(k));
    setState(() {
      _arti = _kata = kata;
      _hasil = _Hasil.ragu;
    });
    _catatKeliru(kata);
    _pasangkan(kata);
  }

  void _catatKeliru(_Kata kata) {
    _perluDiulang.add(kata);
    widget.giliran.catatKata(kata.id);
  }

  void _pasangkan(_Kata kata) {
    setState(() => _cocok.add(kata));
    widget.giliran.maju(_cocok.length);
    // Babaknya tidak diulang, hanya katanya yang masuk ulangan.
    if (_habis) widget.giliran.jawab(benar: true);
  }

  @override
  Widget build(BuildContext context) {
    final _SoalPasang(:judul, :babak, :giliran) = widget;
    final (judulUmpan, isiUmpan) = _umpan();
    return KerangkaSoal(
      judul: judul,
      // Selama memilih, layarnya tidak bergerak supaya pasangannya bisa dicari.
      gulirKeUmpan: _hasil != _Hasil.memilih,
      isi: Column(
        spacing: 10,
        children: [
          for (final (i, arti) in babak.arti.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Expanded(child: _kartuArti(arti)),
                  Expanded(child: _kartuKata(babak.kata[i])),
                ],
              ),
            ),
        ],
      ),
      umpan: UmpanBalik(
        judul: judulUmpan,
        isi: isiUmpan,
        tandai: _hasil == _Hasil.memilih ? null : giliran.tandai,
      ),
      tombol: _habis
          ? Tombol(
              giliran.terakhir ? giliran.teksAkhir ?? 'Lanjut' : 'Lanjut',
              gaya: giliran.terakhir && giliran.putaran
                  ? GayaTombol.maju
                  : GayaTombol.utama,
              ketuk: giliran.lanjut,
            )
          : Tombol(
              'Saya belum yakin',
              gaya: GayaTombol.garis,
              ketuk: _belumYakin,
            ),
    );
  }

  (String, String) _umpan() {
    if (_habis) {
      final ulang = _perluDiulang.map((k) => k.teks).join('، ');
      return (
        'Semua terpasang',
        ulang.isEmpty
            // Di putaran, jadwal ulangnya tidak berubah.
            ? widget.giliran.putaran
                  ? 'Tidak ada yang keliru.'
                  : 'Tidak ada yang keliru. Kelima kata ini muncul lagi besok.'
            : 'Yang masih perlu diulang: $ulang. Muncul lagi besok.',
      );
    }
    return switch ((_hasil, _arti, _kata)) {
      (_Hasil.keliru, final arti?, final kata?) => (
        'Belum cocok',
        '${kata.teks} bukan ${arti.arti}. ${kata.ingat}',
      ),
      (_Hasil.cocok || _Hasil.ragu, _, final kata?) => (
        _hasil == _Hasil.cocok ? 'Cocok' : 'Tidak apa-apa',
        '${kata.teks} berarti ${kata.arti}. ${kata.ingat}',
      ),
      (_, _, final kata?) => ('Sekarang pasangannya', 'Apa arti ${kata.teks}?'),
      (_, final arti?, _) => (
        'Sekarang pasangannya',
        'Kata mana yang berarti ${arti.arti}?',
      ),
      _ => (
        'Ketuk satu kata',
        'Lalu ketuk artinya. Kalau ragu, ketuk tombol di bawah.',
      ),
    };
  }

  KeadaanPilihan _keadaan(_Kata kata, {required _Kata? dipilih}) =>
      _cocok.contains(kata)
      ? KeadaanPilihan.cocok
      : kata != dipilih
      ? KeadaanPilihan.biasa
      : _hasil == _Hasil.keliru
      ? KeadaanPilihan.keliru
      : KeadaanPilihan.dipilih;

  Widget _kartuArti(_Kata kata) {
    // Dengan huruf besar, setiap kata mendapat barisnya sendiri.
    final besar = MediaQuery.textScalerOf(context).scale(1) > 1.2;
    final arti = besar ? kata.arti.replaceAll(' ', '\n') : kata.arti;
    final tulisan = Text(arti, textAlign: TextAlign.center);
    return _kartu(
      _keadaan(kata, dipilih: _arti),
      ketuk: () => _ketuk(arti: kata),
      // Kata yang panjang mengecil, tidak dipenggal di tengah.
      child: arti.contains(' ')
          ? tulisan
          : FittedBox(fit: BoxFit.scaleDown, child: tulisan),
    );
  }

  Widget _kartuKata(_Kata kata) => _kartu(
    _keadaan(kata, dipilih: _kata),
    ketuk: () => _ketuk(kata: kata),
    arti: kata.arti,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: TeksArab([PotonganArab(kata.teks)], ukuran: 34, tinggi: 1.6),
    ),
  );

  Widget _kartu(
    KeadaanPilihan keadaan, {
    required VoidCallback ketuk,
    required Widget child,
    String? arti,
  }) => MergeSemantics(
    child: Semantics(
      selected: keadaan == KeadaanPilihan.dipilih,
      child: KartuPilihan(
        keadaan: keadaan,
        label: switch (keadaan) {
          KeadaanPilihan.keliru => 'Bukan',
          KeadaanPilihan.cocok => arti,
          _ => null,
        },
        labelRapat: arti != null,
        jarak: 8,
        ketuk: keadaan == KeadaanPilihan.cocok ? null : ketuk,
        child: child,
      ),
    ),
  );
}

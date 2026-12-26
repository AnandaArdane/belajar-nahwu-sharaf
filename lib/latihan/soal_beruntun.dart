import 'package:flutter/widgets.dart';

import '../komponen/kartu.dart';
import '../komponen/kerangka_soal.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';
import '../komponen/umpan_balik.dart';
import 'latihan.dart';

/// Soal dengan satu kartu dan beberapa pilihan, berupa arti atau kata Arab.
/// Dijawab sekali, lalu langsung dijelaskan.
class SoalBeruntun extends StatefulWidget {
  const SoalBeruntun({
    super.key,
    required this.judul,
    required this.kartu,
    required this.pilihan,
    required this.kunci,
    required this.benar,
    required this.keliru,
    required this.giliran,
    this.salah,
    this.arab = false,
  });

  final String judul;
  final Widget kartu;
  final List<String> pilihan;

  /// Nomor pilihan yang benar, mulai dari 0.
  final int kunci;

  /// Penjelasan setelah dijawab benar.
  final String benar;

  /// Penjelasan setelah dijawab keliru atau belum yakin.
  final String keliru;
  final Giliran giliran;

  /// Kalimat sebelum [keliru] untuk setiap pilihan yang keliru, misalnya arti
  /// kata yang dipilih.
  final List<String>? salah;

  /// Pilihannya kata Arab, bukan arti.
  final bool arab;

  @override
  State<SoalBeruntun> createState() => _SoalBeruntunState();
}

class _SoalBeruntunState extends State<SoalBeruntun> {
  bool _dijawab = false;

  /// Tetap kosong kalau pengguna belum yakin.
  int? _pilih;

  bool get _benar => _pilih == widget.kunci;

  String get _penjelasan => _benar
      ? widget.benar
      : [
          if (_pilih case final pilih?) ?widget.salah?[pilih],
          widget.keliru,
        ].join(' ');

  void _jawab(int? pilih) {
    setState(() {
      _dijawab = true;
      _pilih = pilih;
    });
    widget.giliran.jawab(benar: _benar);
  }

  @override
  Widget build(BuildContext context) {
    final Giliran(:terakhir, :teksAkhir, :lanjut, :tandai, :putaran, :diulang) =
        widget.giliran;
    return KerangkaSoal(
      judul: widget.judul,
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          widget.kartu,
          Semantics(
            container: true,
            label: widget.arab ? 'Pilihan kata Arab' : 'Pilihan arti',
            explicitChildNodes: true,
            child: _pilihan(),
          ),
        ],
      ),
      umpan: _dijawab
          ? UmpanBalik(
              judul: _benar
                  ? 'Benar'
                  : _pilih == null
                  ? 'Tidak apa-apa'
                  : 'Belum tepat',
              isi: _penjelasan,
              tandai: tandai,
            )
          : UmpanBalik(
              judul: putaran && diulang
                  ? 'Coba sekali lagi'
                  : widget.arab
                  ? 'Pilih satu kata'
                  : 'Pilih satu arti',
              isi: widget.giliran.petunjuk(
                'Kalau ragu, jangan menebak. Ketuk tombol di bawah.',
              ),
            ),
      tombol: !_dijawab
          ? Tombol(
              'Saya belum yakin',
              gaya: GayaTombol.garis,
              ketuk: () => _jawab(null),
            )
          : _benar && terakhir && teksAkhir != null
          ? Tombol(teksAkhir, gaya: GayaTombol.maju, ketuk: lanjut)
          : Tombol('Lanjut', ketuk: lanjut),
    );
  }

  Widget _pilihan() {
    const kolom = 2;
    return Column(
      spacing: 10,
      children: [
        for (var awal = 0; awal < widget.pilihan.length; awal += kolom)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                for (var i = awal; i < awal + kolom; i++)
                  Expanded(
                    child: i < widget.pilihan.length
                        ? _satuPilihan(i)
                        : const SizedBox(),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _satuPilihan(int i) {
    final (keadaan, label) = !_dijawab
        ? (KeadaanPilihan.biasa, null)
        : i == widget.kunci
        ? (KeadaanPilihan.benar, _benar ? 'Benar' : 'Ini jawabannya')
        : i == _pilih
        ? (KeadaanPilihan.keliru, 'Bukan')
        : (KeadaanPilihan.biasa, null);
    return KartuPilihan(
      keadaan: keadaan,
      label: label,
      tinggi: widget.arab ? 92 : 84,
      ketuk: _dijawab ? null : () => _jawab(i),
      child: widget.arab
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: TeksArab(
                [PotonganArab(widget.pilihan[i])],
                ukuran: 34,
                tinggi: 1.5,
              ),
            )
          : Text(widget.pilihan[i]),
    );
  }
}

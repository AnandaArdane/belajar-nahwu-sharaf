import 'package:material_ui/material_ui.dart';

import '../data/jadwal_ulang.dart';
import '../data/tanda.dart';
import '../gaya/warna.dart';
import '../komponen/kepala_latihan.dart';
import '../komponen/kepala_ungu.dart';
import '../latihan/antrean.dart';
import '../latihan/latihan.dart';

/// Menjalankan [latihan] satu per satu sampai semua soalnya dijawab benar.
class LayarLatihan extends StatefulWidget {
  const LayarLatihan(
    this.latihan, {
    super.key,
    this.materi,
    required this.keluar,
    required this.selesai,
    this.dijawab,
    this.kataKeliru,
    this.putaran = false,
    this.diajarkan,
    this.teksAkhir,
    this.tandai,
  }) : assert(latihan.length > 0);

  final List<Latihan> latihan;

  /// Materi semua soalnya. Yang dipakai lebih dulu [Latihan.materiSoal].
  final String? materi;

  final VoidCallback keluar;

  /// Dipanggil setelah soal terakhir, dengan id soal yang pernah keliru. Kata
  /// yang keliru ditulis seperti "kata:kitab".
  final ValueChanged<Set<String>> selesai;

  /// Dipanggil setiap kali sebuah soal dijawab, dengan id-nya. Soal yang diulang
  /// dilaporkan lagi.
  final void Function(String id, {required bool benar})? dijawab;

  /// Dipanggil setiap kali ada kata yang keliru di dalam satu soal, dengan id
  /// seperti "kata:kitab".
  final ValueChanged<String>? kataKeliru;

  /// Lihat [Giliran.putaran].
  final bool putaran;

  /// Lihat [Giliran.diajarkan].
  final bool Function(String pelajaran)? diajarkan;

  /// Lihat [Giliran.teksAkhir].
  final String? teksAkhir;

  /// Menandai soal yang meragukan. Kalau kosong, tombolnya tidak ada.
  final Penanda? tandai;

  @override
  State<LayarLatihan> createState() => _LayarLatihanState();
}

class _LayarLatihanState extends State<LayarLatihan> {
  final _keliru = <String>{};
  int _ke = 0;
  late Antrean _antrean = _mulai();

  /// Nomor giliran, supaya soal yang diulang tidak membawa jawaban lamanya.
  int _giliran = 0;

  /// Hasil soal yang sekarang. Kosong selama belum dijawab.
  bool? _benar;

  /// Soal yang sekarang tidak perlu diulang, lihat [Giliran.jawab].
  bool _tuntas = false;

  /// Lihat [Giliran.maju].
  int _maju = 0;

  bool _selesai = false;

  Latihan get _latihan => widget.latihan[_ke];

  Antrean _mulai() => Antrean(_latihan.idSoal.length);

  void _jawab({required bool benar, bool tuntas = false}) {
    if (_benar != null) return;
    widget.dijawab?.call(_latihan.idSoal[_antrean.sekarang], benar: benar);
    setState(() {
      _benar = benar;
      _tuntas = benar || tuntas;
    });
  }

  void _catatSoal() {
    if (_benar == false) _keliru.add(_latihan.idSoal[_antrean.sekarang]);
  }

  void _catatKata(String kata) {
    final id = idUlangKata(kata);
    _keliru.add(id);
    widget.kataKeliru?.call(id);
  }

  void _ulang() {
    if (_selesai) return;
    _catatSoal();
    setState(() {
      _mulaiGiliran();
    });
  }

  void _mulaiGiliran() {
    _giliran++;
    _benar = null;
    _tuntas = false;
    _maju = 0;
  }

  void _lanjut() {
    if (_benar == null || _selesai) return;
    _catatSoal();
    if (_tuntas && _antrean.terakhir && _ke == widget.latihan.length - 1) {
      // Soal terakhir tetap tampil sampai layar berikutnya dibuka.
      _selesai = true;
      widget.selesai(_keliru);
      return;
    }
    setState(() {
      _antrean.lanjut(benar: _tuntas);
      if (_antrean.habis) {
        _ke++;
        _antrean = _mulai();
      }
      _mulaiGiliran();
    });
  }

  /// Satu latihan dihitung per soal, atau per bagian kalau soalnya hanya satu.
  /// Beberapa latihan dihitung per latihan.
  ({String nama, int maju, int dari}) get _kemajuan {
    if (widget.latihan.length > 1) {
      return (nama: 'Latihan', maju: _ke + 1, dari: widget.latihan.length);
    }
    if (_antrean.jumlah == 1) {
      if (_latihan.hitungan(0) case (:final nama, :final jumlah)) {
        return (nama: nama, maju: _maju, dari: jumlah);
      }
    }
    return (
      nama: 'Soal selesai:',
      maju: _antrean.selesai + (_tuntas ? 1 : 0),
      dari: _antrean.jumlah,
    );
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: _latihan.kepalaUnguSoal(_antrean.sekarang)
        ? gayaBarUngu
        : gayaBarTerang,
    child: _layar(),
  );

  Widget _layar() {
    final (:nama, :maju, :dari) = _kemajuan;
    final soal = _antrean.sekarang;
    final ungu = _latihan.kepalaUnguSoal(soal);
    return Scaffold(
      backgroundColor: ungu ? Warna.ungu : null,
      // Jarak bawahnya diurus tampilan soal, supaya panelnya sampai ke tepi layar.
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            KepalaLatihan(
              materi: _latihan.materiSoal(soal) ?? widget.materi,
              nama: nama,
              maju: maju,
              dari: dari,
              keluar: widget.keluar,
              ungu: ungu,
            ),
            Expanded(
              child: KeyedSubtree(
                key: ValueKey(_giliran),
                child: _latihan.tampilkan(
                  soal,
                  Giliran(
                    terakhir: _antrean.terakhir,
                    teksAkhir: _ke == widget.latihan.length - 1
                        ? widget.teksAkhir
                        : null,
                    jawab: _jawab,
                    lanjut: _lanjut,
                    ulang: _ulang,
                    maju: (jumlah) => setState(() => _maju = jumlah),
                    catatKata: _catatKata,
                    putaran: widget.putaran,
                    diajarkan: widget.diajarkan,
                    diulang: _antrean.keliru.contains(soal),
                    tandai: widget.tandai?.soal(
                      _latihan.idSoal[soal],
                      _latihan.kataSoal(soal),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

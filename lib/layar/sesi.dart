import 'package:material_ui/material_ui.dart';

import '../data/kemajuan.dart';
import '../data/pelajaran.dart';
import '../data/sesi.dart';
import 'cek_paham.dart';
import 'latihan.dart';
import 'penjelasan.dart';
import 'ringkasan.dart';

/// Menjalankan satu sesi: penjelasan dan cek paham setiap pelajarannya, lalu
/// ringkasan, lalu latihan.
class LayarSesi extends StatefulWidget {
  const LayarSesi(
    this.sesi, {
    super.key,
    required this.kemajuan,
    required this.keluar,
  });

  final Sesi sesi;
  final Kemajuan kemajuan;

  /// Dipanggil dari tombol silang, dan setelah bagian terakhir selesai.
  final VoidCallback keluar;

  @override
  State<LayarSesi> createState() => _LayarSesiState();
}

sealed class _Bagian {
  const _Bagian();
}

class _Penjelasan extends _Bagian {
  const _Penjelasan(this.pelajaran);

  final Pelajaran pelajaran;
}

class _Cek extends _Bagian {
  const _Cek(this.pelajaran);

  final Pelajaran pelajaran;
}

class _Ringkasan extends _Bagian {
  const _Ringkasan(this.isi);

  final Ringkasan isi;
}

class _Latihan extends _Bagian {
  const _Latihan();
}

class _LayarSesiState extends State<LayarSesi> {
  late final List<_Bagian> _bagian = [
    for (final p in widget.sesi.pelajaran) ...[_Penjelasan(p), _Cek(p)],
    if (widget.sesi.ringkasan case final isi?) _Ringkasan(isi),
    if (widget.sesi.latihan.isNotEmpty) const _Latihan(),
  ];
  late int _ke = _mulai();

  /// Bagian pertama yang belum selesai. Sesi yang sudah selesai diulang dari
  /// awal.
  int _mulai() {
    final LayarSesi(:sesi, :kemajuan) = widget;
    if (sesi.sudahSelesai(kemajuan)) return 0;
    final ke = _bagian.indexWhere(
      (b) => switch (b) {
        _Penjelasan(:final pelajaran) => !kemajuan.sudahLulus(pelajaran.id),
        _Cek() => false,
        _Ringkasan() || _Latihan() => true,
      },
    );
    return ke < 0 ? 0 : ke;
  }

  void _buka(int ke) =>
      ke < _bagian.length ? setState(() => _ke = ke) : widget.keluar();

  void _lanjut() => _buka(_ke + 1);

  /// Tulisan tombol yang membuka bagian sesudah ini.
  String get _namaLanjut => switch (_bagian.elementAtOrNull(_ke + 1)) {
    _Penjelasan(:final pelajaran) => switch (pelajaran.sebutan) {
      final sebutan? => 'Lanjut ke $sebutan',
      null => 'Lanjut',
    },
    _Ringkasan() => 'Lihat ringkasan',
    _Latihan() => 'Mulai latihan',
    _Cek() || null => 'Selesai',
  };

  @override
  Widget build(BuildContext context) {
    final LayarSesi(:sesi, :kemajuan, :keluar) = widget;
    final letak = (
      ke: _ke + 1,
      // Latihan punya hitungannya sendiri.
      dari: _bagian.where((b) => b is! _Latihan).length,
    );
    return KeyedSubtree(
      key: ValueKey(_ke),
      child: switch (_bagian[_ke]) {
        _Penjelasan(:final pelajaran) => LayarPenjelasan(
          pelajaran,
          bagian: letak,
          keluar: keluar,
          cek: _lanjut,
        ),
        _Cek(:final pelajaran) => LayarCekPaham(
          pelajaran,
          bagian: letak,
          keluar: keluar,
          bacaLagi: () => _buka(_ke - 1),
          namaLanjut: _namaLanjut,
          lulus: () => kemajuan.catatLulus(pelajaran.id),
          lanjut: _lanjut,
        ),
        _Ringkasan(:final isi) => LayarRingkasan(
          isi,
          warna: sesi.pelajaran.last.warna,
          bagian: letak,
          keluar: keluar,
          bacaLagi: () => _buka(0),
          namaLanjut: _namaLanjut,
          lanjut: _lanjut,
        ),
        _Latihan() => LayarLatihan(
          sesi.latihan,
          keluar: keluar,
          selesai: (keliru) {
            kemajuan.catatLatihan(sesi.idLatihan, keliru);
            _lanjut();
          },
        ),
      },
    );
  }
}

import 'package:flutter/widgets.dart';

import '../gaya/warna.dart';
import 'garis_putus.dart';
import 'ikon.dart';

/// Kotak kecil penanda keadaan satu hari atau satu pelajaran.
class KotakTanda extends StatelessWidget {
  const KotakTanda({
    super.key,
    this.ukuran = 34,
    this.latar,
    this.tepi = BorderSide.none,
    this.putus = false,
    this.child,
  });

  /// Kotak kuning bercentang.
  const KotakTanda.selesai({super.key, this.ukuran = 34})
    : latar = Warna.kuning,
      tepi = BorderSide.none,
      putus = false,
      child = const Ikon(
        GambarIkon.centang,
        ukuran: 18,
        tebal: 3,
        warna: Warna.ungu,
      );

  final double ukuran;
  final Color? latar;
  final BorderSide tepi;

  /// Tepinya garis putus-putus, bukan [tepi].
  final bool putus;
  final Widget? child;

  static const _lengkung = 10.0;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: putus
          ? const GarisPutus(tebal: 2, lengkung: _lengkung)
          : null,
      child: Container(
        width: ukuran,
        height: ukuran,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: latar,
          borderRadius: BorderRadius.circular(_lengkung),
          border: Border.fromBorderSide(tepi),
        ),
        child: child,
      ),
    );
  }
}

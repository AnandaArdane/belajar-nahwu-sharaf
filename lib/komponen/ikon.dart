import 'package:flutter/widgets.dart';

/// Ikon garis dari desain. Titiknya disalin dari `path` di berkas desain, kotak 24 × 24.
enum GambarIkon {
  panahKanan([
    [Offset(9, 5), Offset(16, 12), Offset(9, 19)],
  ]),
  panahKiri([
    [Offset(15, 5), Offset(8, 12), Offset(15, 19)],
  ]),
  silang([
    [Offset(6, 6), Offset(18, 18)],
    [Offset(18, 6), Offset(6, 18)],
  ]),
  centang([
    [Offset(5, 13), Offset(10, 18), Offset(20, 7)],
  ]),
  bendera([
    [
      Offset(6, 21),
      Offset(6, 4),
      Offset(17, 4),
      Offset(15, 8),
      Offset(17, 12),
      Offset(6, 12),
    ],
  ]),
  ulang(
    [
      [Offset(4, 4), Offset(4, 8), Offset(8, 8)],
    ],
    busur: (dari: Offset(4, 12), ke: Offset(7, 5.8), jari: 8),
  );

  const GambarIkon(this.garis, {this.busur});

  final List<List<Offset>> garis;

  /// Lengkungan yang lebih dari setengah lingkaran, berlawanan arah jarum jam.
  final ({Offset dari, Offset ke, double jari})? busur;
}

/// Warnanya mengikuti [IconTheme] kalau [warna] kosong.
class Ikon extends StatelessWidget {
  const Ikon(
    this.gambar, {
    super.key,
    this.ukuran = 24,
    this.tebal = 2.5,
    this.warna,
  });

  final GambarIkon gambar;
  final double ukuran;

  /// Sama dengan `stroke-width` di desain, dalam kotak 24 × 24.
  final double tebal;
  final Color? warna;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(ukuran),
      painter: _PelukisIkon(
        gambar,
        tebal,
        warna ?? IconTheme.of(context).color!,
      ),
    );
  }
}

class _PelukisIkon extends CustomPainter {
  const _PelukisIkon(this.gambar, this.tebal, this.warna);

  final GambarIkon gambar;
  final double tebal;
  final Color warna;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final kuas = Paint()
      ..color = warna
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final titik in gambar.garis) {
      canvas.drawPath(Path()..addPolygon(titik, false), kuas);
    }
    if (gambar.busur case (:final dari, :final ke, :final jari)) {
      canvas.drawPath(
        Path()
          ..moveTo(dari.dx, dari.dy)
          ..arcToPoint(
            ke,
            radius: Radius.circular(jari),
            largeArc: true,
            clockwise: false,
          ),
        kuas,
      );
    }
  }

  @override
  bool shouldRepaint(_PelukisIkon lama) =>
      gambar != lama.gambar || tebal != lama.tebal || warna != lama.warna;
}

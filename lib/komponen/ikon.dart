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
  ),
  gembok([], kotak: [(Rect.fromLTWH(5, 11, 14, 10), 2)], lengkung: _telinga),
  keterangan(
    [
      [Offset(12, 11), Offset(12, 16)],
      [Offset(12, 7.5), Offset(12, 7.51)],
    ],
    lingkaran: [(Offset(12, 12), 9)],
  ),
  beranda([
    [
      Offset(4, 11),
      Offset(12, 4),
      Offset(20, 11),
      Offset(20, 20),
      Offset(4, 20),
      Offset(4, 11),
    ],
  ]),
  jalur(
    [],
    lingkaran: [(Offset(6, 20), 1.5), (Offset(19, 20), 1.5)],
    lengkung: _liku,
  ),
  latihan(
    [
      [
        Offset(7.5, 13.5),
        Offset(11, 17),
        Offset(7.5, 20.5),
        Offset(4, 17),
        Offset(7.5, 13.5),
      ],
      [Offset(14, 17), Offset(20, 17)],
      [Offset(17, 14), Offset(17, 20)],
    ],
    kotak: [(Rect.fromLTWH(4, 4, 7, 7), 1)],
    lingkaran: [(Offset(16.5, 7.5), 3.5)],
  ),
  kosakata([
    [Offset(9, 10), Offset(15, 10)],
    [Offset(9, 14), Offset(13, 14)],
  ], lengkung: _buku);

  const GambarIkon(
    this.garis, {
    this.busur,
    this.kotak = const [],
    this.lingkaran = const [],
    this.lengkung,
  });

  final List<List<Offset>> garis;

  /// Lengkungan yang lebih dari setengah lingkaran, berlawanan arah jarum jam.
  final ({Offset dari, Offset ke, double jari})? busur;

  /// Kotak dan jari-jari sudutnya.
  final List<(Rect, double)> kotak;

  /// Titik tengah dan jari-jarinya.
  final List<(Offset, double)> lingkaran;

  /// Garis yang memuat lengkungan seperempat lingkaran.
  final void Function(Path)? lengkung;
}

const _empat = Radius.circular(4);

void _telinga(Path path) => path
  ..moveTo(8, 11)
  ..lineTo(8, 8)
  ..arcToPoint(const Offset(16, 8), radius: _empat)
  ..lineTo(16, 11);

void _liku(Path path) => path
  ..moveTo(6, 20)
  ..lineTo(6, 8)
  ..arcToPoint(const Offset(14, 8), radius: _empat)
  ..lineTo(14, 16)
  ..arcToPoint(const Offset(18, 20), radius: _empat, clockwise: false);

void _buku(Path path) => path
  ..moveTo(5, 5)
  ..lineTo(15, 5)
  ..arcToPoint(const Offset(19, 9), radius: _empat)
  ..lineTo(19, 19)
  ..lineTo(9, 19)
  ..arcToPoint(const Offset(5, 15), radius: _empat)
  ..close();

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
    for (final (kotak, jari) in gambar.kotak) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(kotak, Radius.circular(jari)),
        kuas,
      );
    }
    for (final (tengah, jari) in gambar.lingkaran) {
      canvas.drawCircle(tengah, jari, kuas);
    }
    if (gambar.lengkung case final lengkung?) {
      final path = Path();
      lengkung(path);
      canvas.drawPath(path, kuas);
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

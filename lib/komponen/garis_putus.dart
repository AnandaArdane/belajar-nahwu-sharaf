import 'package:flutter/widgets.dart';

import '../gaya/warna.dart';

/// Sama dengan `border: … dashed` di desain.
class GarisPutus extends CustomPainter {
  const GarisPutus({
    required this.tebal,
    required this.lengkung,
    this.warna = Warna.garisPudar,
  });

  final double tebal;

  /// Sama dengan `border-radius` di desain, diukur dari tepi luar.
  final double lengkung;

  final Color warna;

  @override
  void paint(Canvas canvas, Size size) {
    final luar = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(lengkung),
    );
    // Peramban membulatkan setengah tebalnya ke bawah, lalu memotong garis yang
    // lebih lebar menjadi setebal tepinya.
    final RRect(:left, :top, :right, :bottom, tlRadius: jari) = luar.deflate(
      (tebal / 2).floorToDouble(),
    );
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRRect(luar)
        ..addRRect(luar.deflate(tebal)),
    );
    final kuas = Paint()
      ..color = warna
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal * 2;
    // Dimulai dari ujung kiri sisi atas dan searah jarum jam, seperti peramban.
    final tepi = Path()
      ..moveTo(left + jari.x, top)
      ..lineTo(right - jari.x, top)
      ..arcToPoint(Offset(right, top + jari.y), radius: jari)
      ..lineTo(right, bottom - jari.y)
      ..arcToPoint(Offset(right - jari.x, bottom), radius: jari)
      ..lineTo(left + jari.x, bottom)
      ..arcToPoint(Offset(left, bottom - jari.y), radius: jari)
      ..lineTo(left, top + jari.y)
      ..arcToPoint(Offset(left + jari.x, top), radius: jari)
      ..close();
    for (final garis in tepi.computeMetrics()) {
      // Panjang garisnya tetap. Jaraknya disesuaikan supaya ujungnya bertemu.
      final panjang = tebal * 2;
      final langkah = garis.length / (garis.length / (panjang + tebal)).round();
      for (var awal = 0.0; awal < garis.length - 1; awal += langkah) {
        canvas.drawPath(garis.extractPath(awal, awal + panjang), kuas);
      }
    }
  }

  @override
  bool shouldRepaint(GarisPutus lama) =>
      tebal != lama.tebal || lengkung != lama.lengkung || warna != lama.warna;
}

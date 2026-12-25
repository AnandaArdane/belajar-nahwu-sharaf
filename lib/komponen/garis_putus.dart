import 'package:flutter/widgets.dart';

import '../gaya/warna.dart';

/// Sama dengan `border: … dashed` di desain.
class GarisPutus extends CustomPainter {
  const GarisPutus({required this.tebal, required this.lengkung});

  final double tebal;

  /// Sama dengan `border-radius` di desain, diukur dari tepi luar.
  final double lengkung;

  @override
  void paint(Canvas canvas, Size size) {
    final kuas = Paint()
      ..color = Warna.garisPudar
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal;
    final kotak = (Offset.zero & size).deflate(tebal / 2);
    final jari = Radius.circular(lengkung - tebal / 2);
    // Dimulai dari ujung kiri sisi atas dan searah jarum jam, seperti peramban.
    final tepi = Path()
      ..moveTo(kotak.left + jari.x, kotak.top)
      ..lineTo(kotak.right - jari.x, kotak.top)
      ..arcToPoint(Offset(kotak.right, kotak.top + jari.y), radius: jari)
      ..lineTo(kotak.right, kotak.bottom - jari.y)
      ..arcToPoint(Offset(kotak.right - jari.x, kotak.bottom), radius: jari)
      ..lineTo(kotak.left + jari.x, kotak.bottom)
      ..arcToPoint(Offset(kotak.left, kotak.bottom - jari.y), radius: jari)
      ..lineTo(kotak.left, kotak.top + jari.y)
      ..arcToPoint(Offset(kotak.left + jari.x, kotak.top), radius: jari)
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
      tebal != lama.tebal || lengkung != lama.lengkung;
}

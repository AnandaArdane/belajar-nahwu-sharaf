import 'package:material_ui/material_ui.dart';

import '../gaya/warna.dart';

/// Warna sampul dan gambarnya, sama dengan di desain.
const _sampul = [
  (Warna.ungu, Warna.garisKeliru),
  (Warna.isimPudar, Warna.isimPanel),
  (Warna.pudar, Warna.unguSedang),
  (Warna.isimPanel, Warna.isimPudar),
  (Warna.lembut, Warna.tintaRedup),
  (Warna.unguSedang, Warna.garisPudar),
];

/// Kitab yang bisa diambil. Yang [berpita] adalah yang sudah dipilih.
class TombolKitab extends StatelessWidget {
  const TombolKitab(
    this.nomor, {
    super.key,
    required this.berpita,
    required this.ketuk,
  });

  final int nomor;
  final bool berpita;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: ketuk != null,
    label: 'Kitab ${nomor + 1}${berpita ? ', berpita kuning' : ''}',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: ketuk,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: CustomPaint(
            size: const Size(78, 104),
            painter: _Kitab(nomor, berpita: berpita),
          ),
        ),
      ),
    ),
  );
}

class _Kitab extends CustomPainter {
  const _Kitab(this.nomor, {required this.berpita});

  final int nomor;
  final bool berpita;

  @override
  void paint(Canvas canvas, Size size) {
    final (warna, gambar) = _sampul[nomor % _sampul.length];
    const lengkung = Radius.circular(7);
    void kotak(double x, double y, Color warna) => canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 68, 96), lengkung),
      Paint()..color = warna,
    );
    // Lembarannya mengintip di belakang sampul.
    kotak(6, 6, Warna.latar);
    kotak(4, 2, warna);

    final garis = Paint()
      ..color = gambar
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawLine(const Offset(15, 2), const Offset(15, 98), garis);
    garis
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (nomor % 3) {
      case 0:
        canvas.drawPath(
          Path()
            ..moveTo(42, 38)
            ..lineTo(54, 52)
            ..lineTo(42, 66)
            ..lineTo(30, 52)
            ..close(),
          garis,
        );
      case 1:
        canvas.drawCircle(const Offset(42, 52), 12, garis);
      case _:
        for (final y in [40.0, 52.0, 64.0]) {
          canvas.drawLine(Offset(30, y), Offset(54, y), garis);
        }
    }

    if (berpita) {
      canvas.drawPath(
        Path()
          ..moveTo(54, 0)
          ..lineTo(67, 0)
          ..lineTo(67, 34)
          ..lineTo(60.5, 27)
          ..lineTo(54, 34)
          ..close(),
        Paint()..color = Warna.kuning,
      );
    }
  }

  @override
  bool shouldRepaint(_Kitab lama) =>
      nomor != lama.nomor || berpita != lama.berpita;
}

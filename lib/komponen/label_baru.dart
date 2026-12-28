import 'package:flutter/widgets.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';

/// Tanda kata yang baru diajarkan di pelajaran ini.
class LabelBaru extends StatelessWidget {
  const LabelBaru({super.key, required this.jenis});

  /// Kartu tempat labelnya.
  final JenisKartu jenis;

  /// Jarak tulisan dari tepi kiri dan kanan label.
  static const jarakSisi = 9.0;
  static final tulisan = TextSpan(
    text: 'Baru',
    semanticsLabel: 'Kata baru',
    style: Huruf.label.copyWith(height: 18 / 13),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: jarakSisi, vertical: 2),
      decoration: BoxDecoration(
        color: jenis.terang ? Warna.ungu : Warna.pudar,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text.rich(
        tulisan,
        style: TextStyle(color: jenis.terang ? Warna.latar : Warna.ungu),
      ),
    );
  }
}

/// [child] dengan [LabelBaru] di kiri atasnya kalau [baru].
class DenganLabelBaru extends StatelessWidget {
  const DenganLabelBaru({
    super.key,
    required this.baru,
    required this.jenis,
    required this.tepi,
    required this.child,
  });

  final bool baru;
  final JenisKartu jenis;

  /// Jarak label dari tepi kiri dan atas [child].
  final double tepi;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!baru) return child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned(
          top: tepi,
          left: tepi,
          child: LabelBaru(jenis: jenis),
        ),
      ],
    );
  }
}

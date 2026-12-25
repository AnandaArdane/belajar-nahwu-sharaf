import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../gaya/warna.dart';

/// Ikon jam dan baterai di atas latar terang atau ungu.
const gayaBarTerang = SystemUiOverlayStyle.dark;
const gayaBarUngu = SystemUiOverlayStyle.light;

/// Bagian atas layar yang ungu sampai ke belakang jam dan baterai.
class KepalaUngu extends StatelessWidget {
  const KepalaUngu({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: gayaBarUngu,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Warna.ungu,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            // Di desain 26. Flutter membulatkan tinggi baris di bawahnya ke atas.
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
            child: child,
          ),
        ),
      ),
    );
  }
}

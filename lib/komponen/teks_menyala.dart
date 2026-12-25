import 'package:flutter/widgets.dart';

import '../gaya/warna.dart';
import 'teks_arab.dart';

/// Kata-kata surah di atas latar ungu. Kata yang sudah dipelajari kuning.
class TeksMenyala extends StatelessWidget {
  const TeksMenyala(
    this.kata, {
    super.key,
    required this.menyala,
    this.baru = const {},
    this.tinggi = 1.95,
  });

  final List<String> kata;

  /// Nomor [kata] yang menyala, mulai dari 0.
  final Set<int> menyala;

  /// Yang baru menyala, ditandai dengan latar kuning.
  final Set<int> baru;

  /// Tinggi baris.
  final double tinggi;

  static const _ukuran = 24.0;

  @override
  Widget build(BuildContext context) {
    TextSpan tulisan(String teks, double tinggi, Color warna) => susunTeksArab(
      [PotonganArab(teks)],
      ukuran: _ukuran,
      tinggi: tinggi,
      tebal: FontWeight.w500,
      warna: warna,
    );
    return Text.rich(
      TextSpan(
        style: tulisan('', tinggi, Warna.garisPudar).style,
        children: [
          for (final (i, teks) in kata.indexed) ...[
            if (i > 0) const TextSpan(text: ' '),
            if (baru.contains(i))
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Warna.kuning,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(5, 0, 5, 9),
                    child: Text.rich(
                      tulisan(teks, 1.6, Warna.ungu),
                      textDirection: TextDirection.rtl,
                      // Ukurannya sudah diperbesar oleh teks di luarnya.
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ),
              )
            else
              tulisan(
                teks,
                tinggi,
                menyala.contains(i) ? Warna.kuning : Warna.garisPudar,
              ),
          ],
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      locale: const Locale('ar'),
    );
  }
}

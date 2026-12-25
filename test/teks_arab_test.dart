import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'contoh_teks_arab.dart';
import 'muat_huruf.dart';

void main() {
  setUpAll(muatHuruf);

  testWidgets('huruf berwarna dan harakat di halaman uji', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(390, 1640) * 2;
    addTearDown(tester.view.reset);

    final data = File('test/data/teks_arab.json').readAsStringSync();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topCenter,
          child: ContohTeksArab(jsonDecode(data)),
        ),
      ),
    );

    await expectLater(
      find.byType(ContohTeksArab),
      matchesGoldenFile('gambar/teks_arab.png'),
    );
  });
}

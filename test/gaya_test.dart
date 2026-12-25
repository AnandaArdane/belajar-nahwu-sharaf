import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'contoh_gaya.dart';
import 'muat_huruf.dart';

void main() {
  setUpAll(muatHuruf);

  final data = jsonDecode(File('test/data/gaya.json').readAsStringSync());

  Future<void> pasang(
    WidgetTester tester,
    Size ukuran, {
    double skala = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: Scaffold(body: SingleChildScrollView(child: ContohGaya(data))),
      ),
    );
  }

  testWidgets('warna, huruf, tombol, dan kartu di satu layar', (tester) async {
    await pasang(tester, const Size(390, 2400));

    await expectLater(
      find.byType(ContohGaya),
      matchesGoldenFile('gambar/gaya.png'),
    );
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('tetap muat di layar kecil dengan huruf besar', (tester) async {
    await pasang(tester, const Size(320, 568), skala: 1.5);

    expect(
      tester.getSize(find.widgetWithText(Tombol, 'Mulai sesi')).height,
      greaterThanOrEqualTo(56),
    );
  });

  testWidgets('tombol dan pilihan bisa diketuk hanya kalau aktif', (
    tester,
  ) async {
    var ketukan = 0;
    Widget layar(VoidCallback? ketuk) => MaterialApp(
      theme: temaAplikasi,
      home: Scaffold(
        body: Column(
          children: [
            Tombol('tombol', ketuk: ketuk),
            KartuPilihan(ketuk: ketuk, child: const Text('pilihan')),
          ],
        ),
      ),
    );

    await tester.pumpWidget(layar(() => ketukan++));
    await tester.tap(find.text('tombol'));
    await tester.tap(find.text('pilihan'));
    expect(ketukan, 2);

    await tester.pumpWidget(layar(null));
    await tester.tap(find.text('tombol'), warnIfMissed: false);
    await tester.tap(find.text('pilihan'), warnIfMissed: false);
    expect(ketukan, 2);
  });
}

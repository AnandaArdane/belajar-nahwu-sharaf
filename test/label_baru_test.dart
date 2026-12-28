import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/label_baru.dart';
import 'package:belajar_nahwu_sharaf/layar/penjelasan.dart';
import 'package:belajar_nahwu_sharaf/layar/ringkasan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';

void main() {
  setUpAll(muatHuruf);

  final materi = materiUji();
  Pelajaran baca(String id) =>
      Pelajaran.baca(bacaJson('data/pelajaran/$id.json'), materi);

  Future<void> pasang(
    WidgetTester tester,
    Widget layar, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: layar,
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget penjelasan(Pelajaran p) =>
      LayarPenjelasan(p, bagian: (ke: 1, dari: 3), keluar: () {}, cek: () {});

  Widget ringkasan(Pelajaran p) => LayarRingkasan(
    p.ringkasan!,
    materi: p.pendek,
    warna: p.warna,
    bagian: (ke: 3, dari: 3),
    keluar: () {},
    bacaLagi: () {},
    namaLanjut: 'Mulai latihan',
    lanjut: () {},
  );

  Future<void> langkah(WidgetTester tester, int ke) async {
    for (var i = 0; i < ke; i++) {
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('sama dengan desain', (tester) async {
    await pasang(tester, ringkasan(baca('1.2')));
    await expectLater(
      find.byType(LayarRingkasan),
      matchesGoldenFile('golden/BaruA.png'),
    );
    await pasang(tester, penjelasan(baca('1.2')));
    await langkah(tester, 2);
    await expectLater(
      find.byType(LayarPenjelasan),
      matchesGoldenFile('golden/BaruJelas.png'),
    );
  });

  // Letaknya dari pola-layar.md, karena belum digambar di desain.
  testWidgets('label di kiri atas kartu satu kata', (tester) async {
    for (final (ke, nama) in [(0, 'kata'), (2, 'geser')]) {
      await pasang(tester, penjelasan(baca('1.1')));
      await langkah(tester, ke);
      expect(find.byType(LabelBaru), findsOneWidget);
      await expectLater(
        find.byType(LayarPenjelasan),
        matchesGoldenFile('gambar/label_baru_$nama.png'),
      );
    }
  });

  testWidgets('label tidak menurunkan kata Arabnya', (tester) async {
    await pasang(tester, penjelasan(baca('1.2')));
    await langkah(tester, 1);
    await expectLater(
      find.byType(LayarPenjelasan),
      matchesGoldenFile('gambar/label_baru_panjang.png'),
    );
  });

  test('hanya kosakata pelajaran yang sedang dibuka yang baru', () {
    final p = baca('1.2');
    final baris = (p.langkah[2].visual as VisualDaftar).baris;
    // Yang kedua kata dari ayat, yang ketiga sudah diajarkan di 1.1.
    expect([for (final b in baris) b.kata.baru], [true, true, false]);
    expect(
      [for (final b in p.ringkasan!.baris) b.kata.baru],
      [true, true, true, true],
    );
    expect(
      [for (final b in baca('1.6').ringkasan!.baris) b.kata.baru],
      [false, true, true, true],
    );
    // Contoh di ringkasan istilah tidak terikat satu pelajaran.
    final Json min = {'kosakata': 'min'};
    expect(KataArab.baca(min, materi).baru, isFalse);
  });
}

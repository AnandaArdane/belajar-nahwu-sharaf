import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_pelajaran.dart';
import 'package:belajar_nahwu_sharaf/layar/penjelasan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';

void main() {
  setUpAll(muatHuruf);

  final pemuat = Pemuat(rootBundle);

  Future<void> pasang(
    WidgetTester tester,
    Pelajaran pelajaran, {
    LetakBagian bagian = (ke: 1, dari: 5),
    Size ukuran = const Size(390, 844),
    double skala = 1,
    VoidCallback? keluar,
    VoidCallback? cek,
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
        home: LayarPenjelasan(
          pelajaran,
          key: UniqueKey(),
          bagian: bagian,
          keluar: keluar ?? () {},
          cek: cek ?? () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> lanjut(WidgetTester tester) async {
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
  }

  group('sama dengan desain', () {
    // Pelajaran yang belum ada di data/ memakai berkas contoh.
    for (final (sumber, bagian, papan) in [
      ('2.2', (ke: 1, dari: 5), ['Belajar', 'BAl2', 'BAl3']),
      ('2.3', (ke: 3, dari: 5), ['JelasTanwin', 'BTanwin2', 'BTanwin3']),
      (
        'data/pelajaran/1.1.json',
        (ke: 1, dari: 2),
        ['P11Jelas', 'P11Jelas2', 'P11Jelas3'],
      ),
      (
        'test/data/pelajaran/fiil.json',
        (ke: 1, dari: 2),
        ['FiilJelas', 'FiilJelas2', 'FiilJelas3'],
      ),
      (
        'test/data/pelajaran/huruf.json',
        (ke: 1, dari: 2),
        ['HurufJelas', 'HurufJelas2', 'HurufJelas3'],
      ),
    ]) {
      testWidgets(papan.first, (tester) async {
        final pelajaran = sumber.endsWith('.json')
            // Papan 1.1 digambar sebelum ada label "Baru", jadi dibaca sebagai
            // pelajaran sesudahnya. Labelnya diuji di label_baru_test.dart.
            ? Pelajaran.baca({
                ...bacaJson(sumber),
                if (sumber.endsWith('/1.1.json')) 'id': '1.2',
              }, materiUji())
            : (await tester.runAsync(() => pemuat.pelajaran(sumber)))!;
        await pasang(tester, pelajaran, bagian: bagian);
        for (final (i, nama) in papan.indexed) {
          if (i > 0) await lanjut(tester);
          await expectLater(
            find.byType(LayarPenjelasan),
            matchesGoldenFile('golden/$nama.png'),
          );
        }
      });
    }
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua pelajaran di data/ muat di layar kecil', (tester) async {
    final semua = await tester.runAsync(() async {
      final id = await pemuat.daftarPelajaran();
      return [for (final i in id) await pemuat.pelajaran(i)];
    });
    expect(semua, isNotEmpty);
    for (final pelajaran in semua!) {
      for (final skala in [1.0, 1.5, 2.0]) {
        await pasang(
          tester,
          pelajaran,
          ukuran: const Size(320, 568),
          skala: skala,
        );
        for (var i = 1; i < pelajaran.langkah.length; i++) {
          await lanjut(tester);
        }
        expect(find.text('Saya paham, cek sekarang'), findsOneWidget);
      }
    }
  });

  testWidgets('tombolnya maju, mundur, keluar, dan membuka cek paham', (
    tester,
  ) async {
    final pelajaran = await tester.runAsync(() => pemuat.pelajaran('2.2'));
    final langkah = pelajaran!.langkah;
    var keluar = 0;
    var cek = 0;
    await pasang(tester, pelajaran, keluar: () => keluar++, cek: () => cek++);

    final mundur = find.bySemanticsLabel('Penjelasan sebelumnya');
    expect(mundur, findsNothing);
    await lanjut(tester);
    expect(find.text(langkah[1].judul), findsOneWidget);
    await tester.tap(mundur);
    await tester.pumpAndSettle();
    expect(find.text(langkah[0].judul), findsOneWidget);

    await tester.tap(find.text('Langsung cek'));
    expect(cek, 1);
    await lanjut(tester);
    await lanjut(tester);
    expect(find.text('Lanjut'), findsNothing);
    await tester.tap(find.text('Saya paham, cek sekarang'));
    expect(cek, 2);

    await tester.tap(find.bySemanticsLabel('Keluar dari pelajaran'));
    expect(keluar, 1);
  });

  test('istilah di dalam kalimat dipisah dari teks biasa', () {
    final potongan = bacaKalimat(
      '{huruf|Huruf} dan {isim|isim}.',
      materiUji(),
      pelajaran: '4.1',
    );
    expect(
      [for (final (:teks, :istilah) in potongan) (teks, istilah?.nama)],
      [('Huruf', 'Huruf'), (' dan ', null), ('isim', 'Isim'), ('.', null)],
    );
  });

  test('format atau visual yang tidak dikenal ditolak', () async {
    final materi = await pemuat.materi;
    expect(
      () => Pelajaran.baca({'format': 2, 'id': '9.9'}, materi),
      throwsFormatException,
    );
    expect(
      () => Visual.baca({'jenis': 'video'}, materi),
      throwsFormatException,
    );
  });
}

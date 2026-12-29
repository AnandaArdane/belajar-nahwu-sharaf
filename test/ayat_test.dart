import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/menyala.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/sesi.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/layar/ayat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'muat_huruf.dart';

void main() {
  late Isi isi;

  setUpAll(() async {
    await muatHuruf();
    isi = await Pemuat(rootBundle).isi();
  });
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  AyatMenyala ayat(int nomor) => isi.surah.first.ayat[nomor - 1];

  Sesi sesi(String id) => isi.jalur.sesi.firstWhere((s) => s.memuat(id));

  AyatMenyala? ayatUntuk(Sesi sesi, Kemajuan kemajuan) =>
      isi.surah.ayatUntuk(sesi, kemajuan, isi.jalur.sesi.indexOf(sesi));

  Future<void> tampilkan(
    WidgetTester tester,
    AyatMenyala ayat, {
    Iterable<String> lulus = const [],
    Size ukuran = const Size(390, 844),
    double skala = 1,
    VoidCallback? selesai,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final kemajuan = await Kemajuan.buka();
    for (final id in lulus) {
      await kemajuan.catatLulus(id);
    }
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: LayarAyat(
          ayat,
          key: UniqueKey(),
          kemajuan: kemajuan,
          keluar: () {},
          selesai: selesai ?? () {},
        ),
      ),
    );
  }

  Future<void> ketuk(WidgetTester tester, Finder apa) async {
    await tester.ensureVisible(apa);
    await tester.pumpAndSettle();
    await tester.tap(apa);
    await tester.pumpAndSettle();
  }

  Future<void> cocok(String papan) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('golden/$papan.png'),
  );

  testWidgets('sama dengan desain', (tester) async {
    var selesai = false;
    await tampilkan(
      tester,
      ayat(7),
      lulus: ['1.6', '2.2'],
      selesai: () => selesai = true,
    );
    await cocok('Ayat');
    await ketuk(tester, find.text('ٱلْمَغْضُوبِ'));
    await cocok('AyatKata');
    await ketuk(tester, find.text('أَنْعَمْتَ'));
    await cocok('AyatNanti');
    await ketuk(tester, find.text('Lihat arti ayat'));
    await cocok('AyatArti');
    expect(selesai, isFalse);
    await ketuk(tester, find.text('Selesai'));
    expect(selesai, isTrue);
  });

  testWidgets('kata yang artinya sudah diajarkan menyebut artinya', (
    tester,
  ) async {
    await tampilkan(tester, ayat(7), lulus: ['1.6']);
    await ketuk(tester, find.text('وَلَا'));
    expect(find.text('Artinya “dan tidak”.'), findsOneWidget);
    expect(
      find.text('Dari pelajaran “Kata depan: di, ke, dari”'),
      findsOneWidget,
    );
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua ayat muat di layar kecil dengan huruf besar', (
    tester,
  ) async {
    for (final a in isi.surah.expand((s) => s.ayat)) {
      for (final skala in [1.0, 1.5, 2.0]) {
        await tampilkan(tester, a, ukuran: const Size(320, 568), skala: skala);
        final kata = find.text(a.kata.last.teks);
        await tester.scrollUntilVisible(
          kata,
          60,
          scrollable: find.byType(Scrollable).first,
        );
        await ketuk(tester, kata);
        await ketuk(tester, find.text('Lihat arti ayat'));
        expect(tester.takeException(), isNull);
      }
    }
  });

  group('ayat di akhir sesi', () {
    test('memuat kata terbanyak yang baru menyala', () async {
      final kemajuan = await Kemajuan.buka();
      expect(ayatUntuk(sesi('1.3'), kemajuan)?.nomor, 1);
      // 2.2 menyalakan dua kata di ayat 6 dan dua di ayat 7.
      expect(ayatUntuk(sesi('2.2'), kemajuan)?.nomor, 7);
    });

    test('belum ada sebelum ada kata yang menyala', () async {
      final kemajuan = await Kemajuan.buka();
      expect(ayatUntuk(sesi('1.1'), kemajuan), isNull);
      await kemajuan.catatLulus('1.3');
      expect(ayatUntuk(sesi('1.1'), kemajuan)?.nomor, 1);
    });

    test('tidak ada di penutup, karena hasilnya sudah berisi ayat', () async {
      final kemajuan = await Kemajuan.buka();
      await kemajuan.catatLulus('1.3');
      final penutup = (await Pemuat(rootBundle).penutup()).values.first;
      expect(isi.surah.ayatUntuk(penutup, kemajuan, 0), isNull);
    });
  });
}

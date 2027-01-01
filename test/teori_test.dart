import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/teori.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/gambar_kitab.dart';
import 'package:belajar_nahwu_sharaf/komponen/kamus_istilah.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/layar/teori.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ketuk_teori.dart';
import 'materi_uji.dart';
import 'muat_huruf.dart';

void main() {
  setUpAll(muatHuruf);

  final materi = materiUji();
  Pelajaran baca(String id) =>
      Pelajaran.baca(bacaJson('data/pelajaran/$id.json'), materi);

  Future<void> pasang(
    WidgetTester tester,
    Pelajaran pelajaran, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
    VoidCallback? keluar,
    VoidCallback? selesai,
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
        home: KamusIstilah(
          materi,
          pelajaran: pelajaran.id,
          child: LayarTeori(
            pelajaran,
            pelajaran.teori!,
            keluar: keluar ?? () {},
            selesai: selesai ?? () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> cocok(String papan) => expectLater(
    find.byType(LayarTeori),
    matchesGoldenFile('golden/$papan.png'),
  );
  Future<void> lanjut(WidgetTester tester) =>
      ketukTeori(tester, find.byType(Tombol).last);

  group('sama dengan desain', () {
    // Pilihan yang diketuk sama dengan di papannya. Kosong berarti keadaan
    // itu tidak digambar.
    for (final (id, akhiran, papan, salah, benar) in [
      ('2.4', '', 'CobaKitab', (null, 2), (4, 4)),
      ('2.3', '3', 'CobaTanwin', (1, null), (0, 4)),
      ('1.5', 'Awal', 'CobaKata', (1, null), (0, 1)),
    ]) {
      testWidgets('$id, $papan', (tester) async {
        final pelajaran = baca(id);
        final coba = pelajaran.teori!.coba;
        await pasang(tester, pelajaran);
        await cocok('TeoriArti$akhiran');
        await sampaiTeori(tester, 'Apa ciri-cirinya?');
        await cocok('TeoriCiri$akhiran');
        await lanjut(tester);
        await cocok('TeoriDalam$akhiran');
        await sampaiTeori(tester, coba.judul);
        await cocok(papan);
        if (salah.$1 case final i?) {
          await ketukTeori(tester, pilihanCoba(coba, i));
          await cocok('${papan}Salah');
        }
        await ketukTeori(tester, pilihanCoba(coba, benar.$1));
        await cocok('${papan}Benar');
        await lanjut(tester);
        await cocok('${papan}Lagi');
        if (salah.$2 case final i?) {
          await ketukTeori(tester, pilihanCoba(coba, i));
          await cocok('${papan}LagiSalah');
        }
        await ketukTeori(tester, pilihanCoba(coba, benar.$2));
        await cocok('${papan}Selesai');
      });
    }

    testWidgets('2.10, uraian', (tester) async {
      final pelajaran = baca('2.10');
      await pasang(tester, pelajaran);
      for (final papan in [
        null,
        'UraianBayangan',
        null,
        null,
        'UraianDasar',
        'UraianBaris',
        'UraianTabel',
        null,
        'UraianLangkah',
        'UraianBedah',
        'UraianKeliru',
      ]) {
        if (papan != null) await cocok(papan);
        await lanjut(tester);
      }
      expect(find.text(pelajaran.teori!.coba.judul), findsOneWidget);
    });

    for (final (warna, akhiran, uraian, benar) in [
      (
        'fiil',
        'Fiil',
        ['Baris', 'Tabel', null, 'Langkah', 'Bedah', 'Keliru'],
        2,
      ),
      ('huruf', 'Huruf', ['Dasar', 'Tabel', 'Langkah', 'Bedah', 'Keliru'], 1),
    ]) {
      testWidgets('warna $warna', (tester) async {
        final pelajaran = pelajaranTeori(warna, materi);
        final coba = pelajaran.teori!.coba;
        await pasang(tester, pelajaran);
        for (final papan in [
          'TeoriArti',
          'UraianBayangan',
          'TeoriCiri',
          'TeoriDalam',
          for (final u in uraian) u == null ? null : 'Uraian$u',
        ]) {
          if (papan != null) await cocok('$papan$akhiran');
          await lanjut(tester);
        }
        await cocok('Coba$akhiran');
        await ketukTeori(tester, pilihanCoba(coba, 1));
        await cocok('Coba${akhiran}Salah');
        await ketukTeori(tester, pilihanCoba(coba, 0));
        await cocok('Coba${akhiran}Benar');
        await lanjut(tester);
        await cocok('Coba${akhiran}Lagi');
        await ketukTeori(tester, pilihanCoba(coba, benar));
        await cocok('Coba${akhiran}Selesai');
      });
    }
  });

  final pemuat = Pemuat(rootBundle);

  /// Semua pelajaran di aplikasi, ditambah warna yang pelajarannya belum ada.
  Future<List<Pelajaran>> semua(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final id = await pemuat.daftarPelajaran();
        return [
          for (final i in id) await pemuat.pelajaran(i),
          for (final warna in ['fiil', 'huruf']) pelajaranTeori(warna, materi),
        ];
      }))!;

  testWidgets('semua pelajaran muat tanpa digulir di 390 × 844', (
    tester,
  ) async {
    final tergulir = <String>{};
    for (final p in await semua(tester)) {
      expect(p.teori, isNotNull, reason: '${p.id} belum punya teori');
      await pasang(tester, p);
      var ke = 0;
      await lewatiTeori(
        tester,
        p.teori!,
        setiap: () {
          ke++;
          final gulir = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          final lebih = gulir.position.maxScrollExtent;
          if (lebih > 0) tergulir.add('${p.id} keadaan $ke: $lebih');
        },
      );
    }
    expect(tergulir, isEmpty);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  for (final skala in [1.0, 1.5, 2.0]) {
    testWidgets('semua pelajaran muat di layar kecil, huruf $skala kali', (
      tester,
    ) async {
      for (final p in await semua(tester)) {
        var selesai = false;
        await pasang(
          tester,
          p,
          ukuran: const Size(320, 568),
          skala: skala,
          selesai: () => selesai = true,
        );
        await lewatiTeori(tester, p.teori!);
        expect(selesai, isTrue);
      }
    });
  }

  testWidgets('tombolnya maju, mundur, dan keluar', (tester) async {
    var keluar = 0;
    final p = baca('2.4');
    await pasang(tester, p, keluar: () => keluar++);
    final mundur = find.bySemanticsLabel('Halaman sebelumnya');
    expect(mundur, findsNothing);
    await sampaiTeori(tester, p.teori!.coba.judul);
    for (final judul in [
      for (final u in p.teori!.uraian.skip(1).toList().reversed) u.judul,
      p.teori!.dalam.judul,
      'Apa ciri-cirinya?',
      p.teori!.uraian.first.judul,
      'Apa artinya?',
    ]) {
      await tester.tap(mundur);
      await tester.pumpAndSettle();
      expect(find.text(judul), findsOneWidget);
    }
    await tester.tap(find.bySemanticsLabel('Keluar dari pelajaran'));
    expect(keluar, 1);
  });

  testWidgets('kitab mana pun boleh dulu, lalu hanya kitab itu', (
    tester,
  ) async {
    final p = baca('2.4');
    final coba = p.teori!.coba;
    var selesai = false;
    for (var pilih = 0; pilih < 6; pilih++) {
      selesai = false;
      await pasang(tester, p, selesai: () => selesai = true);
      await sampaiTeori(tester, coba.judul);
      await ketukTeori(tester, pilihanCoba(coba, pilih));
      expect(find.text(coba.ronde[0].nama), findsOneWidget);
      await lanjut(tester);
      final berpita = [
        for (final k in tester.widgetList<TombolKitab>(
          find.byType(TombolKitab),
        ))
          if (k.berpita) k.nomor,
      ];
      expect(berpita, [pilih]);
      await ketukTeori(tester, pilihanCoba(coba, (pilih + 1) % 6));
      expect(find.text(coba.ronde[1].salah!), findsOneWidget);
      await ketukTeori(tester, pilihanCoba(coba, pilih));
      await lanjut(tester);
      expect(selesai, isTrue);
    }
  });

  test('jenis coba yang belum terdaftar ditolak', () {
    final json = bacaJson('data/pelajaran/2.4.json')['teori'];
    json['coba']['jenis'] = 'gambar';
    expect(
      () => Teori.baca(json, materi, pelajaran: '2.4'),
      throwsFormatException,
    );
  });
}

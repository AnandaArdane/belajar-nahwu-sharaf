import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/posisi.dart';
import 'package:belajar_nahwu_sharaf/data/sesi.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/layar/judul_pelajaran.dart';
import 'package:belajar_nahwu_sharaf/layar/pengantar.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';

void main() {
  late Isi isi;

  setUpAll(() async {
    await muatHuruf();
    isi = await Pemuat(rootBundle).isi();
  });

  /// Pelajaran beserta letaknya, dari isi aplikasi.
  (Pelajaran, Posisi) dariIsi(String id) {
    final sesi = isi.jalur.sesi.firstWhere((s) => s.memuat(id));
    final ke = sesi.pelajaran.indexWhere((p) => p.id == id);
    return (sesi.pelajaran[ke], sesi.posisi[ke]);
  }

  /// Contoh berwarna [warna], dengan letaknya menurut jalur belajar.
  (Pelajaran, Posisi) contoh(
    String warna, {
    required int nomor,
    required ({String id, String judul}) sebelum,
  }) {
    final pelajaran = pelajaranTeori(warna, isi.materi);
    final tahap = isi.jalur.tahap.firstWhere((t) => t.nomor == nomor);
    return (
      pelajaran,
      Posisi(
        id: pelajaran.id,
        tahap: nomor,
        namaTahap: tahap.nama,
        // Penutup tahap bukan pelajaran, jadi tidak ikut dihitung.
        setahap: [
          for (final (i, s) in tahap.sesi.indexed)
            if (s.sesi is! Penutup) '$nomor.${i + 1}',
        ],
        sebelum: sebelum,
      ),
    );
  }

  (Pelajaran, Posisi) contohFiil() =>
      contoh('fiil', nomor: 3, sebelum: (id: '3.2', judul: "Tanda fi'il"));
  (Pelajaran, Posisi) contohHuruf() => contoh(
    'huruf',
    nomor: 4,
    sebelum: (id: '4.1', judul: 'Huruf (partikel)'),
  );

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
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: KeyedSubtree(key: UniqueKey(), child: layar),
      ),
    );
    await tester.pumpAndSettle();
  }

  LayarJudul judul(
    (Pelajaran, Posisi) isi, {
    VoidCallback? keluar,
    VoidCallback? masuk,
  }) => LayarJudul(
    isi.$1,
    posisi: isi.$2,
    keluar: keluar ?? () {},
    masuk: masuk ?? () {},
  );

  Future<LayarPengantar> pengantar(
    (Pelajaran, Posisi) isi, {
    Iterable<String> lulus = const [],
    VoidCallback? keluar,
    VoidCallback? mulai,
  }) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final kemajuan = await Kemajuan.buka();
    for (final id in lulus) {
      await kemajuan.catatLulus(id);
    }
    return LayarPengantar(
      isi.$1,
      posisi: isi.$2,
      kemajuan: kemajuan,
      keluar: keluar ?? () {},
      mulai: mulai ?? () {},
    );
  }

  group('sama dengan desain', () {
    for (final (nama, papan, ambil) in [
      ('2.2', '', () => dariIsi('2.2')),
      ('2.3', '3', () => dariIsi('2.3')),
      ('1.1', 'Awal', () => dariIsi('1.1')),
      ('1.5', 'Panjang', () => dariIsi('1.5')),
      ("fi'il", 'Fiil', contohFiil),
      ('huruf', 'Huruf', contohHuruf),
    ]) {
      testWidgets('pelajaran $nama', (tester) async {
        final isi = ambil();
        await pasang(tester, judul(isi));
        await expectLater(
          find.byType(LayarJudul),
          matchesGoldenFile('golden/JudulBesar$papan.png'),
        );
        final setahap = isi.$2.setahap;
        await pasang(
          tester,
          await pengantar(isi, lulus: setahap.take(isi.$2.ke - 1)),
        );
        await expectLater(
          find.byType(LayarPengantar),
          matchesGoldenFile('golden/JudulRingkas$papan.png'),
        );
      });
    }
  });

  testWidgets('"Sudah dipelajari" hanya tampil kalau memang sudah lulus', (
    tester,
  ) async {
    for (final (lulus, tampil) in [
      (['2.1'], findsOneWidget),
      (<String>[], findsNothing),
    ]) {
      await pasang(tester, await pengantar(dariIsi('2.2'), lulus: lulus));
      expect(find.text('Sudah dipelajari'), tampil);
      expect(find.text('Isim (kata benda)'), tampil);
      expect(find.text('Ini pelajaran pertama'), findsNothing);
    }
  });

  test('letak setiap pelajaran mengikuti jalur dan kurikulum', () {
    final (_, al) = dariIsi('2.2');
    expect((al.tahap, al.namaTahap), (2, 'Mengenal isim'));
    expect((al.ke, al.setahap.length), (2, 12));
    expect(al.sebelum, (id: '2.1', judul: 'Isim (kata benda)'));
    expect(dariIsi('2.3').$2.sebelum, (id: '2.2', judul: 'Tanda isim: ال'));
    expect(dariIsi('1.1').$2.sebelum, isNull);
  });

  /// Semua pelajaran di aplikasi, ditambah warna yang pelajarannya belum ada.
  List<(Pelajaran, Posisi)> semua() => [
    for (final s in isi.jalur.sesi)
      for (final (i, p) in s.pelajaran.indexed) (p, s.posisi[i]),
    contohFiil(),
    contohHuruf(),
  ];

  /// Tanpa penanda arah yang ditambahkan `Kalimat`.
  RenderParagraph tulisan(WidgetTester tester, String teks) =>
      tester.renderObject(
        find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText().replaceAll('\u200E', '') == teks,
        ),
      );

  testWidgets('penjelasan singkat dan poinnya tidak melebihi desain', (
    tester,
  ) async {
    int baris(String teks) => (tulisan(tester, teks).size.height / 24).round();

    for (final isi in semua()) {
      await pasang(tester, await pengantar(isi));
      expect(baris(isi.$1.gambaran), lessThanOrEqualTo(3), reason: isi.$1.id);
      for (final poin in isi.$1.poin) {
        expect(baris(poin), 1, reason: '${isi.$1.id}: $poin');
      }
    }
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua warna muat di layar kecil', (tester) async {
    for (final isi in semua()) {
      for (final skala in [1.0, 1.5, 2.0]) {
        const ukuran = Size(320, 568);
        await pasang(tester, judul(isi), ukuran: ukuran, skala: skala);
        expect(tester.takeException(), isNull);
        // Kata terpanjang di judulnya tidak terpotong di tengah.
        expect(
          tulisan(tester, isi.$1.judul).getMinIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(ukuran.width - 40),
          reason: '${isi.$1.judul} $skala',
        );
        await pasang(
          tester,
          await pengantar(isi, lulus: [?isi.$2.sebelum?.id]),
          ukuran: ukuran,
          skala: skala,
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('tombolnya masuk, mulai, dan keluar', (tester) async {
    var maju = 0;
    var keluar = 0;
    final isi = dariIsi('2.2');
    await pasang(
      tester,
      judul(isi, masuk: () => maju++, keluar: () => keluar++),
    );
    expect(find.bySemanticsLabel('Pelajaran 2 dari 12'), findsOneWidget);
    await tester.tap(find.text('Masuk'));
    await tester.tap(find.bySemanticsLabel('Keluar dari pelajaran'));
    expect((maju, keluar), (1, 1));

    await pasang(
      tester,
      await pengantar(isi, mulai: () => maju++, keluar: () => keluar++),
    );
    expect(find.bySemanticsLabel('Pelajaran 2 dari 12'), findsOneWidget);
    await tester.tap(find.text('Mulai belajar'));
    await tester.tap(find.bySemanticsLabel('Keluar dari pelajaran'));
    expect((maju, keluar), (2, 2));
  });
}

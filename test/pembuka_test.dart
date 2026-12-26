import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/posisi.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/layar/pembuka.dart';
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
  Pelajaran baca(String berkas) =>
      Pelajaran.baca(bacaJson(berkas), materiUji());

  List<String> setahap(int tahap, int jumlah) => [
    for (var i = 1; i <= jumlah; i++) '$tahap.$i',
  ];

  /// Papan 2.2, tanpa bergantung pada isi 2.1 di `data/`.
  Posisi posisi22({
    String? inti = 'Isim menamai orang, benda, tempat, atau sifat.',
  }) => Posisi(
    id: '2.2',
    tahap: 2,
    namaTahap: 'Mengenal isim',
    setahap: setahap(2, 12),
    sebelum: (id: '2.1', judul: 'Isim, kata yang menamai', inti: inti),
    sesudah: 'Tanda kedua: tanwin',
  );

  Future<void> pasang(
    WidgetTester tester,
    Pelajaran pelajaran,
    Posisi posisi, {
    Iterable<String> lulus = const [],
    Size ukuran = const Size(390, 844),
    double skala = 1,
    VoidCallback? keluar,
    VoidCallback? mulai,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final kemajuan = await Kemajuan.buka();
    for (final id in lulus) {
      await kemajuan.catatLulus(id);
    }
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: LayarPembuka(
          pelajaran,
          key: UniqueKey(),
          posisi: posisi,
          kemajuan: kemajuan,
          keluar: keluar ?? () {},
          mulai: mulai ?? () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> cocok(String papan) => expectLater(
    find.byType(LayarPembuka),
    matchesGoldenFile('golden/$papan.png'),
  );

  group('sama dengan desain', () {
    testWidgets('pelajaran 2.2 dari isi aplikasi', (tester) async {
      final sesi = isi.jalur.sesi.firstWhere(
        (s) => s.pelajaran.any((p) => p.id == '2.2'),
      );
      await pasang(
        tester,
        sesi.pelajaran.first,
        sesi.posisi.first,
        lulus: ['2.1'],
      );
      await cocok('BukaPosisi');
    });

    testWidgets('pelajaran 2.3 dari isi aplikasi', (tester) async {
      final sesi = isi.jalur.sesi.firstWhere(
        (s) => s.pelajaran.any((p) => p.id == '2.3'),
      );
      await pasang(
        tester,
        sesi.pelajaran.last,
        sesi.posisi.last,
        lulus: ['2.1', '2.2'],
      );
      await cocok('BukaPosisi3');
    });

    testWidgets('pelajaran pertama', (tester) async {
      await pasang(
        tester,
        baca('data/pelajaran/1.1.json'),
        Posisi(
          id: '1.1',
          tahap: 1,
          namaTahap: 'Langkah pertama',
          setahap: setahap(1, 10),
          sesudah: 'Tanda bunyi bisa mengubah arti',
        ),
      );
      await cocok('BukaPosisiAwal');
    });
  });

  testWidgets('"Sudah dipelajari" hanya tampil kalau memang sudah lulus', (
    tester,
  ) async {
    final pelajaran = baca('data/pelajaran/2.2.json');
    for (final (posisi, lulus, tampil) in [
      (posisi22(), ['2.1'], true),
      (posisi22(), <String>[], false),
      // Pernah lulus, tetapi berkasnya sedang tidak ada.
      (posisi22(inti: null), ['2.1'], false),
    ]) {
      await pasang(tester, pelajaran, posisi, lulus: lulus);
      final jumlah = tampil ? findsOneWidget : findsNothing;
      expect(find.text('Sudah dipelajari'), jumlah);
      expect(find.textContaining('Bekal untuk pelajaran ini'), jumlah);
      expect(find.text('Kamu sampai di sini'), findsOneWidget);
    }
  });

  test('letak setiap pelajaran mengikuti jalur dan kurikulum', () {
    final [al, tanwin] = isi.jalur.sesi
        .firstWhere((s) => s.pelajaran.any((p) => p.id == '2.2'))
        .posisi;
    expect((al.tahap, al.namaTahap), (2, 'Mengenal isim'));
    expect((al.ke, al.setahap.length), (2, 12));
    expect(al.sebelum?.judul, 'Isim, kata yang menamai');
    expect(al.sesudah, 'Tanda kedua: tanwin');
    expect(tanwin.sebelum, (
      id: '2.2',
      judul: 'Tanda pertama: ال',
      inti: 'Kata yang diawali ال tambahan pasti isim.',
    ));
    expect(tanwin.sesudah, 'Sesuatu dan yang itu');
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua warna kartu muat di layar kecil', (tester) async {
    for (final (pelajaran, posisi) in [
      for (final s in isi.jalur.sesi)
        for (final (i, p) in s.pelajaran.indexed) (p, s.posisi[i]),
      (baca('data/pelajaran/1.1.json'), posisi22()),
      (baca('test/data/pelajaran/fiil.json'), posisi22()),
      (baca('test/data/pelajaran/huruf.json'), posisi22()),
    ]) {
      for (final skala in [1.0, 1.5, 2.0]) {
        await pasang(
          tester,
          pelajaran,
          posisi,
          lulus: [?posisi.sebelum?.id],
          ukuran: const Size(320, 568),
          skala: skala,
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('tombolnya mulai dan keluar', (tester) async {
    var mulai = 0;
    var keluar = 0;
    await pasang(
      tester,
      baca('data/pelajaran/2.2.json'),
      posisi22(),
      mulai: () => mulai++,
      keluar: () => keluar++,
    );
    expect(find.bySemanticsLabel('Pelajaran 2 dari 12'), findsOneWidget);
    await tester.tap(find.text('Mulai belajar'));
    await tester.tap(find.bySemanticsLabel('Keluar dari pelajaran'));
    expect((mulai, keluar), (1, 1));
  });
}

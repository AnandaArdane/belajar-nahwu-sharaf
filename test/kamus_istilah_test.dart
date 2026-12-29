import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kalimat.dart';
import 'package:belajar_nahwu_sharaf/komponen/kamus_istilah.dart';
import 'package:belajar_nahwu_sharaf/komponen/tooltip_istilah.dart';
import 'package:belajar_nahwu_sharaf/layar/ayat.dart';
import 'package:belajar_nahwu_sharaf/layar/cek_paham.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';

void main() {
  setUpAll(muatHuruf);
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  final materi = materiUji();

  /// Tulisan yang bisa diketuk di [teks], dengan nama istilahnya.
  List<(String, String)> tautan(String teks) => [
    for (final p in materi.tautkan([
      (teks: teks, istilah: null),
    ], pelajaran: '4.2'))
      if (p.istilah case final istilah?) (p.teks, istilah.nama),
  ];

  group('menautkan istilah', () {
    test('hanya sebutan pertama', () {
      expect(tautan('Isim ini dan isim itu bertanwin, punya tanwin.'), [
        ('Isim', 'Isim'),
        ('tanwin', 'Tanwin'),
      ]);
    });

    test('nama yang lebih panjang didahulukan', () {
      expect(tautan('Setelah huruf jar, isimnya jar.'), [
        ('huruf jar', 'Huruf jar'),
        ('jar', 'Jar'),
      ]);
    });

    test('ejaan apostrof mana pun', () {
      expect(tautan('Ini fi’il mudhari\'.'), [
        ('fi’il', "Fi'il"),
        ("mudhari'", "Mudhari'"),
      ]);
    });

    test('kata sehari-hari dan bagian kata lain tidak ditautkan', () {
      expect(tautan('Huruf pertamanya berbeda. Dhammahnya ada dua.'), isEmpty);
    });

    test(
      'kalimatnya tidak berubah, dan yang sudah ditautkan tidak diulang',
      () {
        final asal = bacaKalimat(
          'Kata {isim|isim} ini nakirah, bukan isim yang ma\'rifah.',
          materi,
          pelajaran: '2.4',
        );
        final hasil = materi.tautkan(asal, pelajaran: '2.4');
        String gabung(List<PotonganKalimat> k) => k.map((p) => p.teks).join();
        expect(gabung(hasil), gabung(asal));
        expect(
          [for (final p in hasil) ?p.istilah?.nama],
          ['Isim', 'Nakirah', "Ma'rifah"],
        );
      },
    );
  });

  Future<void> pasang(
    WidgetTester tester,
    Widget layar, {
    required String pelajaran,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        builder: (context, layar) =>
            KamusIstilah(materi, pelajaran: pelajaran, child: layar!),
        home: layar,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ketuk(WidgetTester tester, Finder apa) async {
    await tester.tap(apa);
    await tester.pumpAndSettle();
  }

  /// Tes biasanya menggambar bayangan sebagai bidang hitam.
  Future<void> cocok(WidgetTester tester, String nama) async {
    debugDisableShadows = false;
    try {
      tester.binding.reassembleApplication();
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('gambar/$nama.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  }

  testWidgets('cek paham menautkan istilah setelah soalnya dijawab', (
    tester,
  ) async {
    await pasang(
      tester,
      LayarCekPaham(
        Pelajaran.baca(bacaJson('data/pelajaran/2.2.json'), materi),
        bagian: (ke: 2, dari: 5),
        keluar: () {},
        bacaLagi: () {},
        namaLanjut: 'Lanjut',
        lanjut: () {},
        tandai: Penanda(await DaftarTanda.buka(), AsalSoal.cek('2.2')),
      ),
      pelajaran: '2.2',
    );
    expect(find.byType(TulisanIstilah), findsNothing);
    await ketuk(tester, find.text('ٱلْحَمْدُ'));
    expect(find.text('Benar'), findsWidgets);
    await ketuk(tester, find.widgetWithText(TulisanIstilah, 'isim'));
    expect(find.byType(TooltipIstilah), findsOneWidget);
    await cocok(tester, 'tooltip_umpan_balik');
  });

  testWidgets('keterangan kata di layar Ayat menautkan istilahnya', (
    tester,
  ) async {
    final isi = (await tester.runAsync(Pemuat(rootBundle).isi))!;
    final kemajuan = await Kemajuan.buka();
    await kemajuan.catatLulus('2.2');
    await pasang(
      tester,
      LayarAyat(
        isi.surah.first.ayat[6],
        kemajuan: kemajuan,
        keluar: () {},
        selesai: () {},
      ),
      pelajaran: '2.2',
    );
    await ketuk(tester, find.text('أَنْعَمْتَ'));
    expect(find.byType(TulisanIstilah), findsNothing);
    await ketuk(tester, find.text('ٱلْمَغْضُوبِ'));
    await cocok(tester, 'istilah_di_ayat');
    await ketuk(tester, find.widgetWithText(TulisanIstilah, 'Isim'));
    expect(find.byType(TooltipIstilah), findsOneWidget);
    await cocok(tester, 'tooltip_di_ayat');
  });
}

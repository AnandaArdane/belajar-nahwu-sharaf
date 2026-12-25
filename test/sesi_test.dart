import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/sesi.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tooltip_istilah.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/beranda.dart';
import 'package:belajar_nahwu_sharaf/layar/ringkasan.dart';
import 'package:belajar_nahwu_sharaf/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'muat_huruf.dart';

void main() {
  setUpAll(muatHuruf);
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  final pemuat = Pemuat(rootBundle);

  Future<List<Sesi>> baca(WidgetTester tester) async =>
      (await tester.runAsync(pemuat.sesi))!;

  /// Membuka aplikasi seperti baru dijalankan: kemajuannya dibaca lagi dari
  /// simpanan.
  Future<Kemajuan> bukaAplikasi(
    WidgetTester tester,
    List<Sesi> sesi, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final kemajuan = await Kemajuan.buka();
    await tester.pumpWidget(BelajarApp(sesi, kemajuan, key: UniqueKey()));
    await tester.pumpAndSettle();
    return kemajuan;
  }

  Future<void> ketuk(WidgetTester tester, Finder apa) async {
    await tester.ensureVisible(apa);
    await tester.pumpAndSettle();
    await tester.tap(apa);
    await tester.pumpAndSettle();
  }

  Future<void> tombol(WidgetTester tester, String teks) =>
      ketuk(tester, find.widgetWithText(TextButton, teks).last);

  Future<void> cocok(String papan) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('golden/$papan.png'),
  );

  Future<void> luluskan(WidgetTester tester, Pelajaran pelajaran) async {
    for (final (i, soal) in pelajaran.cek.soal.take(2).indexed) {
      if (i > 0) await tombol(tester, 'Soal lain');
      await ketuk(tester, find.byType(KartuPilihan).at(soal.jawab));
    }
  }

  Finder potongan(String teks) => find.byWidgetPredicate(
    (w) =>
        w is TeksArab &&
        w.ukuran == 48 &&
        w.potongan.single.teks.contains(teks),
  );

  testWidgets('pelajaran 2.2 dan 2.3 dari awal sampai selesai', (tester) async {
    final sesi = await baca(tester);
    final kemajuan = await bukaAplikasi(tester, sesi);
    final [al, tanwin] = sesi.first.pelajaran;
    expect((al.id, tanwin.id), ('2.2', '2.3'));

    await tombol(tester, 'Mulai sesi');
    for (final (pelajaran, papan, cek) in [
      (al, ['Belajar', 'BAl2', 'BAl3'], 'CekAl'),
      (tanwin, ['JelasTanwin', 'BTanwin2', 'BTanwin3'], 'CekTanwin'),
    ]) {
      for (final (i, nama) in papan.indexed) {
        if (i > 0) await tombol(tester, 'Lanjut');
        await cocok(nama);
      }
      await tombol(tester, 'Saya paham, cek sekarang');
      await cocok(cek);
      await luluskan(tester, pelajaran);
      expect(kemajuan.sudahLulus(pelajaran.id), isTrue);
      await tombol(
        tester,
        pelajaran == al ? 'Lanjut ke tanwin' : 'Lihat ringkasan',
      );
    }
    await cocok('Ringkas');
    await tombol(tester, 'Mulai latihan');
    await cocok('LatKetuk');

    // Kata pertama sempat keliru, jadi muncul lagi setelah kata keempat.
    await ketuk(tester, potongan('تِ'));
    await ketuk(tester, potongan('ٱلْ'));
    await tombol(tester, 'Kata berikutnya');
    await ketuk(tester, potongan('دٌ'));
    await tombol(tester, 'Kata berikutnya');
    await ketuk(tester, potongan('ٱل'));
    await tombol(tester, 'Kata berikutnya');
    await tombol(tester, 'Tidak ada tanda');
    await tombol(tester, 'Kata berikutnya');
    expect(potongan('بَيْ'), findsOneWidget);
    expect(find.text('Di mana tandanya?'), findsOneWidget);
    await ketuk(tester, potongan('ٱلْ'));
    await tombol(tester, 'Lanjut');

    final kepala = tester.widget<KepalaLatihan>(find.byType(KepalaLatihan));
    expect((kepala.maju, kepala.dari), (2, 2));
    for (final kata in ['وَٱلْعَصْرِ', 'ٱلْإِنسَـٰنَ', 'خُسْرٍ']) {
      await ketuk(tester, find.text(kata));
    }
    expect(kemajuan.pelajaran('2.3').latihan, isNull);
    await tombol(tester, 'Lanjut');

    expect(find.byType(LayarBeranda), findsOneWidget);
    expect(kemajuan.pelajaran('2.3').latihan, isNotNull);
    expect(kemajuan.pelajaran('2.3').keliru, {'ketuk-1'});
    // Selesainya masih tercatat setelah aplikasi dibuka lagi.
    await bukaAplikasi(tester, sesi);
    expect(find.text('Selesai'), findsOneWidget);
    await tombol(tester, 'Ulangi sesi');
    expect(find.text(al.langkah.first.judul), findsOneWidget);
  });

  testWidgets('dilanjutkan dari bagian yang belum selesai', (tester) async {
    final sesi = await baca(tester);
    final [al, tanwin] = sesi.first.pelajaran;
    await bukaAplikasi(tester, sesi);
    await tombol(tester, 'Mulai sesi');
    await tombol(tester, 'Langsung cek');
    await luluskan(tester, al);

    // Ditutup sebelum tombol lanjut diketuk.
    await bukaAplikasi(tester, sesi);
    await tombol(tester, 'Lanjutkan sesi');
    expect(find.text(tanwin.langkah.first.judul), findsOneWidget);
    await tombol(tester, 'Langsung cek');
    await tombol(tester, 'Baca lagi');
    expect(find.text(tanwin.langkah.first.judul), findsOneWidget);
    await tombol(tester, 'Langsung cek');
    await luluskan(tester, tanwin);

    await bukaAplikasi(tester, sesi);
    await tombol(tester, 'Lanjutkan sesi');
    expect(find.byType(LayarRingkasan), findsOneWidget);
    await tombol(tester, 'Baca lagi');
    expect(find.text(al.langkah.first.judul), findsOneWidget);

    await ketuk(tester, find.bySemanticsLabel('Keluar dari pelajaran'));
    await tombol(tester, 'Lanjutkan sesi');
    await tombol(tester, 'Mulai latihan');
    await ketuk(tester, find.bySemanticsLabel('Keluar dari latihan'));
    expect(find.text('Lanjutkan sesi'), findsOneWidget);
  });

  testWidgets('tombol kembali menutup ringkasan istilah dulu, lalu sesinya', (
    tester,
  ) async {
    final kemajuan = await Kemajuan.buka();
    await kemajuan.catatLulus('2.2');
    await kemajuan.catatLulus('2.3');
    await bukaAplikasi(tester, await baca(tester));
    await tombol(tester, 'Lanjutkan sesi');
    await ketuk(tester, find.text('huruf jar'));
    expect(find.byType(TooltipIstilah), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TooltipIstilah), findsNothing);
    expect(find.byType(LayarRingkasan), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LayarRingkasan), findsNothing);
    expect(find.byType(LayarBeranda), findsOneWidget);
  });

  testWidgets('sesi hari ini', (tester) async {
    await bukaAplikasi(tester, await baca(tester));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/beranda.png'),
    );
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('beranda dan ringkasan muat di layar kecil', (tester) async {
    final semua = await baca(tester);
    final kemajuan = await Kemajuan.buka();
    for (final p in semua.expand((s) => s.pelajaran)) {
      await kemajuan.catatLulus(p.id);
    }
    for (final sesi in semua) {
      for (final skala in [1.0, 1.5, 2.0]) {
        await bukaAplikasi(
          tester,
          [sesi],
          ukuran: const Size(320, 568),
          skala: skala,
        );
        await tombol(tester, 'Lanjutkan sesi');
        if (sesi.ringkasan != null) {
          expect(find.byType(LayarRingkasan), findsOneWidget);
        }
      }
    }
  });

  test(
    'pelajaran tanpa latihan digabung dengan pelajaran sesudahnya',
    () async {
      final contoh = await pemuat.pelajaran('2.2');
      const latihan = [_LatihanKosong()];
      final sesi = susunSesi([
        (contoh, const []),
        (contoh, latihan),
        (contoh, latihan),
        (contoh, const []),
      ]);
      expect(
        [for (final s in sesi) (s.pelajaran.length, s.latihan.length)],
        [(2, 1), (1, 1), (1, 0)],
      );
    },
  );

  test('id pelajaran diurutkan menurut kurikulum', () {
    expect(['2.1', '1.10', '1.2', '1.1']..sort(bandingkanPelajaran), [
      '1.1',
      '1.2',
      '1.10',
      '2.1',
    ]);
  });
}

class _LatihanKosong extends Latihan {
  const _LatihanKosong();

  @override
  List<String> get idSoal => const [];

  @override
  Widget tampilkan(int soal, Giliran giliran) => const SizedBox();
}

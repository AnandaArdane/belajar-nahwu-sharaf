import 'package:belajar_nahwu_sharaf/data/jalur.dart';
import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/sesi.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tooltip_istilah.dart';
import 'package:belajar_nahwu_sharaf/layar/ayat.dart';
import 'package:belajar_nahwu_sharaf/layar/beranda.dart';
import 'package:belajar_nahwu_sharaf/layar/jalur.dart';
import 'package:belajar_nahwu_sharaf/layar/judul_pelajaran.dart';
import 'package:belajar_nahwu_sharaf/layar/penjelasan.dart';
import 'package:belajar_nahwu_sharaf/layar/ringkasan.dart';
import 'package:belajar_nahwu_sharaf/layar/selesai.dart';
import 'package:belajar_nahwu_sharaf/layar/sesi.dart';
import 'package:belajar_nahwu_sharaf/layar/sumber.dart';
import 'package:belajar_nahwu_sharaf/layar/teori.dart';
import 'package:belajar_nahwu_sharaf/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'ketuk_teori.dart';
import 'materi_uji.dart';
import 'muat_huruf.dart';

void main() {
  setUpAll(muatHuruf);
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  final pemuat = Pemuat(rootBundle);

  // Hari Rabu, supaya gambar pekan ininya tetap.
  DateTime jam() => DateTime(2026, 12, 23, 9);

  /// Hanya sesi 2.2 dan 2.3, yang digambar lengkap di desain.
  Future<Isi> baca(WidgetTester tester) async =>
      hanyaSesi((await tester.runAsync(pemuat.isi))!, '2.2');

  /// Membuka aplikasi seperti baru dijalankan: kemajuannya dibaca lagi dari
  /// simpanan.
  Future<Kemajuan> bukaAplikasi(
    WidgetTester tester,
    Isi isi, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final kemajuan = await Kemajuan.buka(null, jam);
    await tester.pumpWidget(
      BelajarApp(
        isi,
        kemajuan,
        await DaftarTanda.buka(),
        jam: jam,
        key: UniqueKey(),
      ),
    );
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
    final isi = await baca(tester);
    final kemajuan = await bukaAplikasi(tester, isi);
    final [al, tanwin] = isi.jalur.sesi.first.pelajaran;
    expect((al.id, tanwin.id), ('2.2', '2.3'));

    await tombol(tester, 'Mulai sesi');
    for (final (pelajaran, papan, cek) in [
      (al, ['Belajar', 'BAl2', 'BAl3'], 'CekAl'),
      (tanwin, ['JelasTanwin', 'BTanwin2', 'BTanwin3'], 'CekTanwin'),
    ]) {
      // Pelajaran 2.1 belum lulus, jadi baru ada bekal di 2.3.
      expect(find.byType(LayarJudul), findsOneWidget);
      if (pelajaran == al) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('gambar/judul_pelajaran.png'),
        );
      }
      await tombol(tester, 'Masuk');
      expect(
        find.text('Sudah dipelajari'),
        pelajaran == al ? findsNothing : findsOneWidget,
      );
      await tombol(tester, 'Mulai belajar');
      expect(find.byType(LayarTeori), findsOneWidget);
      await lewatiTeori(tester, pelajaran.teori!);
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

    expect(find.byType(LayarAyat), findsOneWidget);
    expect(find.text('al-Fatihah ayat 7'), findsOneWidget);
    await tombol(tester, 'Lihat arti ayat');
    await tombol(tester, 'Selesai');

    // Lima kata di al-Fatihah berawalan ال dan artinya belum diajarkan.
    expect(find.byType(LayarSelesai), findsOneWidget);
    expect(find.textContaining('5 kata baru'), findsOneWidget);
    expect(find.text('5 dari 29 kata di al-Fatihah'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/selesai.png'),
    );
    await tombol(tester, 'Selesai');

    expect(find.byType(LayarBeranda), findsOneWidget);
    expect(kemajuan.pelajaran('2.3').latihan, isNotNull);
    expect(kemajuan.pelajaran('2.3').keliru, {'ketuk-1'});
    // Selesainya masih tercatat setelah aplikasi dibuka lagi.
    await bukaAplikasi(tester, isi);
    expect(find.text('Sesi hari ini selesai'), findsOneWidget);
    expect(find.text('Latihan lagi'), findsOneWidget);
    await ketuk(tester, find.text('Jalur'));
    await ketuk(tester, find.text('Tanda isim: ال dan tanwin'));
    expect(find.byType(LayarJudul), findsOneWidget);
    expect(find.text(al.judul, findRichText: true), findsOneWidget);
  });

  testWidgets('sesi yang diulang tidak menyalakan kata baru', (tester) async {
    final isi = await baca(tester);
    final kemajuan = await bukaAplikasi(tester, isi);
    final sesi = isi.jalur.sesi.first;
    for (final p in sesi.pelajaran) {
      await kemajuan.catatLulus(p.id);
    }
    final layar = LayarSelesai.dari(
      isi.surah,
      ulang: isi.ulang,
      sesi: sesi,
      kemajuan: kemajuan,
      pertama: false,
      besok: true,
      selesai: () {},
      latihan: () {},
      mulaiUlang: () {},
    );
    expect(layar.baru, isEmpty);
    expect(layar.menyala, hasLength(5));
    await tester.pumpWidget(MaterialApp(home: layar));
    expect(find.textContaining('Sesi hari ini'), findsOneWidget);
    expect(find.textContaining('Besok ada pelajaran baru'), findsNothing);
  });

  testWidgets('dibuka dari jalur, lalu kembali ke jalur', (tester) async {
    final isi = await baca(tester);
    await bukaAplikasi(tester, isi);
    await ketuk(tester, find.text('Jalur'));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/jalur.png'),
    );
    // Tombol di kanan judul membuka sumber data.
    await ketuk(
      tester,
      find.bySemanticsLabel('Sumber data dan soal yang ditandai'),
    );
    expect(find.byType(LayarSumber), findsOneWidget);
    await ketuk(tester, find.bySemanticsLabel('Kembali'));
    await ketuk(tester, find.text('Tanda isim: ال dan tanwin'));
    expect(find.byType(LayarSesi), findsOneWidget);
    await ketuk(tester, find.bySemanticsLabel('Keluar dari pelajaran'));
    expect(find.byType(LayarJalur), findsOneWidget);
  });

  testWidgets('dilanjutkan dari bagian yang belum selesai', (tester) async {
    final isi = await baca(tester);
    final [al, tanwin] = isi.jalur.sesi.first.pelajaran;
    await bukaAplikasi(tester, isi);
    await tombol(tester, 'Mulai sesi');
    await tombol(tester, 'Masuk');
    await tombol(tester, 'Mulai belajar');
    await lewatiTeori(tester, al.teori!);
    await tombol(tester, 'Langsung cek');
    await luluskan(tester, al);

    // Ditutup sebelum tombol lanjut diketuk.
    await bukaAplikasi(tester, isi);
    await tombol(tester, 'Lanjutkan sesi');
    expect(find.text(tanwin.judul, findRichText: true), findsOneWidget);
    await tombol(tester, 'Masuk');
    await tombol(tester, 'Mulai belajar');
    await lewatiTeori(tester, tanwin.teori!);
    expect(find.byType(LayarPenjelasan), findsOneWidget);
    await tombol(tester, 'Langsung cek');
    await tombol(tester, 'Baca lagi');
    expect(find.text(tanwin.langkah.first.judul), findsOneWidget);
    await tombol(tester, 'Langsung cek');
    await luluskan(tester, tanwin);

    await bukaAplikasi(tester, isi);
    await tombol(tester, 'Lanjutkan sesi');
    expect(find.byType(LayarRingkasan), findsOneWidget);
    await tombol(tester, 'Baca lagi');
    expect(find.byType(LayarPenjelasan), findsOneWidget);
    expect(find.text(al.langkah.first.judul), findsOneWidget);

    await ketuk(tester, find.bySemanticsLabel('Keluar dari pelajaran'));
    await tombol(tester, 'Lanjutkan sesi');
    await tombol(tester, 'Mulai latihan');
    await ketuk(tester, find.bySemanticsLabel('Keluar dari latihan'));
    expect(find.text('Lanjutkan sesi'), findsOneWidget);
  });

  testWidgets('versi development selalu membuka sesi dari halaman judul', (
    tester,
  ) async {
    final isi = (await tester.runAsync(Pemuat(rootBundle, bebas: true).isi))!;
    final kemajuan = await bukaAplikasi(tester, isi);
    await tester.tap(find.text('Jalur'));
    await tester.pumpAndSettle();

    Future<void> periksa(Sesi sesi, Pelajaran pelajaran) async {
      final judul = [for (final t in isi.jalur.tahap) ...t.sesi]
          .firstWhere((b) => b.sesi == sesi)
          .judul;
      await ketuk(tester, find.text(judul).first);
      expect(
        tester.widget<LayarJudul>(find.byType(LayarJudul)).pelajaran.id,
        pelajaran.id,
      );
      await tester.tap(find.bySemanticsLabel('Keluar dari pelajaran'));
      await tester.pumpAndSettle();
    }

    for (final sesi in isi.jalur.sesi) {
      if (sesi is Penutup) continue;
      for (final p in sesi.pelajaran) {
        await periksa(sesi, p);
        await kemajuan.catatLulus(p.id);
        await tester.pumpAndSettle();
      }
      // Ditinggal sebelum latihannya selesai.
      await periksa(sesi, sesi.pelajaran.first);
      await kemajuan.catatLatihan(sesi.idLatihan, {});
      await tester.pumpAndSettle();
      await periksa(sesi, sesi.pelajaran.first);
    }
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
    // Bagian Ayat bisa dibuka langsung, lalu kembali ke Beranda.
    await ketuk(tester, find.text('Ayat'));
    expect(find.byType(LayarAyat), findsOneWidget);
    await ketuk(tester, find.bySemanticsLabel('Tutup'));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/beranda.png'),
    );
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('beranda dan ringkasan muat di layar kecil', (tester) async {
    final isi = (await tester.runAsync(pemuat.isi))!;
    final kemajuan = await Kemajuan.buka();
    for (final p in isi.jalur.sesi.expand((s) => s.pelajaran)) {
      await kemajuan.catatLulus(p.id);
    }
    for (final sesi in isi.jalur.sesi) {
      for (final skala in [1.0, 1.5, 2.0]) {
        await bukaAplikasi(
          tester,
          (
            materi: isi.materi,
            jalur: Jalur([
              for (final t in isi.jalur.tahap)
                TahapJalur(
                  nomor: t.nomor,
                  nama: t.nama,
                  isi: t.isi,
                  jenis: t.jenis,
                  sesi: [...t.sesi.where((s) => s.sesi == sesi)],
                ),
            ]),
            surah: isi.surah,
            latihan: isi.latihan,
            sumber: isi.sumber,
            ulang: isi.ulang,
            putaran: isi.putaran,
          ),
          ukuran: const Size(320, 568),
          skala: skala,
        );
        await tombol(tester, sesi is Penutup ? 'Mulai sesi' : 'Lanjutkan sesi');
        if (sesi.ringkasan != null) {
          expect(find.byType(LayarRingkasan), findsOneWidget);
        }
      }
    }
  });

  test('id pelajaran diurutkan menurut kurikulum', () {
    expect(['2.1', '1.10', '1.2', '1.1']..sort(bandingkanPelajaran), [
      '1.1',
      '1.2',
      '1.10',
      '2.1',
    ]);
  });
}

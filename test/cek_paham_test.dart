import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/cek_paham.dart';
import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kalimat.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_pelajaran.dart';
import 'package:belajar_nahwu_sharaf/layar/cek_paham.dart';
import 'package:belajar_nahwu_sharaf/layar/penjelasan.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'muat_huruf.dart';
import 'uji_cek_paham.dart';

const _contoh11 = 'alat/pelajaran/uji/1.1.json';

void main() {
  setUpAll(muatHuruf);
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  final pemuat = Pemuat(rootBundle);

  Future<Pelajaran> baca(WidgetTester tester, String sumber) async =>
      (await tester.runAsync(
        () async => sumber.endsWith('.json')
            ? Pelajaran.baca(
                jsonDecode(File(sumber).readAsStringSync()),
                await pemuat.materi,
              )
            : await pemuat.pelajaran(sumber),
      ))!;

  void aturLayar(
    WidgetTester tester, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
  }) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> pasang(
    WidgetTester tester,
    Pelajaran pelajaran, {
    LetakBagian bagian = (ke: 2, dari: 5),
    String namaLanjut = 'Mulai latihan',
    VoidCallback? keluar,
    VoidCallback? bacaLagi,
    VoidCallback? lanjut,
    void Function(String)? tandai,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: LayarCekPaham(
          pelajaran,
          key: UniqueKey(),
          bagian: bagian,
          keluar: keluar ?? () {},
          bacaLagi: bacaLagi ?? () {},
          namaLanjut: namaLanjut,
          lanjut: lanjut ?? () {},
          tandai: tandai,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ketuk(WidgetTester tester, Finder apa) async {
    await tester.ensureVisible(apa);
    await tester.pumpAndSettle();
    await tester.tap(apa);
    await tester.pumpAndSettle();
  }

  Future<void> pilih(WidgetTester tester, int i) =>
      ketuk(tester, find.byType(KartuPilihan).at(i));

  Future<void> tombol(WidgetTester tester, String teks) =>
      ketuk(tester, find.text(teks).last);

  Finder runtut(int jumlah) => find.bySemanticsLabel('$jumlah dari 2 benar');

  String umpan(WidgetTester tester) => tester
      .widget<Kalimat>(find.byType(Kalimat))
      .potongan
      .map((p) => p.teks)
      .join();

  group('sama dengan desain', () {
    // Papan: belum dijawab, soal kedua keliru, dan lulus di soal kedua.
    for (final (sumber, bagian, namaLanjut, awal, salah, lulus) in [
      (
        '2.2',
        (ke: 2, dari: 5),
        'Lanjut ke tanwin',
        'CekAl',
        'CekAlSalah',
        'CekAlLulus',
      ),
      (
        '2.3',
        (ke: 4, dari: 5),
        'Lihat ringkasan',
        'CekTanwin',
        null,
        'CekTanwinLulus',
      ),
      (
        _contoh11,
        (ke: 2, dari: 2),
        'Mulai latihan',
        'P11Cek',
        'P11CekSalah',
        'P11CekLulus',
      ),
      (
        'test/data/pelajaran/fiil.json',
        (ke: 2, dari: 2),
        'Mulai latihan',
        'CekFiil',
        'CekFiilSalah',
        null,
      ),
      (
        'test/data/pelajaran/huruf.json',
        (ke: 2, dari: 2),
        'Mulai latihan',
        'CekHuruf',
        'CekHurufSalah',
        null,
      ),
    ]) {
      testWidgets(awal, (tester) async {
        final pelajaran = await baca(tester, sumber);
        final soal = pelajaran.cek.soal;
        aturLayar(tester);
        Future<void> buka() => pasang(
          tester,
          pelajaran,
          bagian: bagian,
          namaLanjut: namaLanjut,
          tandai: (_) {},
        );
        Future<void> cocok(String nama) => expectLater(
          find.byType(LayarCekPaham),
          matchesGoldenFile('golden/$nama.png'),
        );

        await buka();
        await cocok(awal);
        if (salah != null) {
          await tombol(tester, 'Saya belum yakin');
          await tombol(tester, 'Soal lain');
          await pilih(tester, 0);
          await cocok(salah);
        }
        if (lulus != null) {
          await buka();
          await pilih(tester, soal[0].jawab);
          await tombol(tester, 'Soal lain');
          await pilih(tester, soal[1].jawab);
          await cocok(lulus);
        }
      });
    }
  });

  testWidgets(
    'dua jawaban benar berturut-turut membuka pembahasan berikutnya',
    (tester) async {
      aturLayar(tester);
      final semua = [await baca(tester, '2.2'), await baca(tester, '2.3')];
      await tester.pumpWidget(AlurUji(semua, await Kemajuan.buka()));
      await tester.pumpAndSettle();
      await tombol(tester, 'Langsung cek');
      expect(find.byType(LayarCekPaham), findsOneWidget);

      await pilih(tester, semua[0].cek.soal[0].jawab);
      expect(find.text('Lanjut'), findsNothing);
      await tombol(tester, 'Soal lain');
      await pilih(tester, semua[0].cek.soal[1].jawab);
      await tombol(tester, 'Lanjut');

      expect(find.byType(LayarPenjelasan), findsOneWidget);
      expect(find.text(semua[1].langkah.first.judul), findsOneWidget);
    },
  );

  testWidgets('lulus tersimpan sebelum tombol lanjut diketuk', (tester) async {
    aturLayar(tester);
    final semua = [await baca(tester, '2.2'), await baca(tester, '2.3')];
    // Setiap kali dibuka, kemajuannya dibaca lagi dari simpanan.
    Future<void> bukaAplikasi() async {
      await tester.pumpWidget(
        AlurUji(semua, await Kemajuan.buka(), key: UniqueKey()),
      );
      await tester.pumpAndSettle();
    }

    await bukaAplikasi();
    await tombol(tester, 'Langsung cek');
    await pilih(tester, semua[0].cek.soal[0].jawab);
    await bukaAplikasi();
    expect(find.text(semua[0].langkah.first.judul), findsOneWidget);

    await tombol(tester, 'Langsung cek');
    await pilih(tester, semua[0].cek.soal[0].jawab);
    await tombol(tester, 'Soal lain');
    await pilih(tester, semua[0].cek.soal[1].jawab);
    await bukaAplikasi();
    expect(find.text(semua[1].langkah.first.judul), findsOneWidget);
  });

  testWidgets('keliru dan belum yakin mengulang hitungan dari nol', (
    tester,
  ) async {
    aturLayar(tester);
    final pelajaran = await baca(tester, '2.2');
    final soal = pelajaran.cek.soal;
    var lanjut = 0;
    await pasang(tester, pelajaran, lanjut: () => lanjut++);
    int kunci(int ke) => soal[ke % soal.length].jawab;

    await pilih(tester, kunci(0));
    expect(runtut(1), findsOneWidget);
    await tombol(tester, 'Soal lain');

    await pilih(tester, (kunci(1) + 1) % 4);
    expect(find.text('Belum tepat'), findsOneWidget);
    expect(runtut(0), findsOneWidget);
    // Jawaban tidak bisa diganti setelah penjelasannya terlihat.
    await pilih(tester, kunci(1));
    expect(runtut(0), findsOneWidget);
    await tombol(tester, 'Soal lain');

    await pilih(tester, kunci(2));
    await tombol(tester, 'Soal lain');
    await tombol(tester, 'Saya belum yakin');
    expect(find.text('Tidak apa-apa'), findsOneWidget);
    expect(umpan(tester), soal[3].penjelasan);
    expect(runtut(0), findsOneWidget);
    await tombol(tester, 'Soal lain');

    // Setelah soal terakhir, kembali ke soal pertama.
    await pilih(tester, kunci(4));
    await tombol(tester, 'Soal lain');
    expect(find.text('Mulai latihan'), findsNothing);
    await pilih(tester, kunci(5));
    expect(find.text('Kamu sudah paham'), findsOneWidget);
    expect(umpan(tester), pelajaran.cek.lulus);
    expect(find.text('Soal lain'), findsNothing);
    await tombol(tester, 'Mulai latihan');
    expect(lanjut, 1);
  });

  testWidgets('tombol keluar, baca lagi, dan tandai', (tester) async {
    aturLayar(tester);
    final pelajaran = await baca(tester, '2.2');
    var keluar = 0;
    var bacaLagi = 0;
    final ditandai = <String>[];
    await pasang(
      tester,
      pelajaran,
      keluar: () => keluar++,
      bacaLagi: () => bacaLagi++,
      tandai: ditandai.add,
    );
    await ketuk(tester, find.bySemanticsLabel('Keluar dari pelajaran'));
    expect(keluar, 1);
    await tombol(tester, 'Baca lagi');
    expect(bacaLagi, 1);

    expect(find.text('Tandai'), findsNothing);
    await tombol(tester, 'Saya belum yakin');
    await tombol(tester, 'Baca lagi');
    expect(bacaLagi, 2);
    await tombol(tester, 'Tandai');
    expect(ditandai, [pelajaran.cek.soal.first.id]);

    // Tanpa tempat menyimpan tandanya, tombolnya tidak ditampilkan.
    await pasang(tester, pelajaran);
    await tombol(tester, 'Saya belum yakin');
    expect(find.text('Tandai'), findsNothing);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua soal muat di layar kecil', (tester) async {
    final id = (await tester.runAsync(pemuat.daftarPelajaran))!;
    expect(id, isNotEmpty);
    for (final sumber in [...id, _contoh11]) {
      final pelajaran = await baca(tester, sumber);
      for (final skala in [1.0, 1.5, 2.0]) {
        aturLayar(tester, ukuran: const Size(320, 568), skala: skala);
        await pasang(tester, pelajaran, tandai: (_) {});
        for (final s in pelajaran.cek.soal) {
          await pilih(tester, (s.jawab + 1) % 4);
          // Penjelasannya langsung terlihat tanpa menggulir.
          final penjelasan = tester.getRect(find.byType(Kalimat));
          final tombolBawah = tester.getRect(
            find.widgetWithText(TextButton, 'Soal lain'),
          );
          expect(penjelasan.bottom, lessThanOrEqualTo(tombolBawah.top));
          await tombol(tester, 'Soal lain');
        }
      }
    }
  });

  testWidgets('penjelasan jawaban disusun dari data', (tester) async {
    final arti = (await baca(tester, _contoh11)).cek;
    expect(arti.jenis, JenisCek.pilihArti);
    expect(arti.soal[1].kata!.surah, 'Qaf');
    expect(arti.soal[1].pilihan.map((p) => p.umpan), [
      'قَلْب berarti hati. Ilmu adalah عِلْم.',
      'قَلْب berarti hati. Cobaan adalah فِتْنَة.',
      'قَلْب berarti hati. Ingat kata kalbu.',
      'قَلْب berarti hati. Pena adalah قَلَم.',
    ]);
    expect(
      arti.soal[2].pilihan[1].umpan,
      'فِتْنَة berarti cobaan. Itu arti fitnah di bahasa Indonesia.',
    );

    final kata = (await baca(tester, '2.2')).cek;
    expect(kata.jenis, JenisCek.pilihKata);
    expect(kata.soal[1].pilihan.map((p) => p.umpan).take(3), [
      'Pada أَلْقِ, alif dan lam adalah huruf asli katanya. '
          'ٱلْبَيْتِ diawali ال, jadi isim.',
      'Di awal نَصْرُ tidak ada ال. ٱلْبَيْتِ diawali ال, jadi isim.',
      'ٱلْبَيْتِ diawali ال, jadi isim.',
    ]);
  });

  testWidgets('kata Arab di dua kalimat bersebelahan tidak bertukar tempat', (
    tester,
  ) async {
    aturLayar(tester, ukuran: const Size(900, 844));
    await pasang(tester, await baca(tester, '2.2'));
    await pilih(tester, 0);
    final paragraf = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byType(Kalimat),
        matching: find.byType(RichText),
      ),
    );
    final teks = paragraf.text.toPlainText();
    double letak(String kata) {
      final awal = teks.indexOf(kata);
      return paragraf
          .getBoxesForSelection(
            TextSelection(baseOffset: awal, extentOffset: awal + kata.length),
          )
          .first
          .left;
    }

    expect(letak('ال'), lessThan(letak('ٱلْحَمْدُ')));
  });

  test('jenis cek paham yang tidak dikenal ditolak', () async {
    final materi = await pemuat.materi;
    expect(
      () => CekPaham.baca({'jenis': 'tebak', 'soal': []}, materi),
      throwsFormatException,
    );
  });
}

import 'dart:convert';

import 'package:belajar_nahwu_sharaf/data/ketuk_tanda.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_pelajaran.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tooltip_istilah.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'contoh_ketuk_tanda.dart';
import 'materi_uji.dart';
import 'muat_huruf.dart';
import 'tanda_uji.dart';

void main() {
  setUpAll(muatHuruf);
  setUp(siapkanTanda);

  final pemuat = Pemuat(rootBundle);

  /// Semua latihan `ketuk-tanda` di `data/pelajaran/`, menurut id pelajaran.
  Future<Map<String, LatihanKetukTanda>> bacaSemua() async {
    final materi = await pemuat.materi;
    return {
      for (final id in await pemuat.daftarPelajaran())
        for (final Json l in jsonDecode(
          await rootBundle.loadString('data/pelajaran/$id.json'),
        )['latihan'])
          if (l['jenis'] == 'ketuk-tanda')
            id: LatihanKetukTanda.baca(l, materi, pelajaran: id),
    };
  }

  Future<void> pasang(
    WidgetTester tester,
    LatihanKetukTanda latihan, {
    int mulai = 0,
    Size ukuran = const Size(390, 844),
    double skala = 1,
    Widget? kepala,
    void Function(String id, bool pernahKeliru)? lapor,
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
        home: ContohKetukTanda(
          latihan,
          key: UniqueKey(),
          mulai: mulai,
          kepala: kepala,
          lapor: lapor,
          tandai: penandaUji,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<LatihanKetukTanda> latihan23(WidgetTester tester) async =>
      (await tester.runAsync(bacaSemua))!['2.3']!;

  Future<void> ketuk(WidgetTester tester, Finder sasaran) async {
    await tester.ensureVisible(sasaran);
    await tester.tap(sasaran);
    await tester.pumpAndSettle();
  }

  Finder bagian(SoalKetukTanda soal, int i) => find.byWidgetPredicate(
    (w) =>
        w is TeksArab &&
        w.ukuran == 48 &&
        w.potongan.single.teks == bagianTerpisah(soal.kata.bagian)[i],
  );

  testWidgets('sama dengan desain', (tester) async {
    final latihan = await latihan23(tester);
    await pasang(tester, latihan);
    await expectLater(
      find.byType(ContohKetukTanda),
      matchesGoldenFile('golden/LatKetuk.png'),
    );

    await pasang(tester, latihan, mulai: 1);
    await ketuk(tester, bagian(latihan.soal[1], 0));
    await ketuk(tester, bagian(latihan.soal[1], 2));
    await expectLater(
      find.byType(ContohKetukTanda),
      matchesGoldenFile('golden/JLatKetuk.png'),
    );
  });

  testWidgets('istilah di penjelasan jawaban membuka ringkasannya', (
    tester,
  ) async {
    final asli = await latihan23(tester);
    final data = bacaJson('test/data/ketuk_istilah.json');
    final materi = materiUji();
    final soal = SoalKetukTanda(
      nama: 'Tanda ال',
      id: 'istilah',
      kata: KataArab.baca(data['kata'], materi),
      tanda: {
        for (final MapEntry(:key, :value) in (data['tanda'] as Json).entries)
          int.parse(key): value,
      },
      alasan: bacaKalimat(data['alasan'], materi, pelajaran: data['pelajaran']),
    );
    final latihan = LatihanKetukTanda(
      judul: asli.judul,
      petunjuk: asli.petunjuk,
      bukan: asli.bukan,
      terlewat: asli.terlewat,
      // Soal kedua supaya tombolnya "Kata berikutnya".
      soal: [soal, asli.soal.first],
    );
    // Tes biasanya menggambar bayangan sebagai bidang hitam.
    debugDisableShadows = false;
    try {
      await pasang(
        tester,
        latihan,
        kepala: KepalaPelajaran(
          materi: 'Tanda isim: tanwin',
          bagian: (ke: 4, dari: 5),
          keluar: () {},
          pintasan: 'Lewati',
          ketukPintasan: () {},
        ),
      );
      for (final i in [0, 1, 2]) {
        await ketuk(tester, bagian(soal, i));
      }
      await ketuk(tester, find.text(data['istilah']));
      expect(find.byType(TooltipIstilah), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('golden/${data['papan']}.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  });

  testWidgets('setiap ketukan langsung dijelaskan', (tester) async {
    final latihan = await latihan23(tester);
    final soal = latihan.soal.first;
    final hasil = <(String, bool)>[];
    await pasang(
      tester,
      latihan,
      lapor: (id, keliru) => hasil.add((id, keliru)),
    );
    expect(find.text('Di mana tandanya?'), findsOneWidget);
    expect(find.text('Tandai'), findsNothing);

    await ketuk(tester, bagian(soal, 1));
    expect(find.text('Bukan di situ'), findsOneWidget);
    expect(find.text('Bukan'), findsOneWidget);
    await ketuk(tester, find.text('Tidak ada tanda'));
    expect(find.text('Masih ada tandanya'), findsOneWidget);
    await ketuk(tester, bagian(soal, 0));
    expect(find.text('Benar'), findsOneWidget);
    expect(find.text(soal.tanda[0]!), findsOneWidget);
    expect(find.text('Tandai'), findsOneWidget);
    // Jawaban yang sudah benar tidak bisa diubah lagi.
    await ketuk(tester, bagian(soal, 2));
    expect(find.text('Bukan'), findsOneWidget);
    expect(find.text('Benar'), findsOneWidget);

    await ketuk(tester, find.text('Kata berikutnya'));
    await ketuk(tester, bagian(latihan.soal[1], 2));
    await ketuk(tester, find.text('Kata berikutnya'));
    expect(hasil, [(soal.id, true), (latihan.soal[1].id, false)]);
  });

  testWidgets('kata tanpa tanda dijawab dengan "Tidak ada tanda"', (
    tester,
  ) async {
    final latihan = await latihan23(tester);
    final ke = latihan.soal.indexWhere((s) => s.tanda.isEmpty);
    await pasang(tester, latihan, mulai: ke);
    for (var i = 0; i < latihan.soal[ke].kata.bagian.length; i++) {
      await ketuk(tester, bagian(latihan.soal[ke], i));
      expect(find.text('Bukan di situ'), findsOneWidget);
    }
    await ketuk(tester, find.text('Tidak ada tanda'));
    expect(find.text('Benar, tidak ada'), findsOneWidget);
    // Karena sempat keliru, soal ini masih akan diulang.
    expect(find.text('Kata berikutnya'), findsOneWidget);

    await pasang(tester, latihan, mulai: ke);
    await ketuk(tester, find.text('Tidak ada tanda'));
    expect(find.text('Lanjut'), findsOneWidget);
  });

  testWidgets('kata bertanda dua selesai setelah keduanya ditemukan', (
    tester,
  ) async {
    final asli = await latihan23(tester);
    final soal = SoalKetukTanda(
      nama: 'Tanda ال',
      id: 'dua',
      kata: asli.soal.first.kata,
      tanda: const {0: 'A', 2: 'B'},
      alasan: asli.soal.first.alasan,
    );
    final latihan = LatihanKetukTanda(
      judul: asli.judul,
      petunjuk: asli.petunjuk,
      bukan: asli.bukan,
      terlewat: asli.terlewat,
      soal: [soal],
    );
    await pasang(tester, latihan);
    await ketuk(tester, bagian(soal, 2));
    expect(find.text('Benar, masih ada lagi'), findsOneWidget);
    await ketuk(tester, bagian(soal, 0));
    expect(find.text('Benar'), findsOneWidget);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua latihan di data/ muat di layar kecil', (tester) async {
    final semua = (await tester.runAsync(bacaSemua))!;
    expect(semua, isNotEmpty);
    for (final latihan in semua.values) {
      for (final skala in [1.0, 1.5, 2.0]) {
        await pasang(
          tester,
          latihan,
          ukuran: const Size(320, 568),
          skala: skala,
        );
        for (final soal in latihan.soal) {
          for (final i in soal.tanda.keys) {
            await ketuk(tester, bagian(soal, i));
          }
          if (soal.tanda.isEmpty) {
            await ketuk(tester, find.text('Tidak ada tanda'));
          }
          // Penjelasannya terlihat tanpa menggulir.
          final judul = find.textContaining(RegExp(r'^Benar'));
          expect(judul.hitTestable(), findsOneWidget);
          await ketuk(tester, find.textContaining(RegExp('berikutnya|Lanjut')));
        }
      }
    }
  });

  test('bagian kata tetap berbentuk seperti di dalam katanya', () {
    for (final (bagian, hasil) in [
      (['ٱلْ', 'بَيْ', 'تِ'], ['ٱلْـ', 'ـبَيْـ', 'ـتِ']),
      // Alif, dal, dan ra tidak bersambung ke huruf sesudahnya.
      (['أَ', 'حَ', 'دٌ'], ['أَ', 'حَـ', 'ـدٌ']),
      (['رَ', 'بُّ', 'كَ'], ['رَ', 'بُّـ', 'ـكَ']),
      // Garis sambung dari teks Tanzil tidak ditulis dua kali.
      (['ٱلْإِنسَـٰ', 'نَ'], ['ٱلْإِنسَـٰ', 'ـنَ']),
      // Hamzah tidak bersambung ke kedua sisi.
      (['شَىْ', 'ءٍ'], ['شَىْ', 'ءٍ']),
    ]) {
      expect(bagianTerpisah(bagian), hasil);
    }
  });
}

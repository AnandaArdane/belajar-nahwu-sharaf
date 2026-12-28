import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';
import 'tanda_uji.dart';

// Isinya sama dengan papan P11Pasang di desain.
const _desain = 'data/pelajaran/1.1.json';

// Ke-40 kata di data/kosakata/tahap-1.json, delapan babak.
const _semuaKata = 'alat/pelajaran/uji/pasang-tahap-1.json';

void main() {
  setUpAll(muatHuruf);
  setUp(siapkanTanda);

  final materi = materiUji();
  String ar(String id) => materi.kosakata(id)['ar'];
  String arti(String id) => materi.kosakata(id)['arti'][0]['arti'];

  Future<void> pasang(
    WidgetTester tester,
    Json berkas, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
    ValueChanged<Set<String>>? selesai,
    Penanda? tandai,
    String? teksAkhir = 'Selesai',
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
        home: LayarLatihan(
          bacaLatihan(berkas, materi),
          materi: 'Kata yang sudah dikenal',
          key: UniqueKey(),
          keluar: () {},
          selesai: selesai ?? (_) {},
          tandai: tandai,
          teksAkhir: teksAkhir,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ketuk(WidgetTester tester, Finder tujuan) async {
    await tester.ensureVisible(tujuan);
    await tester.pumpAndSettle();
    await tester.tap(tujuan);
    await tester.pumpAndSettle();
  }

  // Setelah cocok, artinya juga tertulis di bawah katanya. Yang di kolom arti
  // selalu lebih dulu di barisnya, tetapi belum tentu di barisnya yang pertama.
  Finder kartuArti(String id) => find.byWidgetPredicate(
    (w) =>
        w is Text &&
        w.data?.replaceAll('\n', ' ') == arti(id) &&
        w.style == null,
    skipOffstage: false,
  );
  Finder kartuKata(String id) => find.byWidgetPredicate(
    (w) => w is TeksArab && w.potongan.single.teks == ar(id),
    skipOffstage: false,
  );

  Future<void> cocokkan(WidgetTester tester, String id) async {
    await ketuk(tester, kartuKata(id));
    await ketuk(tester, kartuArti(id));
  }

  (int, int) kemajuan(WidgetTester tester) {
    final kepala = tester.widget<KepalaLatihan>(find.byType(KepalaLatihan));
    return (kepala.maju, kepala.dari);
  }

  testWidgets('sama dengan desain', (tester) async {
    Future<void> samakan(String papan) => expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/$papan.png'),
    );
    await pasang(tester, bacaJson(_desain), tandai: penandaUji);
    await samakan('P11Pasang');
    await cocokkan(tester, 'kitab');
    await ketuk(tester, kartuKata('ilm'));
    await samakan('PasangPilih');
    await ketuk(tester, kartuArti('qalb'));
    await samakan('PasangSalah');
    for (final id in ['ilm', 'qalb', 'qalam', 'fitnah']) {
      await cocokkan(tester, id);
    }
    await samakan('PasangHabis');
  });

  testWidgets('yang keliru dan belum yakin dicatat per kata', (tester) async {
    final hasil = <Set<String>>[];
    await pasang(tester, bacaJson(_desain), selesai: hasil.add);
    expect(kemajuan(tester), (0, 5));

    // Bisa dimulai dari artinya, dan pilihannya bisa diganti.
    await ketuk(tester, kartuArti('qalb'));
    expect(find.text('Kata mana yang berarti hati?'), findsOneWidget);
    await ketuk(tester, kartuArti('ilm'));
    expect(find.text('Kata mana yang berarti ilmu?'), findsOneWidget);

    // Yang dibuka adalah pasangan yang sedang dicari.
    await ketuk(tester, find.text('Saya belum yakin'));
    expect(find.text('Tidak apa-apa'), findsOneWidget);
    expect(find.textContaining('berarti ilmu.'), findsOneWidget);
    expect(kemajuan(tester), (1, 5));

    // Yang keliru tidak terpasang, dan bisa dicoba lagi.
    await ketuk(tester, kartuKata('kitab'));
    await ketuk(tester, kartuArti('qalb'));
    expect(find.text('Belum cocok'), findsOneWidget);
    expect(find.text('Bukan'), findsNWidgets(2));
    expect(kemajuan(tester), (1, 5));
    await ketuk(tester, kartuKata('kitab'));
    expect(find.text('Bukan'), findsNothing);
    await ketuk(tester, kartuArti('kitab'));
    expect(find.text('Cocok'), findsOneWidget);
    expect(kemajuan(tester), (2, 5));

    // Yang sudah terpasang tidak bisa diketuk lagi.
    await ketuk(tester, kartuKata('kitab'));
    expect(find.text('Cocok'), findsOneWidget);

    // Tanpa pilihan, yang dibuka kata pertama yang belum terpasang.
    await ketuk(tester, find.text('Saya belum yakin'));
    expect(find.textContaining('berarti hati.'), findsOneWidget);
    await cocokkan(tester, 'qalam');
    await cocokkan(tester, 'fitnah');
    expect(kemajuan(tester), (5, 5));
    expect(
      find.textContaining(
        '${ar('ilm')}، ${ar('kitab')}، ${ar('qalb')}',
        findRichText: true,
      ),
      findsOneWidget,
    );

    // Babaknya selesai tanpa diulang. Yang dicatat katanya.
    await ketuk(tester, find.text('Selesai'));
    expect(hasil, [
      {'kata:ilm', 'kata:kitab', 'kata:qalb'},
    ]);
  });

  testWidgets('bisa dimainkan dengan ke-40 kata saja', (tester) async {
    final json = bacaJson(_semuaKata);
    final dimainkan = <String>{};
    final hasil = <Set<String>>[];
    await pasang(tester, json, selesai: hasil.add);
    final List babak = json['latihan'][0]['soal'];
    for (final (i, Json b) in babak.indexed) {
      // Beberapa babak dihitung per babak.
      expect(kemajuan(tester), (i, 8));
      for (final String id in b['kata']) {
        await cocokkan(tester, id);
        dimainkan.add(id);
      }
      expect(
        find.text('Tidak ada yang keliru. Kelima kata ini muncul lagi besok.'),
        findsOneWidget,
      );
      await ketuk(tester, find.byType(Tombol));
    }
    final Json kosakata = bacaJson('data/kosakata/tahap-1.json');
    expect(dimainkan, {for (final k in kosakata['kata']) k['id']});
    expect(dimainkan, hasLength(40));
    expect(hasil, [isEmpty]);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua kata muat di layar kecil', (tester) async {
    final json = bacaJson(_semuaKata);
    for (final skala in [1.0, 1.5, 2.0]) {
      await pasang(
        tester,
        json,
        ukuran: const Size(320, 568),
        skala: skala,
        tandai: penandaUji,
      );
      for (final Json b in json['latihan'][0]['soal']) {
        for (final String id in b['kata']) {
          // Dibuka satu per satu, supaya setiap penjelasannya tampil.
          await cocokkan(tester, id);
          final tombol = tester.getRect(find.byType(Tombol));
          expect(tombol.bottom, 548);
          final tulisan = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: kartuArti(id),
              matching: find.byType(RichText),
              skipOffstage: false,
            ),
          );
          // Tidak ada kata yang dipenggal: baris terpanjangnya muat.
          expect(
            tulisan.getMinIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(tulisan.size.width + 0.01),
            reason: '${arti(id)} di skala $skala',
          );
        }
        await ketuk(tester, find.byType(Tombol));
      }
    }
  });

  testWidgets('layar tidak bergerak selama memilih', (tester) async {
    await pasang(tester, bacaJson(_desain), ukuran: const Size(320, 568));
    final awal = tester.getTopLeft(kartuKata('kitab'));
    await tester.tap(kartuKata('kitab'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(kartuKata('kitab')), awal);
    // Hasilnya terlihat tanpa menggulir sendiri.
    await tester.tap(kartuArti('qalb'));
    await tester.pumpAndSettle();
    final penjelasan = tester.getRect(find.textContaining('bukan hati'));
    expect(
      penjelasan.bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(Tombol)).top),
    );
  });

  test('babak yang tidak bisa diselesaikan ditolak', () {
    for (final Json ubah in [
      {
        'kata': ['kitab', 'ilm', 'qalb', 'qalam', 'min'],
      },
      {
        'kata': ['kitab', 'ilm', 'qalb', 'qalam', 'kitab'],
      },
      {
        'arti': ['kitab', 'ilm', 'qalb', 'qalam'],
      },
      {'ingat': <String, dynamic>{}},
    ]) {
      final json = bacaJson(_desain);
      (json['latihan'][0]['soal'][0] as Json).addAll(ubah);
      expect(() => bacaLatihan(json, materi), throwsFormatException);
    }
  });
}

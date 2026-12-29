import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/gaya/warna.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/kerangka_panel.dart';
import 'package:belajar_nahwu_sharaf/komponen/kerangka_ungu.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';
import 'tanda_uji.dart';

// Isi papan Pilah di desain. Alasan soal keduanya memakai istilah Tahap 5.
const _desain = 'test/data/latihan/pilah-desain.json';

// Contoh yang lolos pemeriksaan isi di alat/pelajaran.
const _contoh = 'alat/pelajaran/uji/pilah-fatihah.json';

const _nama = {'isim': 'Isim', 'fiil': "Fi'il", 'huruf': 'Huruf'};

void main() {
  setUpAll(muatHuruf);
  setUp(siapkanTanda);

  final pemuat = Pemuat(rootBundle);

  Future<List<Latihan>> baca(WidgetTester tester, String nama) async =>
      (await tester.runAsync(
        () async => bacaLatihan(bacaJson(nama), await pemuat.materi),
      ))!;

  Future<void> pasang(
    WidgetTester tester,
    List<Latihan> latihan, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
    ValueChanged<Set<String>>? selesai,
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
          latihan,
          materi: 'Memilah setiap kata',
          key: UniqueKey(),
          keluar: () {},
          selesai: selesai ?? (_) {},
          tandai: penandaUji,
          teksAkhir: 'Lihat hasilnya',
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ketuk(WidgetTester tester, String teks) async {
    final tujuan = find.text(teks);
    await tester.ensureVisible(tujuan);
    await tester.pumpAndSettle();
    await tester.tap(tujuan);
    await tester.pumpAndSettle();
  }

  (int, int) kemajuan(WidgetTester tester) {
    final kepala = tester.widget<KepalaLatihan>(find.byType(KepalaLatihan));
    return (kepala.maju, kepala.dari);
  }

  testWidgets('sama dengan desain', (tester) async {
    final pilah = await baca(tester, _desain);
    for (final (papan, jawaban) in [
      ('Pilah', null),
      ('JawabBenar', "Fi'il"),
      ('JawabKeliru', 'Isim'),
    ]) {
      // Di desain, ini latihan pertama dari enam.
      await pasang(tester, [for (var i = 0; i < 6; i++) ...pilah]);
      if (jawaban != null) await ketuk(tester, jawaban);
      await expectLater(
        find.byType(LayarLatihan),
        matchesGoldenFile('golden/$papan.png'),
      );
    }
  });

  testWidgets('hanya bagian yang ditanyakan yang menyala', (tester) async {
    final soal = bacaJson(_desain)['latihan'][0]['soal'];
    await pasang(tester, await baca(tester, _desain));
    List<(String, Color?)> warna() => [
      for (final p in tester.widget<TeksArab>(find.byType(TeksArab)).potongan)
        (p.teks, p.warna),
    ];
    expect(warna(), [(soal[0]['kata']['teks'], Warna.kuning)]);
    await ketuk(tester, "Fi'il");
    await ketuk(tester, 'Lanjut');
    await ketuk(tester, 'Isim');
    await ketuk(tester, 'Lanjut');
    final [wau, iyyaka] = soal[2]['kata']['bagian'] as List;
    expect(warna(), [(wau, Warna.kuning), (iyyaka, Warna.garisPudar)]);
  });

  testWidgets('soal yang keliru diulang sampai benar', (tester) async {
    final hasil = <Set<String>>[];
    await pasang(tester, await baca(tester, _desain), selesai: hasil.add);
    expect(find.textContaining('Soal 1 dari 3'), findsOneWidget);
    expect(kemajuan(tester), (0, 3));

    await ketuk(tester, 'Huruf');
    expect(find.text('Belum tepat'), findsOneWidget);
    // Yang dijelaskan jawabannya, bukan pilihannya.
    expect(find.textContaining("Fi'il. Ini kata kerja"), findsOneWidget);
    // Jawabannya tidak bisa diganti.
    await ketuk(tester, "Fi'il");
    expect(find.text('Belum tepat'), findsOneWidget);
    expect(kemajuan(tester), (0, 3));
    await ketuk(tester, 'Lanjut');

    expect(find.textContaining('Soal 2 dari 3'), findsOneWidget);
    await ketuk(tester, 'Isim');
    expect(find.text('Benar'), findsOneWidget);
    expect(kemajuan(tester), (1, 3));
    await ketuk(tester, 'Lanjut');

    // Diulang dengan tombolnya: hasil terakhir yang dipakai.
    await ketuk(tester, 'Isim');
    await tester.tap(find.bySemanticsLabel('Coba soal ini lagi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Soal 3 dari 3'), findsOneWidget);
    await ketuk(tester, 'Huruf');
    await ketuk(tester, 'Lanjut');

    // Soal pertama muncul lagi, dan tetap diulang selama masih keliru.
    expect(find.textContaining('Soal 1 dari 3'), findsOneWidget);
    await ketuk(tester, 'Isim');
    expect(find.text('Lihat hasilnya'), findsNothing);
    await ketuk(tester, 'Lanjut');
    expect(hasil, isEmpty);
    await ketuk(tester, "Fi'il");
    await ketuk(tester, 'Lihat hasilnya');
    expect(hasil, [
      {'pilah-1', 'pilah-3'},
    ]);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua soal contoh bisa diselesaikan di layar kecil', (
    tester,
  ) async {
    final soal = bacaJson(_contoh)['latihan'][0]['soal'] as List;
    final latihan = await baca(tester, _contoh);
    for (final skala in [1.0, 1.5, 2.0]) {
      var selesai = false;
      await pasang(
        tester,
        latihan,
        ukuran: const Size(320, 568),
        skala: skala,
        selesai: (_) => selesai = true,
      );
      for (final Json s in soal) {
        final kata = tester.getRect(find.byType(TeksArab));
        expect(kata.left, greaterThanOrEqualTo(0));
        expect(kata.right, lessThanOrEqualTo(320));
        // Pilihannya mulai terlihat tanpa digulir. Pada huruf dua kali lipat,
        // judulnya sendiri memenuhi layar sekecil ini.
        if (skala < 2) {
          final petunjuk = tester.getRect(find.byType(PetunjukPolos));
          expect(tester.getRect(find.text('Isim')).top, lessThan(petunjuk.top));
        }
        await ketuk(tester, _nama[s['jawab']]!);
        expect(find.text('Benar'), findsOneWidget);
        // Tombolnya selalu terlihat, juga dengan huruf besar.
        final tombol = find.byType(Tombol);
        expect(tester.getRect(tombol).bottom, 548);
        await tester.tap(tombol);
        await tester.pumpAndSettle();
      }
      expect(selesai, isTrue);
    }
  });

  testWidgets('ungu sampai ke belakang jam, panel sampai ke tepi bawah', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 40, bottom: 48);
    await pasang(tester, await baca(tester, _desain));
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Warna.ungu,
    );
    expect(
      tester
          .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find.byWidgetPredicate(
              (w) => w is AnnotatedRegion<SystemUiOverlayStyle>,
            ),
          )
          .value,
      SystemUiOverlayStyle.light,
    );
    await ketuk(tester, "Fi'il");
    expect(tester.getRect(find.byType(PanelHasil)).bottom, 844);
    expect(tester.getRect(find.byType(Tombol)).bottom, 844 - 48 - 20);
  });

  testWidgets('dibacakan pembaca layar', (tester) async {
    final semantik = tester.ensureSemantics();
    await pasang(tester, await baca(tester, _desain));
    final isim = find.bySemanticsLabel(RegExp('Isim\\s+kata benda'));
    expect(
      tester.getSemantics(isim),
      isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
    );
    await ketuk(tester, 'Isim');
    expect(
      tester.getSemantics(isim),
      isSemantics(isButton: true, isEnabled: false, isSelected: true),
    );
    semantik.dispose();
  });

  test('jawaban yang bukan jenis kata ditolak', () async {
    final materi = await pemuat.materi;
    for (final jawab in ['netral', 'lain']) {
      final json = bacaJson(_desain);
      json['latihan'][0]['soal'][0]['jawab'] = jawab;
      expect(() => bacaLatihan(json, materi), throwsA(anything));
    }
  });
}

import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/layar/cek_paham.dart';
import 'package:belajar_nahwu_sharaf/layar/sumber.dart';
import 'package:belajar_nahwu_sharaf/layar/tanda.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';
import 'tanda_uji.dart';

// Isi papan TandaiDaftar di desain.
const _papan = [
  Tanda(
    id: '1.1/cek/cek-2',
    asal: 'Pelajaran 1.1, cek paham',
    kata: 'قَلْب',
    alasan: AlasanTanda.arti,
  ),
  Tanda(
    id: 'tahap-1/tutup-1',
    asal: 'Penutup Tahap 1',
    kata: 'لِلَّهِ',
    alasan: AlasanTanda.penjelasan,
  ),
  Tanda(
    id: 'ulang/ard',
    asal: 'Ulangan harian',
    kata: 'أَرْض',
    alasan: AlasanTanda.jawaban,
  ),
];

void main() {
  late Isi isi;
  setUpAll(() async {
    await muatHuruf();
    isi = await Pemuat(rootBundle).isi();
  });
  setUp(siapkanTanda);

  Future<void> isiPapan() async {
    for (final t in _papan) {
      await tandaUji.simpan(t);
    }
  }

  Future<void> tampilkan(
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
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: layar,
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

  Future<void> cocok(String papan) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('golden/$papan.png'),
  );

  /// Teks yang terakhir disalin.
  List<String> catatSalinan(WidgetTester tester) {
    final salinan = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (panggilan) async {
        if (panggilan.method == 'Clipboard.setData') {
          salinan.add(panggilan.arguments['text']);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return salinan;
  }

  Widget cek11() => LayarCekPaham(
    Pelajaran.baca(bacaJson('data/pelajaran/1.1.json'), materiUji()),
    bagian: (ke: 2, dari: 2),
    keluar: () {},
    bacaLagi: () {},
    namaLanjut: 'Mulai latihan',
    lanjut: () {},
    tandai: Penanda(tandaUji, const AsalSoal.cek('1.1')),
  );

  testWidgets('Sumber data sama dengan desain', (tester) async {
    await isiPapan();
    // Papannya dibuat sebelum ada huruf untuk tanda baca al-Quran.
    final papan = [
      for (final s in isi.sumber)
        if (s.nama != HurufArab.notoSansArabic.keluarga) s,
    ];
    expect(papan.length, isi.sumber.length - 1);
    await tampilkan(tester, LayarSumber(papan, tanda: tandaUji));
    await cocok('Sumber');

    await tampilkan(tester, LayarSumber(isi.sumber, tanda: tandaUji));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/sumber.png'),
    );
  });

  testWidgets('daftar tanda sama dengan desain', (tester) async {
    await isiPapan();
    final salinan = catatSalinan(tester);
    await tampilkan(tester, LayarTanda(tandaUji));
    await cocok('TandaiDaftar');

    await ketuk(tester, find.text('Salin semua'));
    await cocok('TandaiSalin');
    expect(salinan.single, tandaUji.salinan);
    for (final t in _papan) {
      for (final teks in [t.kata, t.asal, t.id, t.alasan.teks]) {
        expect(salinan.single, contains(teks));
      }
    }

    // Daftarnya berubah, jadi perlu disalin lagi.
    await ketuk(tester, find.bySemanticsLabel('Hapus tanda قَلْب'));
    expect(find.text('Salin semua'), findsOneWidget);
    expect(find.text('Arti katanya'), findsNothing);
    for (final t in _papan.skip(1)) {
      await ketuk(tester, find.bySemanticsLabel('Hapus tanda ${t.kata}'));
    }
    await cocok('TandaiKosong');
    expect((await DaftarTanda.buka()).semua, isEmpty);
  });

  testWidgets('lembar tandai sama dengan desain, lalu tersimpan', (
    tester,
  ) async {
    await tampilkan(tester, cek11());
    await ketuk(tester, find.text('Saya belum yakin'));
    await ketuk(tester, find.text('Soal lain'));
    await ketuk(tester, find.byType(KartuPilihan).first);
    await ketuk(tester, find.text('Tandai'));

    // Tanpa alasan, tandanya belum bisa disimpan.
    final simpan = find.widgetWithText(Tombol, 'Tandai');
    expect(tester.widget<Tombol>(simpan).ketuk, isNull);
    await ketuk(tester, find.text('Arti katanya'));
    await cocok('TandaiLembar');

    await ketuk(tester, find.text('Batal'));
    expect(tandaUji.jumlah, 0);

    await ketuk(tester, find.text('Tandai'));
    await ketuk(tester, find.text('Arti katanya'));
    await ketuk(tester, simpan);
    expect(find.text('Apa yang meragukan?'), findsNothing);
    expect(find.text('Ditandai'), findsOneWidget);

    // Alasannya masih bisa diganti, dan soalnya tidak tercatat dua kali.
    await ketuk(tester, find.text('Ditandai'));
    await ketuk(tester, find.text('Jawabannya'));
    await ketuk(tester, simpan);
    final tersimpan = (await DaftarTanda.buka()).semua.single;
    expect(tersimpan.json, {
      'id': '1.1/cek/${_soalKedua()}',
      'asal': 'Pelajaran 1.1, cek paham',
      'kata': 'قَلْب',
      'alasan': 'jawaban',
    });
  });

  testWidgets('Sumber data membuka tautan dan daftar tanda', (tester) async {
    final dibuka = <Object?>[];
    const saluran = MethodChannel('plugins.flutter.io/url_launcher');
    var berhasil = true;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(saluran, (
      panggilan,
    ) async {
      dibuka.add(panggilan.arguments['url']);
      return berhasil;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        saluran,
        null,
      ),
    );
    await tampilkan(tester, LayarSumber(isi.sumber, tanda: tandaUji));
    for (final s in isi.sumber) {
      await ketuk(tester, find.text(s.nama));
    }
    expect(dibuka, [for (final s in isi.sumber) '${s.tautan}']);
    expect(find.byType(SnackBar), findsNothing);

    berhasil = false;
    await ketuk(tester, find.text('Tanzil'));
    expect(find.text('Alamatnya: https://tanzil.net'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.byType(LayarSumber)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await ketuk(tester, find.text('Soal yang kamu tandai'));
    expect(find.text('Belum ada yang ditandai'), findsOneWidget);
    await ketuk(tester, find.bySemanticsLabel('Kembali'));
    expect(find.byType(LayarTanda), findsNothing);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua layar muat di layar kecil dengan huruf besar', (
    tester,
  ) async {
    for (final skala in [1.0, 1.5, 2.0]) {
      Future<void> kecil(Widget layar) =>
          tampilkan(tester, layar, ukuran: const Size(320, 568), skala: skala);
      await siapkanTanda();
      await kecil(LayarTanda(tandaUji));
      await kecil(cek11());
      await ketuk(tester, find.text('Saya belum yakin'));
      await ketuk(tester, find.text('Tandai'));
      for (final a in AlasanTanda.values) {
        await ketuk(tester, find.text(a.teks));
      }
      await ketuk(tester, find.widgetWithText(Tombol, 'Tandai'));
      expect(find.text('Ditandai'), findsOneWidget);
      await isiPapan();
      await kecil(LayarTanda(tandaUji));
      await ketuk(tester, find.text('Salin semua'));
      await kecil(LayarSumber(isi.sumber, tanda: tandaUji));
      await ketuk(tester, find.text('Soal yang kamu tandai'));
      expect(tester.takeException(), isNull);
    }
  });

  for (final rusak in [
    'bukan json',
    '{"format":2,"soal":[]}',
    '{"format":1}',
    '{"format":1,"soal":[{"id":"a","asal":"b","kata":"c","alasan":"lain"}]}',
  ]) {
    test('simpanan yang tidak terbaca disisihkan: $rusak', () async {
      final simpanan = SharedPreferencesAsync();
      await simpanan.setString('tanda', rusak);
      final tanda = await DaftarTanda.buka();
      expect(tanda.semua, isEmpty);
      await tanda.simpan(_papan.first);
      expect(await simpanan.getString('tanda-rusak'), rusak);
      expect((await DaftarTanda.buka()).jumlah, 1);
    });
  }

  test('salinan memuat setiap soal berurutan', () async {
    await tandaUji.simpan(_papan[2]);
    await tandaUji.simpan(_papan[0]);
    expect(
      tandaUji.salinan,
      'Soal yang ditandai di Belajar Nahwu Sharaf\n\n'
      '1. أَرْض\n'
      'Yang meragukan: Jawabannya\n'
      'Letak: Ulangan harian\n'
      'Id: ulang/ard\n\n'
      '2. قَلْب\n'
      'Yang meragukan: Arti katanya\n'
      'Letak: Pelajaran 1.1, cek paham\n'
      'Id: 1.1/cek/cek-2',
    );
  });
}

String _soalKedua() =>
    bacaJson('data/pelajaran/1.1.json')['cek']['soal'][1]['id'];

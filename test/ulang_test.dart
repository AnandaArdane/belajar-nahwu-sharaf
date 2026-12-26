import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/daftar_ulang.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/latihan/soal_beruntun.dart';
import 'package:belajar_nahwu_sharaf/latihan/ulang.dart';
import 'package:belajar_nahwu_sharaf/layar/beranda.dart';
import 'package:belajar_nahwu_sharaf/layar/jalur.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/selesai.dart';
import 'package:belajar_nahwu_sharaf/layar/ulang.dart';
import 'package:belajar_nahwu_sharaf/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';

void main() {
  late Isi isi;
  late DaftarTanda tanda;
  late DateTime jam;

  setUpAll(() async {
    await muatHuruf();
    // Hanya sesi 2.2 dan 2.3, supaya tesnya tidak berubah saat pelajaran lain
    // ditambah.
    isi = hanyaSesi(await Pemuat(rootBundle).isi(), '2.2');
  });
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tanda = await DaftarTanda.buka();
    jam = DateTime(2026, 12, 23, 9);
  });

  Future<Kemajuan> buka() => Kemajuan.buka(null, () => jam);

  void besok() => jam = jam.add(const Duration(days: 1));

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
    await tester.pumpWidget(layar);
    await tester.pumpAndSettle();
  }

  Widget tema(Widget layar) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: temaAplikasi,
    home: layar,
  );

  Future<void> bukaAplikasi(WidgetTester tester, Kemajuan kemajuan) => pasang(
    tester,
    BelajarApp(isi, kemajuan, tanda, jam: () => jam, key: UniqueKey()),
  );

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

  SoalBeruntun soalTampil(WidgetTester tester) =>
      tester.widget<SoalBeruntun>(find.byType(SoalBeruntun));

  /// Menjawab soal arti yang sedang tampil, lalu membuka soal berikutnya.
  Future<void> jawab(WidgetTester tester, {required bool benar}) async {
    final SoalBeruntun(:pilihan, :kunci) = soalTampil(tester);
    await ketuk(
      tester,
      find.text(pilihan[benar ? kunci : (kunci + 1) % pilihan.length]),
    );
    await ketuk(
      tester,
      find.byWidgetPredicate(
        (w) => w is Text && {'Lanjut', 'Lihat hasilnya'}.contains(w.data),
      ),
    );
  }

  group('sama dengan desain', () {
    // Isi papan desain, termasuk jeda contohnya.
    final List desain = jsonDecode(
      File('test/data/ulang-desain.json').readAsStringSync(),
    );
    final latihan = LatihanUlang([
      for (final (i, Json s) in desain.cast<Json>().indexed)
        SoalKata(
          '$i',
          KataUlang(
            teks: s['ar'],
            arti: [s['arti']],
            letak: s['lokasi'],
            ingat: s['ingat'],
          ),
          pilihan: [...s['opsi']],
          kunci: s['kunci'],
        ),
    ], jeda: (id) => desain[int.parse(id)]['jeda']);
    const berikutnya = <BarisUlang>[
      (nama: 'Besok', kata: ['قَلْب']),
      (
        nama: '3 hari lagi',
        kata: ['مِنْ', 'خَلَقَ', 'فِى', 'أَرْض', 'رَبُّنَا'],
      ),
      (nama: '7 hari lagi', kata: ['كِتَٰب', 'قَالَ']),
    ];

    Widget soal() => LayarLatihan(
      [latihan],
      key: UniqueKey(),
      keluar: () {},
      selesai: (_) {},
      tandai: Penanda(tanda, const AsalSoal('ulang', 'Ulangan harian')),
      teksAkhir: 'Lihat hasilnya',
    );
    Widget selesai() => LayarUlangSelesai(
      ingat: 7,
      jumlah: '8 kata',
      berikutnya: berikutnya,
      selesai: () {},
    );
    Widget kosong() => LayarUlangKosong(
      berikutnya: berikutnya,
      belajar: () {},
      latihan: () {},
    );

    testWidgets('soal, benar, dan keliru', (tester) async {
      await pasang(tester, tema(soal()));
      await cocok('Ulang');
      await jawab(tester, benar: true);
      await jawab(tester, benar: true);
      await ketuk(tester, find.text('menciptakan'));
      await cocok('UlangBenar');
      await ketuk(tester, find.text('Lanjut'));
      await ketuk(tester, find.text('pena'));
      await cocok('UlangSalah');
    });

    testWidgets('hasil dan yang kosong', (tester) async {
      await pasang(tester, tema(selesai()));
      await cocok('UlangSelesai');
      await pasang(tester, tema(kosong()));
      await cocok('UlangKosong');
    });

    // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
    testWidgets('muat di layar kecil dengan huruf besar', (tester) async {
      for (final skala in [1.0, 1.5, 2.0]) {
        for (final layar in [soal, selesai, kosong]) {
          await pasang(
            tester,
            tema(layar()),
            ukuran: const Size(320, 568),
            skala: skala,
          );
          if (layar == soal) await jawab(tester, benar: false);
          expect(tester.takeException(), isNull);
        }
      }
    });
  });

  group('soal arti', () {
    test('pengecohnya sudah diajarkan dan tidak ikut benar', () async {
      final kemajuan = await buka();
      final materi = materiUji();
      for (final id in materi.pelajaranKosakata.values.toSet()) {
        await kemajuan.catatLulus(id);
      }
      final diajarkan = {
        for (final id in materi.pelajaranKosakata.keys)
          materi.kosakata(id)['arti'][0]['arti'],
      };
      final ditanya = <String>{};
      // Setiap hari pilihannya berganti.
      for (var hari = 0; hari < 30; hari++) {
        besok();
        final jadwal = isi.ulang.jadwal(kemajuan);
        for (final SoalKata s in isi.ulang.soal(jadwal).cast()) {
          expect(s.pilihan.toSet(), hasLength(4), reason: s.kata.teks);
          expect(s.pilihan[s.kunci], s.kata.arti.first);
          expect(diajarkan, containsAll(s.pilihan));
          for (final p in [...s.pilihan]..removeAt(s.kunci)) {
            expect(s.kata.arti, isNot(contains(p)));
          }
          ditanya.add(s.id);
          await kemajuan.catatUlang(jadwal, s.id, benar: true);
        }
      }
      expect(ditanya, hasLength(materi.pelajaranKosakata.length));
    });

    test('hanya memakai arti dari pelajaran yang lulus', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.2');
      besok();
      final soal = isi.ulang.soal(isi.ulang.jadwal(kemajuan));
      expect(soal, hasLength(4));
      for (final SoalKata s in soal.cast()) {
        expect({'dari', 'siapa', 'manusia', 'berkata'}, s.pilihan.toSet());
      }
    });

    test('arti yang sama atau memuat arti lain dianggap mirip', () {
      KataUlang kata(List<String> arti) =>
          KataUlang(teks: '', arti: arti, letak: '');
      final tahu = kata(['mengetahui']);
      expect(tahu.mirip(kata(['yang mengetahui'])), isTrue);
      expect(kata(['ke', 'kepada']).mirip(kata(['kepada'])), isTrue);
      expect(kata(['Tuhan kami']).mirip(kata(['Tuhanku'])), isFalse);
      expect(kata(['di']).mirip(kata(['dari'])), isFalse);
    });

    test('satu ulangan paling banyak ${BahanUlang.batas} soal', () async {
      final kemajuan = await buka();
      for (var n = 1; n <= 10; n++) {
        await kemajuan.catatLulus('1.$n');
      }
      besok();
      final jadwal = isi.ulang.jadwal(kemajuan);
      expect(jadwal.jatuhTempo, hasLength(40));
      expect(isi.ulang.soal(jadwal), hasLength(BahanUlang.batas));
    });
  });

  test('bahan yang berkasnya tidak ada dilewati', () async {
    final kemajuan = await buka();
    await kemajuan.catatLatihan('2.3', {'ketuk-1', 'sudah-dihapus'});
    await kemajuan.catatLatihan('9.9', {'kata:tidak-ada'});
    besok();
    expect(isi.ulang.jadwal(kemajuan).jatuhTempo, ['soal:2.3/ketuk-1']);
  });

  testWidgets('yang jatuh tempo muncul di layar Ulang', (tester) async {
    final kemajuan = await buka();
    await kemajuan.catatLulus('1.2');
    await bukaAplikasi(tester, kemajuan);
    expect(find.text('Besok'), findsOneWidget);

    // Belum waktunya: layarnya memberi tahu kapan, lalu membuka jalur.
    await ketuk(tester, find.text('Ulang'));
    expect(find.byType(LayarUlangKosong), findsOneWidget);
    await ketuk(tester, find.text('Lanjut belajar'));
    expect(find.byType(LayarJalur), findsOneWidget);

    besok();
    await bukaAplikasi(tester, kemajuan);
    await ketuk(tester, find.text('4 kata'));
    final semua = <String>{};
    for (var i = 0; i < 3; i++) {
      semua.add((soalTampil(tester).pilihan[soalTampil(tester).kunci]));
      await jawab(tester, benar: true);
    }
    // Keluar di tengah jalan tidak mengulang yang sudah dijawab.
    await ketuk(tester, find.bySemanticsLabel('Keluar dari latihan'));
    expect(find.text('1 kata'), findsOneWidget);
    await ketuk(tester, find.text('1 kata'));
    await jawab(tester, benar: false);
    semua.add((soalTampil(tester).pilihan[soalTampil(tester).kunci]));
    expect(semua, {'dari', 'siapa', 'manusia', 'berkata'});

    // Dibetulkan di akhir, tetapi tetap muncul besok.
    final SoalBeruntun(:pilihan, :kunci) = soalTampil(tester);
    await ketuk(tester, find.text(pilihan[kunci]));
    expect(
      find.textContaining('Kata ini muncul lagi besok.', findRichText: true),
      findsOneWidget,
    );
    expect(kemajuan.belajarPada(jam), isFalse);
    await ketuk(tester, find.text('Lihat hasilnya'));
    expect(find.textContaining('0 dari 1 kata'), findsOneWidget);
    expect(kemajuan.belajarPada(jam), isTrue);
    await ketuk(tester, find.text('Lanjut'));
    expect(find.byType(LayarBeranda), findsOneWidget);
    expect(find.text('Besok'), findsOneWidget);
    expect(kemajuan.jadwalUlang(materiUji().pelajaranKosakata).berikutnya, {
      1: [hasLength(greaterThan(0))],
      3: hasLength(3),
    });
  });

  testWidgets('soal latihan yang keliru diulang dengan tampilan aslinya', (
    tester,
  ) async {
    final kemajuan = await buka();
    await kemajuan.catatLulus('1.2');
    for (final p in isi.jalur.sesi.first.pelajaran) {
      await kemajuan.catatLulus(p.id);
    }
    await kemajuan.catatLatihan('2.3', {'ketuk-1'});
    besok();
    await bukaAplikasi(tester, kemajuan);
    // Empat kata dan satu soal.
    expect(find.text('5 soal'), findsWidgets);
    await ketuk(tester, find.text('Mulai ulangan'));
    for (var i = 0; i < 4; i++) {
      await jawab(tester, benar: true);
    }
    final kepala = tester.widget<KepalaLatihan>(find.byType(KepalaLatihan));
    expect((kepala.maju, kepala.dari), (4, 5));
    expect(find.text('Ketuk bagian yang jadi tanda'), findsOneWidget);
    await ketuk(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w is TeksArab &&
            w.ukuran == 48 &&
            w.potongan.single.teks.contains('ٱلْ'),
      ),
    );
    await ketuk(tester, find.text('Lihat hasilnya'));
    expect(find.textContaining('5 dari 5 soal'), findsOneWidget);
    expect(find.text('3 hari lagi'), findsOneWidget);
  });

  testWidgets('ulangan menjadi bagian terakhir sesi hari ini', (tester) async {
    final kemajuan = await buka();
    await kemajuan.catatLulus('1.2');
    besok();
    for (final p in isi.jalur.sesi.first.pelajaran) {
      await kemajuan.catatLulus(p.id);
    }
    await bukaAplikasi(tester, kemajuan);
    expect(find.text('Lanjutkan sesi'), findsOneWidget);
    await kemajuan.catatLatihan('2.3', {});
    await bukaAplikasi(tester, kemajuan);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/beranda_ulang.png'),
    );
    await ketuk(tester, find.text('Mulai ulangan'));
    for (var i = 0; i < 4; i++) {
      await jawab(tester, benar: true);
    }
    await ketuk(tester, find.text('Lanjut'));
    expect(find.text('Mulai ulangan'), findsNothing);
  });

  testWidgets('sesi selesai menulis yang diulang besok', (tester) async {
    final kemajuan = await buka();
    final sesi = isi.jalur.sesi.first;
    LayarSelesai layar() => LayarSelesai.dari(
      isi.surah,
      ulang: isi.ulang,
      sesi: sesi,
      kemajuan: kemajuan,
      pertama: true,
      besok: false,
      selesai: () {},
      latihan: () {},
      mulaiUlang: () {},
    );
    for (final p in sesi.pelajaran) {
      await kemajuan.catatLulus(p.id);
    }
    await kemajuan.catatLatihan('2.3', {});
    expect(layar().ulang, isEmpty);

    await kemajuan.catatLatihan('2.3', {'ketuk-1', 'ketuk-2', 'ketuk-3'});
    await kemajuan.catatLulus('1.1');
    final [al, tanwin, kata] = layar().ulang;
    expect(al.nama, 'Tanda ال');
    // Urutan harakatnya mengikuti data, jadi tidak diketik ulang.
    expect(al.kata, [
      for (final n in [0, 2]) sesi.latihan.first.kataSoal(n),
    ]);
    expect(tanwin.nama, 'Tanda tanwin');
    expect(tanwin.kata, [sesi.latihan.first.kataSoal(1)]);
    expect((kata.nama, kata.kata.length), ('5 kata', 5));
    await pasang(tester, tema(layar()));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/selesai_ulang.png'),
    );
    for (final skala in [1.0, 1.5, 2.0]) {
      await pasang(
        tester,
        tema(layar()),
        ukuran: const Size(320, 568),
        skala: skala,
      );
      expect(tester.takeException(), isNull);
    }
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/kerangka_panel.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'muat_huruf.dart';
import 'tanda_uji.dart';

// Isi papan Akar di desain, dengan ejaan tanpa tatweel.
const _desain = 'test/data/latihan/akar-desain.json';

// Contoh yang lolos pemeriksaan isi di alat/pelajaran.
const _contoh = 'alat/pelajaran/uji/akar.json';

Json _berkas(String nama) => jsonDecode(File(nama).readAsStringSync());

void main() {
  setUp(siapkanTanda);

  setUpAll(muatHuruf);

  final pemuat = Pemuat(rootBundle);

  Future<List<Latihan>> baca(WidgetTester tester, Json json) async =>
      (await tester.runAsync(
        () async => bacaLatihan(json, await pemuat.materi),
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

  /// Ubin huruf menurut urutannya di kata.
  final ubin = find.descendant(
    of: find.byType(Wrap),
    matching: find.byType(InkWell),
  );

  Future<void> ketukHuruf(WidgetTester tester, List<int> nomor) async {
    for (final i in nomor) {
      await tester.ensureVisible(ubin.at(i));
      await tester.pumpAndSettle();
      await tester.tap(ubin.at(i), warnIfMissed: false);
      await tester.pumpAndSettle();
    }
  }

  Future<void> ketuk(WidgetTester tester, String teks) async {
    await tester.tap(find.text(teks));
    await tester.pumpAndSettle();
  }

  int terisi() => [
    for (var i = 1; i <= 3; i++)
      if (find.bySemanticsLabel('Huruf akar $i, kosong').evaluate().isEmpty) i,
  ].length;

  testWidgets('sama dengan desain', (tester) async {
    const lain = _Lain();
    final akar = await baca(tester, _berkas(_desain));
    await pasang(tester, [lain, ...akar, lain, lain, lain, lain]);
    await ketuk(tester, 'lewati');
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/Akar.png'),
    );
    await ketukHuruf(tester, [2, 3, 4]);
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/JawabAkar.png'),
    );
  });

  testWidgets('keliru, dihapus, dan diulang', (tester) async {
    final hasil = <Set<String>>[];
    final json = _berkas(_contoh);
    final List soal = json['latihan'][0]['soal'];
    soal.removeRange(2, soal.length);
    await pasang(tester, await baca(tester, json), selesai: hasil.add);
    (int, int) kemajuan() {
      final kepala = tester.widget<KepalaLatihan>(find.byType(KepalaLatihan));
      return (kepala.maju, kepala.dari);
    }

    // Belum ada yang bisa dihapus.
    expect(tester.widget<TombolTeks>(find.byType(TombolTeks)).ketuk, isNull);
    await ketukHuruf(tester, [2]);
    // Huruf yang sama tidak bisa dipakai dua kali.
    await ketukHuruf(tester, [2]);
    expect(terisi(), 1);
    await ketukHuruf(tester, [0]);
    await ketuk(tester, 'Hapus huruf terakhir');
    expect(terisi(), 1);

    // Urutannya terbalik: ع م ل.
    await ketukHuruf(tester, [4, 3]);
    expect(find.text('Belum tepat'), findsOneWidget);
    expect(find.textContaining('muncul 854 kali'), findsOneWidget);
    expect(find.textContaining('muncul lagi di akhir'), findsOneWidget);
    expect(kemajuan(), (0, 2));
    // Jawabannya tidak bisa diganti.
    await ketukHuruf(tester, [0]);
    expect(find.byType(PanelHasil), findsOneWidget);
    await ketuk(tester, 'Lanjut');

    // Diulang dengan tombolnya, dimulai dari kosong.
    await ketukHuruf(tester, [0, 1, 2]);
    expect(find.text('Belum tepat'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Coba soal ini lagi'));
    await tester.pumpAndSettle();
    expect(terisi(), 0);
    await ketukHuruf(tester, [2, 3, 4]);
    expect(find.text('Benar'), findsOneWidget);
    expect(find.textContaining('muncul lagi'), findsNothing);
    expect(kemajuan(), (1, 2));
    await ketuk(tester, 'Lanjut');

    // ل milik ال sama hurufnya dengan ل di akar.
    await ketukHuruf(tester, [2, 1, 4]);
    expect(find.text('Benar'), findsOneWidget);
    await ketuk(tester, 'Lihat hasilnya');
    expect(hasil, [
      {'akar-1', 'akar-2'},
    ]);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua contoh bisa diselesaikan di layar kecil', (tester) async {
    final json = _berkas(_contoh);
    final latihan = await baca(tester, json);
    for (final skala in [1.0, 1.5, 2.0]) {
      var selesai = false;
      await pasang(
        tester,
        latihan,
        ukuran: const Size(320, 568),
        skala: skala,
        selesai: (_) => selesai = true,
      );
      for (final Json soal in json['latihan'][0]['soal']) {
        final hapus = find.byType(TombolTeks);
        expect(tester.getRect(hapus).bottom, lessThanOrEqualTo(548));
        var dari = 0;
        for (final huruf in (soal['akar'] as String).split(' ')) {
          dari = (soal['huruf'] as List).indexOf(huruf, dari);
          await ketukHuruf(tester, [dari++]);
        }
        expect(find.text('Benar'), findsOneWidget);
        final tombol = find.byType(Tombol);
        expect(tester.getRect(tombol).bottom, lessThanOrEqualTo(548));
        await tester.tap(tombol);
        await tester.pumpAndSettle();
      }
      expect(selesai, isTrue);
    }
  });

  testWidgets('soal yang tidak bisa dijawab ditolak', (tester) async {
    final materi = (await tester.runAsync(() => pemuat.materi))!;
    for (final akar in ['ع ل', 'ع ل ق', 'ع م م']) {
      final json = _berkas(_desain);
      json['latihan'][0]['soal'][0]['akar'] = akar;
      expect(() => bacaLatihan(json, materi), throwsFormatException);
    }
  });
}

/// Pengisi garis kemajuan, supaya latihannya kedua dari enam seperti di desain.
class _Lain extends Latihan {
  const _Lain();

  @override
  List<String> get idSoal => const ['lain'];

  @override
  String kataSoal(int soal) => '';

  @override
  Widget tampilkan(int soal, Giliran giliran) => TextButton(
    onPressed: () {
      giliran.jawab(benar: true);
      giliran.lanjut();
    },
    child: const Text('lewati'),
  );
}

import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'muat_huruf.dart';
import 'tanda_uji.dart';
import 'uji_bank.dart';

// Isi papan Kenapa di desain.
const _desain = 'test/data/latihan/kenapa-desain.json';

// Contoh yang lolos pemeriksaan isi di alat/pelajaran.
const _contoh = 'alat/pelajaran/uji/kenapa.json';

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
    String? teksAkhir = 'Lihat hasilnya',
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
          teksAkhir: teksAkhir,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ketuk(WidgetTester tester, String teks) async {
    final tujuan = find.text(teks);
    await tester.ensureVisible(tujuan);
    await tester.pumpAndSettle();
    await tester.tap(tujuan, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  testWidgets('sama dengan desain', (tester) async {
    const lain = _Lain();
    final kenapa = await baca(tester, _berkas(_desain));
    await pasang(tester, [
      for (var i = 0; i < 5; i++) lain,
      ...kenapa,
    ], teksAkhir: null);
    for (var i = 0; i < 5; i++) {
      await ketuk(tester, 'lewati');
    }
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/Kenapa.png'),
    );
    await ketuk(tester, "Karena fa'il");
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/JawabKenapa.png'),
    );
  });

  testWidgets('keliru, diulang, lalu benar', (tester) async {
    final hasil = <Set<String>>[];
    final json = _berkas(_contoh);
    final List soal = json['latihan'][0]['soal'];
    soal.removeRange(2, soal.length);
    await pasang(tester, await baca(tester, json), selesai: hasil.add);
    (int, int) kemajuan() {
      final kepala = tester.widget<KepalaLatihan>(find.byType(KepalaLatihan));
      return (kepala.maju, kepala.dari);
    }

    expect(find.text('Kenapa akhirnya dhammah?'), findsOneWidget);
    await ketuk(tester, 'Karena mubtada');
    expect(find.text('Belum tepat'), findsOneWidget);
    expect(find.textContaining("fa'ilnya", findRichText: true), findsOneWidget);
    expect(find.bySemanticsLabel("Karena fa'il"), findsOneWidget);
    // Jawabannya tidak bisa diganti.
    await ketuk(tester, "Karena fa'il");
    expect(find.text('Belum tepat'), findsOneWidget);
    expect(kemajuan(), (0, 2));
    await ketuk(tester, 'Lanjut');

    expect(find.text('Kenapa akhirnya fathah?'), findsOneWidget);
    await ketuk(tester, "Karena maf'ul bih");
    expect(find.text('Benar'), findsOneWidget);
    expect(kemajuan(), (1, 2));
    await ketuk(tester, 'Lanjut');

    await ketuk(tester, 'Karena mubtada');
    await tester.tap(find.bySemanticsLabel('Coba soal ini lagi'));
    await tester.pumpAndSettle();
    await ketuk(tester, "Karena fa'il");
    await ketuk(tester, 'Lihat hasilnya');
    expect(hasil, [
      {'kenapa-1'},
    ]);
  });

  testWidgets('kasrah tidak menimpa nama surahnya', (tester) async {
    final json = _berkas(_contoh);
    final List soal = json['latihan'][0]['soal'];
    for (final s in [...soal]) {
      json['latihan'][0]['soal'] = [s];
      await pasang(tester, await baca(tester, json));
      final kata = find.text(s['kata']['teks'], findRichText: true).first;
      final nama = find.textContaining(' ayat ');
      final jarak = tester.getRect(nama).top - tester.getRect(kata).bottom;
      expect(
        jarak,
        s['kata']['teks'].endsWith('\u064D') ? closeTo(16, 1) : closeTo(0, 1),
      );
    }
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('contoh dan bank bisa diselesaikan di layar kecil', (
    tester,
  ) async {
    final materi = (await tester.runAsync(() => pemuat.materi))!;
    for (final berkas in denganLatihan('kenapa', _contoh)) {
      final latihan = await baca(tester, berkas);
      final List soal = berkas['latihan'][0]['soal'];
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
          final nama = materi.sebutanSyarat(s['pilihan'][s['jawab']]);
          await ketuk(tester, 'Karena $nama');
          expect(find.text('Benar'), findsOneWidget);
          final tombol = find.byType(Tombol);
          expect(tester.getRect(tombol).bottom, lessThanOrEqualTo(548));
          await tester.tap(tombol);
          await tester.pumpAndSettle();
        }
        expect(selesai, isTrue);
      }
    }
  });

  testWidgets('soal yang tidak bisa dijawab ditolak', (tester) async {
    final materi = (await tester.runAsync(() => pemuat.materi))!;
    for (final ubah in <void Function(Json)>[
      (s) => s['jawab'] = 3,
      (s) => s['kata']['tandai'] = [0, 1],
      (s) => s['ayat'] = {
        'lokasi': '110:1:1-2',
        'kata': s['ayat']['kata'].sublist(0, 2),
      },
    ]) {
      final json = _berkas(_desain);
      ubah(json['latihan'][0]['soal'][0]);
      expect(() => bacaLatihan(json, materi), throwsFormatException);
    }
  });
}

/// Pengisi garis kemajuan, supaya latihannya keenam dari enam seperti di desain.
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

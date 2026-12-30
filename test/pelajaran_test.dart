import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/layar/ringkasan.dart';
import 'package:belajar_nahwu_sharaf/layar/selesai.dart';
import 'package:belajar_nahwu_sharaf/layar/sesi.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'ketuk_teori.dart';
import 'materi_uji.dart';
import 'muat_huruf.dart';

/// Memainkan setiap sesi berisi satu pelajaran di Tahap 1 dan 2, dari halaman
/// awal sampai selesai, langsung dari berkasnya. Berkas baru ikut dimainkan
/// tanpa mengubah tes ini. Sesi 2.2 dan 2.3 dimainkan di `sesi_test.dart`.
void main() {
  setUpAll(muatHuruf);
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  final materi = materiUji();
  final sendiri = {
    for (final Json t in bacaJson('data/materi/jalur.json')['tahap'])
      for (final Json s in t['sesi'])
        if (t['nomor'] <= 2 && s['pelajaran'].length == 1) s['pelajaran'][0],
  };
  final semua = [
    for (final b in Directory('data/pelajaran').listSync())
      if (b.path.endsWith('.json'))
        if (bacaJson(b.path) case final p when sendiri.contains(p['id'])) p,
  ]..sort((a, b) => bandingkanPelajaran(a['id'], b['id']));

  Future<void> ketuk(WidgetTester tester, Finder apa) async {
    await tester.ensureVisible(apa);
    await tester.pumpAndSettle();
    await tester.tap(apa);
    await tester.pumpAndSettle();
  }

  Future<void> tombol(WidgetTester tester, String teks) =>
      ketuk(tester, find.widgetWithText(TextButton, teks).last);

  Future<void> jawab(WidgetTester tester, Json soal) =>
      ketuk(tester, find.byType(KartuPilihan).at(soal['jawab']));

  final mainkan = <String, Future<void> Function(WidgetTester, Json)>{
    'pasang-arti': (tester, soal) async {
      for (final String id in soal['kata']) {
        final kata = materi.kosakata(id);
        await ketuk(tester, find.text(kata['ar']).first);
        // Dengan huruf besar, setiap kata di artinya mendapat baris sendiri.
        final arti = find.byWidgetPredicate(
          (w) =>
              w is Text &&
              w.data?.replaceAll('\n', ' ') == kata['arti'][0]['arti'],
        );
        await ketuk(tester, arti.first);
      }
    },
    'arti-ayat': jawab,
    'buru': (tester, soal) async {
      for (final String lokasi in soal['jawab']) {
        final [surah, ayat, kata] = lokasi.split(':');
        final Json isi = (soal['ayat'] as List).firstWhere(
          (a) => a['lokasi'] == '$surah:$ayat',
        );
        final teks = find.text(isi['kata'][int.parse(kata) - 1]);
        // Dengan huruf besar di layar kecil, ayatnya di bawah judul dan baru
        // dibuat setelah digulir.
        if (teks.evaluate().isEmpty) {
          await tester.drag(
            find.byType(CustomScrollView).last,
            const Offset(0, -200),
          );
          await tester.pumpAndSettle();
        }
        await ketuk(tester, teks.first);
      }
    },
  };

  for (final (ukuran, skala) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
  ]) {
    for (final json in semua) {
      final String id = json['id'];
      testWidgets('$id di ${ukuran.width.toInt()}, huruf $skala kali', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = ukuran;
        tester.platformDispatcher.textScaleFactorTestValue = skala;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final isi = (await tester.runAsync(Pemuat(rootBundle).isi))!;
        final kemajuan = await Kemajuan.buka();
        final sesi = isi.jalur.sesi.firstWhere(
          (s) => s.pelajaran.any((p) => p.id == id),
        );
        expect(sesi.pelajaran, hasLength(1));
        var selesai = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: temaAplikasi,
            home: LayarSesi(
              sesi,
              jalur: isi.jalur,
              surah: isi.surah,
              ulang: isi.ulang,
              kemajuan: kemajuan,
              tanda: await DaftarTanda.buka(),
              keluar: () {},
              selesai: () => selesai = true,
              latihan: () {},
              mulaiUlang: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tombol(tester, 'Masuk');
        await tombol(tester, 'Mulai belajar');
        await lewatiTeori(tester, sesi.pelajaran.single.teori!);
        await tombol(tester, 'Lanjut');
        await tombol(tester, 'Lanjut');
        await tombol(tester, 'Saya paham, cek sekarang');
        final List cek = json['cek']['soal'];
        // Setiap soal sempat keliru, supaya semua penjelasannya tampil.
        for (final Json soal in cek) {
          await ketuk(
            tester,
            find.byType(KartuPilihan).at((soal['jawab'] + 1) % 4),
          );
          await tombol(tester, 'Soal lain');
        }
        expect(kemajuan.sudahLulus(id), isFalse);
        await jawab(tester, cek[0]);
        await tombol(tester, 'Soal lain');
        await jawab(tester, cek[1]);
        expect(kemajuan.sudahLulus(id), isTrue);

        if (sesi.ringkasan != null) {
          await tombol(tester, 'Lihat ringkasan');
          expect(find.byType(LayarRingkasan), findsOneWidget);
        }
        await tombol(tester, 'Mulai latihan');
        for (final Json latihan in json['latihan']) {
          for (final Json soal in latihan['soal']) {
            await mainkan[latihan['jenis']]!(tester, soal);
            await ketuk(tester, find.byType(Tombol).last);
          }
        }
        expect(find.byType(LayarSelesai), findsOneWidget);
        expect(kemajuan.pelajaran(id).keliru, isEmpty);
        await tombol(tester, 'Selesai');
        expect(selesai, isTrue);
      });
    }
  }
}

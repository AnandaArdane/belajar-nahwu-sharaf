import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/sesi.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/layar/ringkasan.dart';
import 'package:belajar_nahwu_sharaf/layar/selesai.dart';
import 'package:belajar_nahwu_sharaf/layar/sesi.dart';
import 'package:belajar_nahwu_sharaf/layar/tahap_selesai.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'ketuk_teori.dart';
import 'materi_uji.dart';
import 'muat_huruf.dart';

/// Memainkan setiap sesi di Tahap 1 sampai 11, dari halaman awal sampai selesai,
/// lalu penutup setiap tahap, langsung dari berkasnya. Berkas baru ikut
/// dimainkan tanpa mengubah tes ini. Sesi 2.2 dan 2.3 dimainkan di
/// `sesi_test.dart`.
void main() {
  setUpAll(muatHuruf);
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  final materi = materiUji();
  final berkas = {
    for (final b in Directory('data/pelajaran').listSync())
      if (b.path.endsWith('.json'))
        if (bacaJson(b.path) case final p) p['id'] as String: p,
  };
  final sesiSemua = [
    for (final Json t in bacaJson('data/materi/jalur.json')['tahap'])
      if (t['nomor'] <= 11)
        for (final Json s in t['sesi'])
          if (List<String>.from(s['pelajaran']) case final id
              when !id.contains('2.2') && id.every(berkas.containsKey))
            id,
  ];
  final penutup = [
    for (final b in Directory('data/penutup').listSync())
      if (b.path.endsWith('.json')) bacaJson(b.path),
  ]..sort((a, b) => a['tahap'] - b['tahap']);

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
    'kenapa': (tester, soal) => ketuk(
      tester,
      find.text(
        'Karena ${materi.sebutanSyarat(soal['pilihan'][soal['jawab']])}',
      ),
    ),
    'bedah': (tester, soal) async {
      const nama = ['Majrur', 'Mudhaf ilaih', "Maf'ul bih"];
      for (final (i, k) in (soal['kata'] as List).indexed) {
        if (i > 0) await ketuk(tester, find.byType(Tombol).last);
        await ketuk(tester, find.text(nama[k['jawab']]));
      }
      await ketuk(tester, find.byType(Tombol).last);
    },
    'kembar': (tester, soal) => ketuk(
      tester,
      // Di layar kecil, pilihan kedua bisa berada di bawah layar.
      find.text(soal['pilihan'][soal['jawab']]['teks'], skipOffstage: false),
    ),
    'buru': (tester, soal) async {
      // Umpannya satu per kata dan urut, juga kalau ayatnya dipotong.
      final kata = Map<String, String>.fromIterables(
        (soal['umpan'] as Json).keys,
        [for (final a in soal['ayat']) ...List<String>.from(a['kata'])],
      );
      for (final String lokasi in soal['jawab']) {
        final teks = find.text(kata[lokasi]!);
        // Dengan huruf besar di layar kecil, ayatnya di bawah judul dan baru
        // dibuat setelah digulir.
        if (teks.evaluate().isEmpty) {
          await tester.drag(
            find.byType(CustomScrollView).last,
            const Offset(0, -200),
          );
          await tester.pumpAndSettle();
        }
        // Kata yang sama bisa muncul dua kali di satu ayat, misalnya فِى.
        final urutan = kata.keys
            .takeWhile((l) => l != lokasi)
            .where((l) => kata[l] == kata[lokasi])
            .length;
        await ketuk(tester, teks.at(urutan));
      }
    },
    'pilah': (tester, soal) => ketuk(
      tester,
      find.text({'isim': 'Isim', 'fiil': "Fi'il"}[soal['jawab']] ?? 'Huruf'),
    ),
    'akar': (tester, soal) async {
      final huruf = List<String>.from(soal['huruf']);
      final ubin = find.descendant(
        of: find.byType(Wrap),
        matching: find.byType(InkWell),
      );
      var dari = 0;
      for (final h in (soal['akar'] as String).split(' ')) {
        dari = huruf.indexOf(h, dari);
        await ketuk(tester, ubin.at(dari++));
      }
    },
    'tashrif': (tester, soal) async {
      final Json bentuk = soal['pilihan'][soal['jawab']];
      await ketuk(tester, find.text(bentuk['teks']).last);
      await ketuk(tester, find.byType(Tombol).last);
    },
    'ketuk-tanda': (tester, soal) async {
      final Json jawab = soal['jawab'];
      if (jawab.isEmpty) return tombol(tester, 'Tidak ada tanda');
      for (final ke in jawab.keys) {
        final String teks = soal['kata']['bagian'][int.parse(ke)];
        await ketuk(
          tester,
          find.byWidgetPredicate(
            (w) =>
                w is TeksArab &&
                w.potongan.length == 1 &&
                w.ukuran == 48 &&
                w.potongan.single.teks.contains(teks),
          ),
        );
      }
    },
  };

  Future<void> kerjakan(WidgetTester tester, List daftar) async {
    for (final Json latihan in daftar) {
      for (final Json soal in latihan['soal']) {
        await mainkan[latihan['jenis']]!(tester, soal);
        await ketuk(tester, find.byType(Tombol).last);
      }
    }
  }

  void aturLayar(WidgetTester tester, Size ukuran, double skala) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> buka(
    WidgetTester tester,
    Isi isi,
    Sesi sesi,
    Kemajuan kemajuan,
    void Function() selesai,
  ) async {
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
          selesai: selesai,
          latihan: () {},
          mulaiUlang: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (ukuran, skala) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
  ]) {
    final layar = 'di ${ukuran.width.toInt()}, huruf $skala kali';
    for (final semuaId in sesiSemua) {
      testWidgets('${semuaId.join(', ')} $layar', (tester) async {
        aturLayar(tester, ukuran, skala);
        final isi = (await tester.runAsync(Pemuat(rootBundle).isi))!;
        final kemajuan = await Kemajuan.buka();
        final sesi = isi.jalur.sesi.firstWhere(
          (s) => s.pelajaran.any((p) => p.id == semuaId.first),
        );
        expect([for (final p in sesi.pelajaran) p.id], semuaId);
        var selesai = false;
        await buka(tester, isi, sesi, kemajuan, () => selesai = true);
        for (final (i, pelajaran) in sesi.pelajaran.indexed) {
          final id = pelajaran.id;
          await tombol(tester, 'Masuk');
          await tombol(tester, 'Mulai belajar');
          await lewatiTeori(tester, pelajaran.teori!);
          await tombol(tester, 'Lanjut');
          await tombol(tester, 'Lanjut');
          await tombol(tester, 'Saya paham, cek sekarang');
          final List cek = berkas[id]!['cek']['soal'];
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
          if (i < sesi.pelajaran.length - 1) {
            await tombol(tester, 'Lanjut ke ${sesi.pelajaran[i + 1].sebutan}');
          }
        }
        if (sesi.ringkasan != null) {
          await tombol(tester, 'Lihat ringkasan');
          expect(find.byType(LayarRingkasan), findsOneWidget);
        }
        await tombol(tester, 'Mulai latihan');
        await kerjakan(tester, berkas[semuaId.last]!['latihan']);
        expect(find.byType(LayarSelesai), findsOneWidget);
        expect(kemajuan.pelajaran(sesi.idLatihan).keliru, isEmpty);
        await tombol(tester, 'Selesai');
        expect(selesai, isTrue);
      });
    }

    for (final json in penutup) {
      testWidgets('penutup Tahap ${json['tahap']} $layar', (tester) async {
        aturLayar(tester, ukuran, skala);
        final isi = (await tester.runAsync(Pemuat(rootBundle).isi))!;
        final kemajuan = await Kemajuan.buka();
        final sesi = isi.jalur.tahap[json['tahap'] - 1].sesi.last.sesi!;
        var selesai = false;
        await buka(tester, isi, sesi, kemajuan, () => selesai = true);
        await kerjakan(tester, json['latihan']);
        expect(find.byType(LayarTahapSelesai), findsOneWidget);
        expect(kemajuan.pelajaran(sesi.idLatihan).keliru, isEmpty);
        await ketuk(tester, find.byType(Tombol).last);
        expect(selesai, isTrue);
      });
    }
  }
}

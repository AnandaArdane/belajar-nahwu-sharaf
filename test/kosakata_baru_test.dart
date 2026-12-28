import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/latihan/cari_arti.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/latihan/pilih_arab.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';
import 'tanda_uji.dart';

// Isi papan PilihArab dan CariArti di desain, termasuk ejaan tanpa tatweel.
const _desain = 'test/data/latihan/kosakata-desain.json';

void main() {
  setUpAll(muatHuruf);
  setUp(siapkanTanda);

  final pemuat = Pemuat(rootBundle);

  Future<List<Latihan>> baca(WidgetTester tester, Json json) async =>
      (await tester.runAsync(
        () async => bacaLatihan(json, await pemuat.materi),
      ))!;

  Future<void> pasang(
    WidgetTester tester,
    Latihan latihan, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
    bool putaran = true,
    String? materi,
    bool Function(String)? diajarkan,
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
          [latihan],
          materi: materi,
          key: UniqueKey(),
          keluar: () {},
          selesai: selesai ?? (_) {},
          putaran: putaran,
          diajarkan: diajarkan,
          tandai: penandaUji,
          teksAkhir: 'Lihat hasilnya',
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

  Finder kata(String teks) => find.byWidgetPredicate(
    (w) => w is TeksArab && w.potongan.single.teks == teks,
  );

  testWidgets('sama dengan desain', (tester) async {
    final latihan = await baca(tester, bacaJson(_desain));
    for (final (jenis, papan, diketuk) in [
      (0, 'PilihArab', null),
      (0, 'PilihArabBenar', 'قَلْب'),
      (0, 'PilihArabSalah', 'قَلَم'),
      (1, 'CariArti', null),
      (1, 'CariArtiBenar', 'ٱلْأَرْضَ'),
      (1, 'CariArtiSalah', 'خَلَقَ'),
    ]) {
      await pasang(
        tester,
        _SoalKelima(latihan[jenis]),
        materi: ['Kata yang sudah dikenal', 'Kata yang menamai'][jenis],
      );
      for (var i = 0; i < 4; i++) {
        await ketuk(tester, find.text('benar'));
      }
      if (diketuk != null) await ketuk(tester, kata(diketuk));
      await expectLater(
        find.byType(LayarLatihan),
        matchesGoldenFile('golden/$papan.png'),
      );
    }
  });

  testWidgets('memilih kata Arab sampai benar', (tester) async {
    final hasil = <Set<String>>[];
    final latihan = (await baca(tester, bacaJson(_desain))).first;
    expect(latihan, isA<LatihanPilihArab>());
    expect((latihan.kataSoal(0), latihan.namaSoal(0)), ('قَلْب', 'hati'));
    await pasang(tester, latihan, selesai: hasil.add);
    await ketuk(tester, find.text('Saya belum yakin'));
    expect(find.text('Tidak apa-apa'), findsOneWidget);
    expect(find.text('Bukan'), findsNothing);
    expect(find.text('Ini jawabannya'), findsOneWidget);
    // Jawabannya tidak bisa diganti.
    await tester.tap(kata('قَلْب'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Tidak apa-apa'), findsOneWidget);
    await ketuk(tester, find.text('Lanjut'));
    expect(find.text('Coba sekali lagi'), findsOneWidget);
    await ketuk(tester, kata('قَلْب'));
    expect(find.textContaining('muncul lagi'), findsNothing);
    await ketuk(tester, find.text('Lihat hasilnya'));
    expect(hasil, [
      {'arab-1'},
    ]);
  });

  testWidgets('kata yang keliru dijelaskan menurut yang sudah dipelajari', (
    tester,
  ) async {
    final latihan = (await baca(tester, bacaJson(_desain))).last;
    expect(latihan, isA<LatihanCariArti>());
    expect((latihan.kataSoal(0), latihan.namaSoal(0)), ('ٱلْأَرْضَ', 'bumi'));

    Future<void> dijelaskan(String diketuk, String teks) async {
      await ketuk(tester, kata(diketuk));
      expect(find.text('Belum tepat'), findsOneWidget);
      expect(find.textContaining(teks), findsOneWidget);
      expect(find.text('Arti ayat'), findsOneWidget);
    }

    await pasang(tester, latihan);
    await dijelaskan('خَلَقَ', 'خَلَقَ berarti menciptakan.');
    await pasang(tester, latihan);
    await dijelaskan('ٱلْعُلَى', 'ٱلْعُلَى belum dipelajari.');
    // خَلَقَ diajarkan di 1.5.
    await pasang(tester, latihan, diajarkan: (id) => id != '1.5');
    await dijelaskan('خَلَقَ', 'خَلَقَ belum dipelajari.');

    await pasang(tester, latihan);
    await ketuk(tester, find.text('Saya belum yakin'));
    expect(find.textContaining('belum dipelajari'), findsNothing);
    expect(find.text('Arti ayat'), findsOneWidget);
  });

  test('kata yang dicari harus ada di ayat dan terjemahannya', () async {
    final materi = await pemuat.materi;
    for (final Json ubah in [
      {'cari': '20:4:9'},
      {'terjemahan': 'tanpa artinya'},
    ]) {
      final json = bacaJson(_desain);
      (json['latihan'][1]['soal'][0] as Json).addAll(ubah);
      expect(() => bacaLatihan(json, materi), throwsFormatException);
    }
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  group('semua soal di bank muat dan bisa dijawab', () {
    for (final (ukuran, skala) in [
      (const Size(390, 844), 1.0),
      (const Size(320, 568), 1.0),
      (const Size(320, 568), 2.0),
    ]) {
      testWidgets('$ukuran, huruf $skala', (tester) async {
        var jumlah = 0;
        for (final berkas in Directory('data/bank').listSync()) {
          if (!berkas.path.endsWith('.json')) continue;
          final json = bacaJson(berkas.path);
          for (final latihan in await baca(tester, json)) {
            if (latihan is! LatihanPilihArab && latihan is! LatihanCariArti) {
              continue;
            }
            for (final (i, _) in latihan.idSoal.indexed) {
              jumlah++;
              await pasang(
                tester,
                _SatuSoal(latihan, i),
                ukuran: ukuran,
                skala: skala,
              );
              await ketuk(tester, kata(latihan.kataSoal(i)).first);
              expect(find.text('Lihat hasilnya'), findsOneWidget);
            }
          }
        }
        expect(jumlah, greaterThan(400));
      });
    }
  });
}

/// Soal kelima dari sepuluh, supaya kemajuannya sama dengan papan desain.
class _SoalKelima extends Latihan {
  const _SoalKelima(this.latihan);

  final Latihan latihan;

  @override
  List<String> get idSoal => [for (var i = 0; i < 10; i++) 'soal-$i'];

  @override
  String kataSoal(int soal) => latihan.kataSoal(0);

  @override
  Widget tampilkan(int soal, Giliran giliran) => soal == 4
      ? latihan.tampilkan(0, giliran)
      : TextButton(
          onPressed: () {
            giliran.jawab(benar: true);
            giliran.lanjut();
          },
          child: const Text('benar'),
        );
}

/// Satu soal saja, supaya setiap soal bank dibuka dari awal.
class _SatuSoal extends Latihan {
  const _SatuSoal(this.latihan, this.nomor);

  final Latihan latihan;
  final int nomor;

  @override
  List<String> get idSoal => [latihan.idSoal[nomor]];

  @override
  String kataSoal(int soal) => latihan.kataSoal(nomor);

  @override
  Widget tampilkan(int soal, Giliran giliran) =>
      latihan.tampilkan(nomor, giliran);
}

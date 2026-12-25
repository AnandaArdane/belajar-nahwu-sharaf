import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/isian.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/antrean.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'muat_huruf.dart';

// Isi papan Penutup di desain, termasuk ejaan tanpa tatweel dan arti "milik
// Allah" yang tidak dipakai di data, supaya gambarnya bisa dibandingkan.
const _desain = 'test/data/latihan/penutup-desain.json';

// Contoh yang lolos pemeriksaan isi di alat/pelajaran.
const _contoh = 'alat/pelajaran/uji/tahap-1.json';

Json _berkas(String nama) => jsonDecode(File(nama).readAsStringSync());

void main() {
  setUpAll(muatHuruf);

  final pemuat = Pemuat(rootBundle);

  Future<List<Latihan>> baca(WidgetTester tester, String nama) async =>
      (await tester.runAsync(
        () async => bacaLatihan(_berkas(nama), await pemuat.materi),
      ))!;

  Future<void> pasang(
    WidgetTester tester,
    List<Latihan> latihan, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
    VoidCallback? keluar,
    ValueChanged<Set<String>>? selesai,
    ValueChanged<String>? tandai,
    String? teksAkhir = 'Lihat hasilnya',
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
          key: UniqueKey(),
          keluar: keluar ?? () {},
          selesai: selesai ?? (_) {},
          tandai: tandai,
          teksAkhir: teksAkhir,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ketuk(WidgetTester tester, String teks) async {
    await tester.ensureVisible(find.text(teks));
    await tester.pumpAndSettle();
    await tester.tap(find.text(teks));
    await tester.pumpAndSettle();
  }

  (int, int) kemajuan(WidgetTester tester) {
    final kepala = tester.widget<KepalaLatihan>(find.byType(KepalaLatihan));
    return (kepala.maju, kepala.dari);
  }

  testWidgets('sama dengan desain', (tester) async {
    await pasang(tester, await baca(tester, _desain), tandai: (_) {});
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/Penutup.png'),
    );
    await ketuk(tester, 'dengan nama Allah');
    await ketuk(tester, 'Lanjut');
    await ketuk(tester, 'Maha Penyayang');
    await ketuk(tester, 'Lanjut');
    await ketuk(tester, 'dengan nama Allah');
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/PenutupSalah.png'),
    );
  });

  testWidgets('soal yang keliru diulang sampai benar', (tester) async {
    final hasil = <Set<String>>[];
    await pasang(tester, await baca(tester, _contoh), selesai: hasil.add);
    expect(kemajuan(tester), (0, 4));

    // Keliru: dijelaskan, dan kemajuannya tidak bertambah.
    await ketuk(tester, 'dari Allah');
    expect(find.text('Belum tepat'), findsOneWidget);
    expect(find.text('Bukan'), findsOneWidget);
    expect(find.text('Ini jawabannya'), findsOneWidget);
    expect(
      find.textContaining(
        'berarti dengan nama Allah. بِـ berarti dengan, lalu disusul nama '
        'Allah. Soal ini muncul lagi di akhir.',
      ),
      findsOneWidget,
    );
    expect(kemajuan(tester), (0, 4));
    // Jawabannya tidak bisa diganti.
    await tester.tap(find.text('dengan nama Allah'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Belum tepat'), findsOneWidget);
    await ketuk(tester, 'Lanjut');

    // Benar: kemajuan langsung bertambah.
    await ketuk(tester, 'Maha Penyayang');
    expect(find.text('Benar'), findsNWidgets(2));
    expect(find.textContaining('muncul lagi'), findsNothing);
    expect(kemajuan(tester), (1, 4));
    await ketuk(tester, 'Lanjut');

    // Belum yakin diperlakukan seperti keliru, tanpa menyalahkan.
    await ketuk(tester, 'Saya belum yakin');
    expect(find.text('Tidak apa-apa'), findsOneWidget);
    expect(find.text('Bukan'), findsNothing);
    await ketuk(tester, 'Lanjut');
    await ketuk(tester, 'Maha Penyayang');
    await ketuk(tester, 'Lanjut');
    expect(kemajuan(tester), (2, 4));

    // Kedua soal tadi muncul lagi tanpa jawaban lamanya, dan yang keliru lagi
    // tetap diulang walaupun tinggal satu.
    await ketuk(tester, 'dengan nama Allah');
    await ketuk(tester, 'Lanjut');
    expect(find.text('Pilih satu arti'), findsOneWidget);
    await ketuk(tester, 'nama Allah');
    expect(find.text('Lihat hasilnya'), findsNothing);
    await ketuk(tester, 'Lanjut');
    expect(hasil, isEmpty);
    await ketuk(tester, 'Tuhan semesta alam');
    expect(kemajuan(tester), (4, 4));
    await ketuk(tester, 'Lihat hasilnya');
    await ketuk(tester, 'Lihat hasilnya');
    expect(hasil, [
      {'tutup-1', 'tutup-3'},
    ]);
  });

  testWidgets('beberapa latihan dihitung per latihan', (tester) async {
    final hasil = <Set<String>>[];
    await pasang(tester, const [
      _LatihanUji(['a', 'b']),
      _LatihanUji(['c']),
    ], selesai: hasil.add);
    expect(kemajuan(tester), (1, 2));
    await ketuk(tester, 'keliru a akhir=false null');
    await ketuk(tester, 'benar b akhir=false null');
    expect(kemajuan(tester), (1, 2));
    await ketuk(tester, 'benar a akhir=true null');
    expect(kemajuan(tester), (2, 2));
    await ketuk(tester, 'benar c akhir=true Lihat hasilnya');
    expect(hasil, [
      {'a'},
    ]);
  });

  testWidgets('keluar dan menandai soal', (tester) async {
    final ditandai = <String>[];
    var keluar = 0;
    final latihan = await baca(tester, _contoh);
    await pasang(tester, latihan, keluar: () => keluar++, tandai: ditandai.add);
    // Hanya bisa ditandai setelah dijawab.
    expect(find.text('Tandai'), findsNothing);
    await ketuk(tester, 'dengan nama Allah');
    await ketuk(tester, 'Tandai');
    expect(ditandai, ['tutup-1']);
    await tester.tap(find.bySemanticsLabel('Keluar dari latihan'));
    expect(keluar, 1);

    await pasang(tester, latihan);
    await ketuk(tester, 'dengan nama Allah');
    expect(find.text('Tandai'), findsNothing);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('muat di layar kecil dan penjelasannya terlihat', (tester) async {
    final latihan = await baca(tester, _contoh);
    for (final skala in [1.0, 1.5, 2.0]) {
      await pasang(
        tester,
        latihan,
        ukuran: const Size(320, 568),
        skala: skala,
        tandai: (_) {},
      );
      await ketuk(tester, 'dari Allah');
      final penjelasan = tester.getRect(find.textContaining('muncul lagi'));
      final tombol = tester.getRect(find.widgetWithText(Tombol, 'Lanjut'));
      expect(penjelasan.bottom, lessThanOrEqualTo(tombol.top));
    }
  });

  test('antrean habis setelah semua soal benar', () {
    final antrean = Antrean(2);
    expect((antrean.sekarang, antrean.selesai), (0, 0));
    antrean.lanjut(benar: false);
    expect((antrean.sekarang, antrean.selesai), (1, 0));
    antrean.lanjut(benar: true);
    expect((antrean.sekarang, antrean.terakhir), (0, true));
    antrean.lanjut(benar: false);
    expect((antrean.sekarang, antrean.selesai), (0, 1));
    antrean.lanjut(benar: true);
    expect((antrean.habis, antrean.selesai), (true, 2));
  });

  test('isian kalimat', () {
    expect(
      isiKalimat('{pilihan} bukan {kunci}.', {
        'pilihan': 'hati',
        'kunci': 'pena',
      }),
      'Hati bukan pena.',
    );
    expect(() => isiKalimat('{lain}', {}), throwsFormatException);
  });

  test('jenis atau format yang tidak dikenal ditolak', () async {
    final materi = await pemuat.materi;
    for (final berkas in [
      {'format': 2, 'latihan': []},
      {
        'format': 1,
        'latihan': [
          {'jenis': 'video'},
        ],
      },
    ]) {
      expect(() => bacaLatihan(berkas, materi), throwsFormatException);
    }
  });
}

/// Jenis latihan paling sederhana: dua tombol.
class _LatihanUji extends Latihan {
  const _LatihanUji(this.idSoal);

  @override
  final List<String> idSoal;

  @override
  Widget tampilkan(int soal, Giliran giliran) => Column(
    children: [
      for (final benar in [true, false])
        TextButton(
          onPressed: () {
            giliran.jawab(benar: benar);
            giliran.lanjut();
          },
          child: Text(
            '${benar ? 'benar' : 'keliru'} ${idSoal[soal]} '
            'akhir=${giliran.terakhir} ${giliran.teksAkhir}',
          ),
        ),
    ],
  );
}

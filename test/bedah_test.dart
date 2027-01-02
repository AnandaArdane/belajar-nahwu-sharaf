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

// Papan Bedah di desain memakai isi pelajarannya langsung.
const _berkas = 'data/pelajaran/11.5.json';

const _majrur = 'Majrur';
const _mudhafIlaih = 'Mudhaf ilaih';
const _mafulBih = "Maf'ul bih";

void main() {
  setUpAll(muatHuruf);
  setUp(siapkanTanda);

  final pemuat = Pemuat(rootBundle);

  /// Isi 11.5 dengan latihan bedahnya saja.
  Json berkas() {
    final Json json = jsonDecode(File(_berkas).readAsStringSync());
    final List latihan = json['latihan'];
    expect(latihan.first['jenis'], 'bedah');
    return json..['latihan'] = [latihan.first];
  }

  Future<List<Latihan>> baca(WidgetTester tester, [Json? json]) async =>
      (await tester.runAsync(
        () async => bacaLatihan(json ?? berkas(), await pemuat.materi),
      ))!;

  Future<void> pasang(
    WidgetTester tester,
    List<Latihan> latihan, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
    void Function(String id, {required bool benar})? dijawab,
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
          materi: 'Bedah mandiri',
          key: UniqueKey(),
          keluar: () {},
          dijawab: dijawab,
          selesai: selesai ?? (_) {},
          tandai: penandaUji,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ketuk(WidgetTester tester, String teks) async {
    // Di layar kecil, pilihannya bisa sudah tergulir ke luar layar.
    final tujuan = find.text(teks, skipOffstage: false).last;
    await tester.ensureVisible(tujuan);
    await tester.pumpAndSettle();
    await tester.tap(tujuan, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  Future<void> buka(WidgetTester tester, int jumlah) async {
    for (var i = 0; i < jumlah; i++) {
      await ketuk(
        tester,
        i == 0 ? 'Buka bantuan pertama' : 'Buka bantuan berikutnya',
      );
    }
  }

  // Yang dilakukan sebelum gambarnya diambil. Kecuali Bedah, semua papan
  // dimulai dari kata kedua.
  final papan = <String, Future<void> Function(WidgetTester)>{
    'Bedah': (tester) async {},
    'BedahMulai': (tester) async {},
    'BedahBantu1': (tester) => buka(tester, 1),
    'BedahBantu2': (tester) => buka(tester, 2),
    'BedahBantu3': (tester) => buka(tester, 3),
    'BedahKeliru': (tester) async {
      await buka(tester, 1);
      await ketuk(tester, _majrur);
    },
    'BedahBenar': (tester) async {
      await buka(tester, 2);
      await ketuk(tester, _mudhafIlaih);
    },
    'BedahRagu': (tester) async {
      await buka(tester, 3);
      await ketuk(tester, 'Saya belum yakin');
    },
    'BedahHasil': (tester) async {
      await buka(tester, 2);
      await ketuk(tester, _mudhafIlaih);
      await ketuk(tester, 'Kata berikutnya');
      await buka(tester, 1);
      await ketuk(tester, _majrur);
      await ketuk(tester, 'Lihat hasilnya');
    },
    'BedahHasilSendiri': (tester) async {
      await ketuk(tester, _mudhafIlaih);
      await ketuk(tester, 'Kata berikutnya');
      await ketuk(tester, _majrur);
      await ketuk(tester, 'Lihat hasilnya');
    },
  };
  for (final MapEntry(key: nama, value: lakukan) in papan.entries) {
    testWidgets('$nama sama dengan desain', (tester) async {
      await pasang(tester, [
        ...await baca(tester),
        for (var i = 0; i < 6; i++) const _Lain(),
      ]);
      if (nama != 'Bedah') {
        await ketuk(tester, _majrur);
        await ketuk(tester, 'Kata berikutnya');
      }
      await lakukan(tester);
      await expectLater(
        find.byType(LayarLatihan),
        matchesGoldenFile('golden/$nama.png'),
      );
    });
  }

  testWidgets('kata yang keliru atau belum yakin muncul lagi di akhir', (
    tester,
  ) async {
    final dijawab = <(String, bool)>[];
    final hasil = <Set<String>>[];
    await pasang(
      tester,
      await baca(tester),
      dijawab: (id, {required benar}) => dijawab.add((id, benar)),
      selesai: hasil.add,
    );
    int maju() => tester.widget<KepalaLatihan>(find.byType(KepalaLatihan)).maju;

    // Keliru, lalu alasannya tampil dan pilihan lain masih bisa dicoba.
    expect(find.text('al-Falaq ayat 4, kata 1 dari 3'), findsOneWidget);
    await ketuk(tester, _mafulBih);
    expect(
      find.textContaining('Belum tepat.', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Bukan'), findsOneWidget);
    await ketuk(tester, _mafulBih);
    expect(find.text('Bukan'), findsOneWidget);
    await ketuk(tester, _majrur);
    expect(find.textContaining('muncul lagi di akhir'), findsOneWidget);
    expect(maju(), 0);
    await ketuk(tester, 'Kata berikutnya');
    expect(maju(), 0);

    // Benar dengan bantuan tidak diulang.
    expect(find.text('al-Falaq ayat 4, kata 2 dari 3'), findsOneWidget);
    await buka(tester, 1);
    await ketuk(tester, _mudhafIlaih);
    expect(find.textContaining('muncul lagi'), findsNothing);
    await ketuk(tester, 'Kata berikutnya');
    expect(maju(), 1);

    await buka(tester, 3);
    await ketuk(tester, 'Saya belum yakin');
    expect(find.text('Ini jawabannya'), findsOneWidget);
    await ketuk(tester, 'Kata berikutnya');

    // Bantuannya tertutup lagi, dan kedudukannya belum tampil di ayat.
    expect(find.text('al-Falaq ayat 4, kata 1 dari 3, diulang'), findsOne);
    expect(find.text('Belum dipakai'), findsOneWidget);
    expect(find.text('majrur'), findsNothing);
    expect(find.text('mudhaf ilaih'), findsOneWidget);
    await ketuk(tester, _majrur);
    await ketuk(tester, 'Kata berikutnya');
    await ketuk(tester, _majrur);
    expect(dijawab, isEmpty);
    await ketuk(tester, 'Lihat hasilnya');

    // Dihitung bantuan terbanyak dari kedua putaran: 0, 1, dan 3.
    expect(find.text('4 bantuan dipakai'), findsOneWidget);
    expect(find.text('Tanpa bantuan, diulang'), findsOneWidget);
    expect(find.text('3 bantuan, diulang'), findsOneWidget);
    expect(find.text('Tidak ditanyakan'), findsNWidgets(2));
    expect(maju(), 3);
    // Tercatat pernah keliru, tetapi ayatnya tidak diulang dari awal.
    expect(dijawab, [('bedah-1', false)]);
    await ketuk(tester, 'Lanjut');
    expect(hasil, [
      {'bedah-1'},
    ]);
  });

  testWidgets('dibedah lagi dari awal', (tester) async {
    final hasil = <Set<String>>[];
    await pasang(tester, await baca(tester), selesai: hasil.add);
    for (var i = 0; i < 2; i++) {
      await ketuk(tester, _majrur);
      await ketuk(tester, 'Kata berikutnya');
      await ketuk(tester, _mudhafIlaih);
      await ketuk(tester, 'Kata berikutnya');
      await ketuk(tester, _majrur);
      await ketuk(tester, 'Lihat hasilnya');
      expect(find.text('Tanpa bantuan sama sekali'), findsOneWidget);
      if (i == 0) {
        await tester.tap(find.bySemanticsLabel('Bedah ayat ini lagi'));
        await tester.pumpAndSettle();
        expect(find.text('al-Falaq ayat 4, kata 1 dari 3'), findsOneWidget);
      }
    }
    await ketuk(tester, 'Lanjut');
    expect(hasil, [<String>{}]);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('bisa diselesaikan di layar kecil', (tester) async {
    for (final skala in [1.0, 1.5, 2.0]) {
      var selesai = false;
      await pasang(
        tester,
        await baca(tester),
        ukuran: const Size(320, 568),
        skala: skala,
        selesai: (_) => selesai = true,
      );
      // Tombolnya selalu terlihat, dan yang baru muncul tidak tertutup.
      void terlihat(Finder isi) {
        final tombol = tester.getRect(find.byType(Tombol));
        expect(tombol.bottom, lessThanOrEqualTo(548));
        final letak = tester.getRect(isi);
        expect(letak.top, greaterThanOrEqualTo(0));
        expect(letak.bottom, lessThanOrEqualTo(tombol.top));
      }

      for (var i = 0; i < 3; i++) {
        await ketuk(tester, _mafulBih);
        terlihat(find.textContaining('Belum tepat.', findRichText: true));
        await buka(tester, 3);
        terlihat(find.text('3. Contoh yang mirip'));
        await ketuk(tester, 'Saya belum yakin');
        terlihat(find.text('Tidak apa-apa'));
        await ketuk(tester, 'Kata berikutnya');
        expect(
          find.text('al-Falaq ayat 4, kata ${(i + 1) % 3 + 1} dari 3'),
          i < 2 ? findsOneWidget : findsNothing,
        );
      }
      for (final kunci in [_majrur, _mudhafIlaih, _majrur]) {
        await ketuk(tester, kunci);
        terlihat(find.text('Benar').last);
        await tester.tap(find.byType(Tombol));
        await tester.pumpAndSettle();
      }
      expect(find.text('Ayat 4 selesai dibedah'), findsOneWidget);
      await ketuk(tester, 'Lanjut');
      expect(selesai, isTrue);
    }
  });

  testWidgets('soal yang tidak lengkap ditolak', (tester) async {
    final materi = (await tester.runAsync(() => pemuat.materi))!;
    for (final ubah in <void Function(Json)>[
      (s) => s['kata'][0]['jawab'] = 3,
      (s) => s['kata'][0]['lokasi'] = '113:5:2',
      (s) => s['kata'][0]['keliru'].remove('1'),
      (s) => s['lain'].remove('113:4:1'),
      (s) => s['kata'].removeLast(),
    ]) {
      final json = berkas();
      ubah(json['latihan'][0]['soal'][0]);
      expect(() => bacaLatihan(json, materi), throwsFormatException);
    }
  });
}

/// Pengisi garis kemajuan, supaya latihannya pertama dari tujuh seperti di
/// desain.
class _Lain extends Latihan {
  const _Lain();

  @override
  List<String> get idSoal => const ['lain'];

  @override
  String kataSoal(int soal) => '';

  @override
  Widget tampilkan(int soal, Giliran giliran) => const SizedBox();
}

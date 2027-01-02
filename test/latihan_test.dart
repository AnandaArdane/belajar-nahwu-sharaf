import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/ayat.dart';
import 'package:belajar_nahwu_sharaf/data/isian.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/kerangka_panel.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/antrean.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'muat_huruf.dart';
import 'tanda_uji.dart';

// Isi papan Penutup di desain, termasuk ejaan tanpa tatweel dan arti "milik
// Allah" yang tidak dipakai di data, supaya gambarnya bisa dibandingkan.
const _desain = 'test/data/latihan/penutup-desain.json';

// Contoh yang lolos pemeriksaan isi di alat/pelajaran.
const _contoh = 'alat/pelajaran/uji/tahap-1.json';

const _buruIsim = 'test/data/latihan/buru-isim-desain.json';
const _buruFiil = 'test/data/latihan/buru-fiil-desain.json';
const _buruHuruf = 'test/data/latihan/buru-huruf-desain.json';

Json _berkas(String nama) => jsonDecode(File(nama).readAsStringSync());

void main() {
  setUpAll(muatHuruf);
  setUp(siapkanTanda);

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
    Penanda? tandai,
    String? materi,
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
          materi: materi,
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

  Future<void> ketuk(WidgetTester tester, String teks, [int? ke]) async {
    // Yang belum tergulir ke layar ikut dicari.
    final semua = find.text(teks, skipOffstage: false);
    final tujuan = ke == null ? semua : semua.at(ke);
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
    await pasang(tester, await baca(tester, _desain), tandai: penandaUji);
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

  testWidgets('berburu isim sama dengan desain', (tester) async {
    final buru = await baca(tester, _buruIsim);
    await pasang(
      tester,
      [
        const _LatihanUji(['a']),
        ...buru,
      ],
      tandai: penandaUji,
      teksAkhir: null,
      materi: 'Tanda isim',
    );
    await ketuk(tester, 'benar a akhir=true null');
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/LatBuru.png'),
    );
    for (final kata in ['وَٱلْعَصْرِ', 'ٱلْإِنسَٰنَ', 'خُسْرٍ']) {
      await ketuk(tester, kata);
    }
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/JLatBuru.png'),
    );
  });

  testWidgets("berburu fi'il sama dengan desain", (tester) async {
    const lain = _LatihanUji(['a']);
    final buru = await baca(tester, _buruFiil);
    await pasang(
      tester,
      [lain, lain, ...buru, lain, lain, lain],
      tandai: penandaUji,
      materi: 'Memilah setiap kata',
    );
    await ketuk(tester, 'benar a akhir=true null');
    await ketuk(tester, 'benar a akhir=true null');
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/Buru.png'),
    );
    for (final kata in ['نَعْبُدُ', 'نَسْتَعِينُ', 'ٱهْدِنَا']) {
      await ketuk(tester, kata);
    }
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/JawabBuru.png'),
    );
  });

  testWidgets('berburu huruf sama dengan desain', (tester) async {
    const lain = _LatihanUji(['a']);
    final buru = await baca(tester, _buruHuruf);
    for (final (papan, diketuk) in [
      ('BuruHuruf', <int>[]),
      ('BuruHurufKeliru', [0, 1]),
      ('JawabBuruHuruf', [0, 2, 3]),
    ]) {
      await pasang(
        tester,
        [lain, lain, ...buru, lain, lain, lain],
        tandai: penandaUji,
        materi: 'Memilah setiap kata',
      );
      await ketuk(tester, 'benar a akhir=true null');
      await ketuk(tester, 'benar a akhir=true null');
      // Satu katanya muncul dua kali, jadi diketuk menurut urutannya.
      for (final i in diketuk) {
        await tester.tap(find.byType(TeksArab).at(i));
        await tester.pumpAndSettle();
      }
      await expectLater(
        find.byType(LayarLatihan),
        matchesGoldenFile('golden/$papan.png'),
      );
    }
  });

  testWidgets('berburu sampai semua kata ditemukan', (tester) async {
    final hasil = <Set<String>>[];
    // Kedua contoh digabung, supaya soal yang keliru punya antrean.
    final json = _berkas(_buruIsim);
    final Json buru = json['latihan'][0];
    buru['soal'].add({...buru['soal'][0] as Json, 'id': 'buru-2'});
    final latihan = (await tester.runAsync(
      () async => bacaLatihan(json, await pemuat.materi),
    ))!;
    await pasang(tester, latihan, selesai: hasil.add);

    expect(find.bySemanticsLabel('0 dari 3 ditemukan'), findsOneWidget);
    await ketuk(tester, 'إِنَّ');
    expect(find.textContaining('Kata ini tidak punya'), findsOneWidget);
    expect(find.bySemanticsLabel('0 dari 3 ditemukan'), findsOneWidget);
    await ketuk(tester, 'خُسْرٍ');
    await ketuk(tester, 'خُسْرٍ');
    expect(find.textContaining('akhirnya bertanwin'), findsOneWidget);
    expect(find.bySemanticsLabel('1 dari 3 ditemukan'), findsOneWidget);
    await ketuk(tester, 'وَٱلْعَصْرِ');
    await ketuk(tester, 'ٱلْإِنسَٰنَ');

    // Ditemukan semua, tetapi sempat keliru.
    expect(find.text('Benar'), findsOneWidget);
    expect(find.textContaining('muncul lagi di akhir'), findsOneWidget);
    expect(kemajuan(tester), (0, 2));
    await tester.tap(find.text('لَفِى'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(PanelHasil), findsOneWidget);
    await ketuk(tester, 'Lanjut');

    Future<void> temukanSemua() async {
      for (final kata in ['وَٱلْعَصْرِ', 'ٱلْإِنسَٰنَ', 'خُسْرٍ']) {
        await ketuk(tester, kata);
      }
    }

    // Diulang dengan tombolnya: mulai dari awal, dan hasil terakhir yang dipakai.
    await ketuk(tester, 'لَفِى');
    await temukanSemua();
    expect(kemajuan(tester), (0, 2));
    await tester.tap(find.bySemanticsLabel('Coba soal ini lagi'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('0 dari 3 ditemukan'), findsOneWidget);
    await temukanSemua();
    expect(find.textContaining('muncul lagi'), findsNothing);
    expect(kemajuan(tester), (1, 2));
    await ketuk(tester, 'Lanjut');

    await temukanSemua();
    await ketuk(tester, 'Lihat hasilnya');
    expect(hasil, [
      {'buru-1', 'buru-2'},
    ]);
  });

  testWidgets('semua latihan berburu di data bisa diselesaikan', (
    tester,
  ) async {
    for (final berkas in [
      ...Directory('data/pelajaran').listSync(),
      ...Directory('data/bank').listSync(),
    ]) {
      if (!berkas.path.endsWith('.json')) continue;
      final json = _berkas(berkas.path);
      json['latihan'] = [
        for (final l in json['latihan'])
          if (l['jenis'] == 'buru') l,
      ];
      final latihan = (await tester.runAsync(
        () async => bacaLatihan(json, await pemuat.materi),
      ))!;
      for (final (i, l) in latihan.indexed) {
        for (final skala in [1.0, 1.5, 2.0]) {
          var selesai = false;
          await pasang(
            tester,
            [l],
            ukuran: const Size(320, 568),
            skala: skala,
            tandai: penandaUji,
            selesai: (_) => selesai = true,
          );
          for (final Json soal in json['latihan'][i]['soal']) {
            // Umpannya satu per kata dan urut, juga kalau ayatnya dipotong.
            final kata = Map<String, String>.fromIterables(
              (soal['umpan'] as Json).keys,
              [for (final a in soal['ayat']) ...List<String>.from(a['kata'])],
            );
            for (final lokasi in soal['jawab']) {
              final petunjuk = tester.getRect(find.byType(PanelPetunjuk));
              expect(petunjuk.bottom, 568);
              // Kata yang sama bisa muncul dua kali di satu ayat, misalnya فِى.
              final urutan = kata.keys
                  .takeWhile((l) => l != lokasi)
                  .where((l) => kata[l] == kata[lokasi])
                  .length;
              await ketuk(tester, kata[lokasi]!, urutan);
            }
            // Tombolnya selalu terlihat, juga dengan huruf besar.
            final tombol = find.byType(Tombol);
            expect(tester.getRect(tombol).bottom, lessThanOrEqualTo(548));
            await tester.tap(tombol);
            await tester.pumpAndSettle();
          }
          expect(selesai, isTrue);
        }
      }
    }
  });

  testWidgets('panel sampai ke tepi bawah layar', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 40, bottom: 48);
    await pasang(tester, await baca(tester, _buruIsim));
    for (final kata in ['وَٱلْعَصْرِ', 'ٱلْإِنسَٰنَ', 'خُسْرٍ']) {
      await ketuk(tester, kata);
    }
    expect(tester.getRect(find.byType(PanelHasil)).bottom, 844);
    expect(tester.getRect(find.byType(Tombol)).bottom, 844 - 48 - 20);

    tester.view.padding = const FakeViewPadding(top: 40, bottom: 48);
    await pasang(tester, await baca(tester, _contoh));
    expect(tester.getRect(find.byType(Tombol)).bottom, 844 - 48 - 20);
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
    var keluar = 0;
    final latihan = await baca(tester, _contoh);
    await pasang(tester, latihan, keluar: () => keluar++, tandai: penandaUji);
    // Hanya bisa ditandai setelah dijawab.
    expect(find.text('Tandai'), findsNothing);
    await ketuk(tester, 'dengan nama Allah');
    await ketuk(tester, 'Tandai');
    await ketuk(tester, 'Penjelasannya');
    await tester.tap(find.widgetWithText(Tombol, 'Tandai'));
    await tester.pumpAndSettle();
    final tanda = tandaUji.semua.single;
    expect((tanda.id, tanda.kata), ('uji/tutup-1', latihan.first.kataSoal(0)));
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
        tandai: penandaUji,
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

  test('letak ayat', () async {
    final materi = await pemuat.materi;
    String letak(List<String> lokasi) => letakAyat([
      for (final l in lokasi)
        Ayat.baca({
          'lokasi': l,
          'kata': ['ال'],
        }, materi),
    ]);
    expect(letak(['1:5']), 'al-Fatihah ayat 5');
    expect(letak(['1:5', '1:6']), 'al-Fatihah ayat 5 dan 6');
    expect(letak(['1:5', '1:6', '1:7']), 'al-Fatihah ayat 5 sampai 7');
    expect(letak(['1:2', '1:5', '1:6']), 'al-Fatihah ayat 2, 5, dan 6');
    expect(letak(['2:30:1-5', '103:1']), "al-Baqarah ayat 30, al-'Ashr ayat 1");
  });

  test('soal berburu yang tidak bisa diselesaikan ditolak', () async {
    final materi = await pemuat.materi;
    for (final Json ubah in [
      {'jawab': []},
      {
        'jawab': ['103:3:1'],
      },
      {'umpan': <String, dynamic>{}},
    ]) {
      final json = _berkas(_buruIsim);
      (json['latihan'][0]['soal'][0] as Json).addAll(ubah);
      expect(() => bacaLatihan(json, materi), throwsFormatException);
    }
    for (final syarat in [
      ['al', 'jenis=fiil'],
      ['lain'],
    ]) {
      final json = _berkas(_buruIsim);
      json['latihan'][0]['syarat'] = syarat;
      expect(() => bacaLatihan(json, materi), throwsFormatException);
    }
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
  String kataSoal(int soal) => idSoal[soal];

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

import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/jalur.dart';
import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/pilihan_latihan.dart';
import 'package:belajar_nahwu_sharaf/data/sesi.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/menu_utama.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/pilih_latihan.dart';
import 'package:belajar_nahwu_sharaf/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'muat_huruf.dart';

void main() {
  late Isi isi;

  /// Dua sesi pasangkan arti, 1.1 dan 1.2, lalu sesi 2.2 dan 2.3 yang asli.
  late List<PilihanLatihan> pilihan;
  late List<Sesi> sesi;

  setUpAll(() async {
    await muatHuruf();
    final pemuat = Pemuat(rootBundle);
    isi = await pemuat.isi();
    final materi = await pemuat.materi;
    Json baca(String berkas) => jsonDecode(File(berkas).readAsStringSync());
    final babak = baca('alat/pelajaran/uji/pasang-tahap-1.json');
    final contoh = await pemuat.pelajaran('2.2');
    Json pasang(int ke) {
      final Json latihan = babak['latihan'][0];
      return {
        'format': 1,
        'id': '1.$ke',
        'latihan': [
          {
            ...latihan,
            'soal': [latihan['soal'][ke - 1]],
          },
        ],
      };
    }

    final berkas = {
      for (final ke in [1, 2]) '1.$ke': pasang(ke),
      for (final id in ['2.2', '2.3']) id: baca('data/pelajaran/$id.json'),
    };
    final jalur = Jalur.baca(
      {
        'format': 1,
        'tahap': [
          {
            'nomor': 1,
            'nama': '',
            'isi': '',
            'sesi': [
              for (final id in [
                ['1.1'],
                ['1.2'],
                ['2.2', '2.3'],
              ])
                {'judul': '', 'pelajaran': id},
            ],
          },
        ],
      },
      {
        for (final MapEntry(key: id, value: isi) in berkas.entries)
          id: (
            Pelajaran(
              id: id,
              judul: id,
              gambaran: '',
              poin: const [],
              warna: contoh.warna,
              langkah: contoh.langkah,
              cek: contoh.cek,
            ),
            bacaLatihan(isi, materi),
          ),
      },
      judul: {for (final id in berkas.keys) id: id},
    );
    sesi = jalur.sesi;
    pilihan = bacaPilihanLatihan(
      baca('data/materi/latihan.json'),
      materi,
      jalur: jalur,
      berkas: berkas,
    );
  });
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  Future<void> luluskan(Kemajuan kemajuan, Iterable<Sesi> sesi) async {
    for (final s in sesi) {
      for (final p in s.pelajaran) {
        await kemajuan.catatLulus(p.id);
      }
    }
  }

  Future<void> tampilkan(
    WidgetTester tester,
    Widget aplikasi, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(aplikasi);
  }

  /// Daftar seperti di papan desain, yang menulis Kenapa harakatnya di Tahap 6. Di aplikasi latihannya sudah
  /// dipakai sejak 5.3, lihat `docs/bug-desain.md`.
  List<PilihanLatihan> sepertiDesain(List<PilihanLatihan> daftar) => [
    for (final p in daftar)
      p.judul == 'Kenapa harakatnya?'
          ? PilihanLatihan(
              judul: p.judul,
              isi: p.isi,
              tahap: 6,
              kartu: p.kartu,
              bahan: p.bahan,
            )
          : p,
  ];

  /// Seolah-olah pilihan dengan [gaya] itu sudah punya latihan di pelajaran.
  List<PilihanLatihan> terbuka(Set<GayaPilihan> gaya) => [
    for (final p in pilihan)
      p.bahan.isEmpty && gaya.contains(p.kartu!.gaya)
          ? PilihanLatihan(
              judul: p.judul,
              isi: p.isi,
              tahap: p.tahap,
              kartu: p.kartu,
              bahan: pilihan.first.bahan,
            )
          : p,
  ];

  Widget layar(
    Kemajuan kemajuan, {
    List<PilihanLatihan>? daftar,
    ValueChanged<BahanLatihan>? buka,
  }) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: temaAplikasi,
    home: Scaffold(
      body: LayarPilihLatihan(
        daftar ?? pilihan,
        kemajuan: kemajuan,
        buka: buka ?? (_) {},
      ),
      bottomNavigationBar: MenuUtama(
        halaman: HalamanUtama.values,
        dipilih: HalamanUtama.latihan,
        pilih: (_) {},
      ),
    ),
  );

  testWidgets('pilihan latihan sama dengan desain', (tester) async {
    final kemajuan = await Kemajuan.buka();
    await luluskan(kemajuan, sesi);
    await tampilkan(tester, layar(kemajuan, daftar: sepertiDesain(pilihan)));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('golden/Latihan.png'),
    );
  });

  testWidgets('kotak yang ganjil menjadi kartu lebar, sama dengan desain', (
    tester,
  ) async {
    final kemajuan = await Kemajuan.buka();
    await luluskan(kemajuan, sesi);
    await tampilkan(
      tester,
      layar(kemajuan, daftar: sepertiDesain(terbuka({GayaPilihan.fiil}))),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('golden/LatTahap3.png'),
    );
  });

  testWidgets('semua pilihan terbuka sama dengan desain', (tester) async {
    final kemajuan = await Kemajuan.buka();
    await luluskan(kemajuan, sesi);
    await tampilkan(
      tester,
      layar(kemajuan, daftar: terbuka({...GayaPilihan.values})),
    );
    expect(find.text('Terbuka setelah materinya dipelajari'), findsNothing);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('golden/LatSemua.png'),
    );
    await tester.drag(find.byType(LayarPilihLatihan), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('golden/LatSemuaBawah.png'),
    );
  });

  testWidgets('hanya yang materinya sudah dipelajari yang bisa dimulai', (
    tester,
  ) async {
    final kemajuan = await Kemajuan.buka();
    final dibuka = <String>[];
    Future<List<String>> ketukSemua() async {
      dibuka.clear();
      await tampilkan(
        tester,
        layar(kemajuan, buka: (b) => dibuka.add(b.sesi.idLatihan)),
      );
      for (final p in pilihan) {
        await tester.ensureVisible(find.text(p.judul));
        await tester.tap(find.text(p.judul));
        await tester.pumpAndSettle();
      }
      return dibuka;
    }

    expect(await ketukSemua(), isEmpty);
    // Yang tahapnya lebih awal disebut lebih dulu.
    double letak(String teks) => tester.getTopLeft(find.text(teks)).dy;
    expect(letak('Pasangkan arti'), lessThan(letak('Ketuk tandanya')));

    await luluskan(kemajuan, sesi.take(1));
    expect(await ketukSemua(), ['1.1']);
    // Sesi 2.2 dan 2.3 baru terbuka setelah keduanya lulus.
    await kemajuan.catatLulus('2.2');
    expect(await ketukSemua(), ['1.1']);
    await kemajuan.catatLulus('2.3');
    expect(await ketukSemua(), ['2.3', '2.3', '1.1']);
  });

  test('bahannya bergiliran, dari yang paling lama tidak dilatih', () async {
    var waktu = DateTime(2026, 12, 25, 9);
    final kemajuan = await Kemajuan.buka(null, () => waktu);
    final pasang = pilihan.firstWhere((p) => p.judul == 'Pasangkan arti');
    String? berikutnya() => pasang.berikutnya(kemajuan)?.sesi.idLatihan;
    Future<void> latih() async {
      waktu = waktu.add(const Duration(minutes: 5));
      final (:sesi, :latihan) = pasang.berikutnya(kemajuan)!;
      await kemajuan.catatLatihanBebas(sesi.idLatihan, latihan.idSoal, {});
    }

    expect(berikutnya(), isNull);
    await luluskan(kemajuan, sesi);
    // Latihan di dalam sesinya juga dihitung.
    await kemajuan.catatLatihan('1.1', {});
    expect(berikutnya(), '1.2');
    await latih();
    expect(berikutnya(), '1.1');
    await latih();
    expect(berikutnya(), '1.2');
    // Tetap ingat setelah aplikasi dibuka lagi.
    final lagi = await Kemajuan.buka(null, () => waktu);
    expect(pasang.berikutnya(lagi)?.sesi.idLatihan, '1.2');
  });

  testWidgets('dari menu sampai latihannya selesai', (tester) async {
    DateTime jam() => DateTime(2026, 12, 23, 9);
    final kemajuan = await Kemajuan.buka(null, jam);
    // Hanya sesi ini yang lulus, supaya latihannya pasti dari 2.3.
    await luluskan(kemajuan, isi.jalur.sesi.where((s) => s.idLatihan == '2.3'));
    await tampilkan(
      tester,
      BelajarApp(isi, kemajuan, await DaftarTanda.buka(), jam: jam),
    );
    await tester.tap(find.text('Latihan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buru isim bertanda'));
    await tester.pumpAndSettle();
    expect(find.byType(LayarLatihan), findsOneWidget);

    Future<void> ketuk(Finder apa) async {
      await tester.ensureVisible(apa);
      await tester.tap(apa);
      await tester.pumpAndSettle();
    }

    Future<void> buru() async {
      for (final i in [0, 2, 4]) {
        await ketuk(find.byType(TeksArab).at(i));
      }
    }

    // Kata kedua bukan isim bertanda, jadi soalnya diulang sekali.
    await ketuk(find.byType(TeksArab).at(1));
    await buru();
    expect(find.text('Tandai'), findsOneWidget);
    await ketuk(find.text('Lanjut'));
    await buru();
    await ketuk(find.text('Selesai'));

    expect(find.byType(LayarPilihLatihan), findsOneWidget);
    // Sesinya belum selesai, karena masih ada latihan lain di sana.
    expect(kemajuan.pelajaran('2.3').latihan, isNull);
    expect(kemajuan.belajarPada(jam()), isTrue);
    expect(kemajuan.jadwalUlang({}).bahan.keys, ['soal:2.3/buru-1']);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('muat di layar kecil dengan huruf besar', (tester) async {
    final kemajuan = await Kemajuan.buka();
    for (final (lulus, gaya) in [
      (0, <GayaPilihan>{}),
      (1, <GayaPilihan>{}),
      (3, <GayaPilihan>{}),
      // Setiap gaya bergantian menjadi kotak terakhir yang dilebarkan.
      for (final g in GayaPilihan.values) (3, {g}),
      (3, {...GayaPilihan.values}),
    ]) {
      await luluskan(kemajuan, sesi.take(lulus));
      for (final skala in [1.0, 1.5, 2.0]) {
        await tampilkan(
          tester,
          layar(kemajuan, daftar: terbuka(gaya)),
          ukuran: const Size(320, 568),
          skala: skala,
        );
        expect(tester.takeException(), isNull);
      }
    }
  });
}

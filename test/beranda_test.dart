import 'dart:convert';

import 'package:belajar_nahwu_sharaf/data/jalur.dart';
import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/menyala.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/sesi.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/menu_utama.dart';
import 'package:belajar_nahwu_sharaf/komponen/pekan_ini.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/beranda.dart';
import 'package:belajar_nahwu_sharaf/layar/jalur.dart';
import 'package:belajar_nahwu_sharaf/layar/selesai.dart';
import 'package:belajar_nahwu_sharaf/layar/utama.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';

void main() {
  late Isi isi;
  late Json berkasJalur;
  late Pelajaran contoh;

  setUpAll(() async {
    await muatHuruf();
    final pemuat = Pemuat(rootBundle);
    isi = await pemuat.isi();
    contoh = await pemuat.pelajaran('2.2');
    berkasJalur = jsonDecode(
      await rootBundle.loadString('data/materi/jalur.json'),
    );
  });
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  /// Jalur yang semua berkas pelajarannya ada, kecuali [tanpa].
  Jalur jalurLengkap({
    Set<String> tanpa = const {},
    Json Function(Json)? ubah,
    bool bebas = false,
  }) {
    final berkas = ubah == null ? berkasJalur : ubah(berkasJalur);
    return Jalur.baca(
      berkas,
      {
        for (final t in berkas['tahap'])
          for (final s in t['sesi'])
            for (final String id in s['pelajaran'])
              if (!tanpa.contains(id))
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
                  const [_LatihanKosong()],
                ),
      },
      judul: judulKurikulum(),
      bebas: bebas,
    );
  }

  Future<void> selesaikan(Kemajuan kemajuan, Sesi sesi) async {
    for (final p in sesi.pelajaran) {
      await kemajuan.catatLulus(p.id);
    }
    await kemajuan.catatLatihan(sesi.idLatihan, {});
  }

  Future<void> tampilkan(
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
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: layar,
      ),
    );
  }

  Future<void> cocok(String papan) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('golden/$papan.png'),
  );

  Widget denganMenu(HalamanUtama halaman, Widget layar) => Scaffold(
    body: layar,
    bottomNavigationBar: MenuUtama(
      halaman: HalamanUtama.values,
      dipilih: halaman,
      pilih: (_) {},
    ),
  );

  Set<int> sampai(int jumlah) => {for (var i = 0; i < jumlah; i++) i};

  // Isinya mengikuti papan desain. 23 Desember 2026 hari Rabu.
  final rabu = DateTime(2026, 12, 23);

  Widget beranda({int? libur = DateTime.friday}) => denganMenu(
    HalamanUtama.beranda,
    TampilanBeranda(
      surah: isi.surah.first.nama,
      kata: isi.surah.first.kata,
      menyala: sampai(18),
      sesi: SesiHariIni(
        keterangan: 'sekitar 10 menit',
        bagian: const [
          BagianSesi('Belajar', 'Tanda isim', menyala: true),
          BagianSesi('Latihan', '2 jenis', menyala: false),
          BagianSesi('Ulang', '8 kata', menyala: false),
          BagianSesi('Ayat', 'al-Fatihah 7', menyala: false),
        ],
        tombol: 'Mulai sesi',
        ketuk: () {},
      ),
      pekan: PekanIni(
        hariIni: rabu,
        belajar: (hari) => hari.isBefore(rabu),
        libur: (_) => libur,
        gantiLibur: (_) {},
      ),
    ),
  );

  /// Beranda sesudah sesi hari ini selesai.
  Widget sesudahSesi({
    required String judul,
    String? keterangan,
    required String ulang,
    required bool sudahUlang,
    required String tombol,
    GayaTombol gaya = GayaTombol.utama,
  }) => denganMenu(
    HalamanUtama.beranda,
    TampilanBeranda(
      surah: isi.surah.first.nama,
      kata: isi.surah.first.kata,
      menyala: sampai(20),
      sesi: SesiHariIni(
        judul: judul,
        keterangan: keterangan,
        bagian: [
          const BagianSesi('Belajar', 'Tanda isim', menyala: true),
          const BagianSesi('Latihan', '2 jenis', menyala: true),
          BagianSesi('Ulang', ulang, menyala: sudahUlang),
          const BagianSesi('Ayat', 'al-Fatihah 7', menyala: true),
        ],
        tombol: tombol,
        gaya: gaya,
        ketuk: () {},
        besok: 'Nakirah dan ma\'rifah',
      ),
      pekan: PekanIni(
        hariIni: rabu,
        belajar: (hari) => !hari.isAfter(rabu),
        libur: (_) => DateTime.friday,
        gantiLibur: (_) {},
      ),
    ),
  );

  Map<String, Widget> sesudahSesiDesain() => {
    'BerandaUlang': sesudahSesi(
      judul: 'Tinggal ulangan',
      keterangan: '8 kata',
      ulang: '8 kata',
      sudahUlang: false,
      tombol: 'Mulai ulangan',
    ),
    'BerandaSelesai': sesudahSesi(
      judul: 'Sesi hari ini selesai',
      ulang: 'Selesai',
      sudahUlang: true,
      tombol: 'Latihan lagi',
    ),
    'BerandaCukup': sesudahSesi(
      judul: 'Cukup untuk hari ini',
      keterangan: '3 putaran',
      ulang: 'Selesai',
      sudahUlang: true,
      tombol: 'Latihan lagi',
      gaya: GayaTombol.garis,
    ),
  };

  Widget selesai() => LayarSelesai(
    surah: isi.surah.first.nama,
    kata: isi.surah.first.kata,
    menyala: sampai(20),
    baru: const {18, 19},
    ulang: [
      (
        nama: 'Tanda ال',
        kata: [(contoh.langkah.first.visual as VisualKata).kata.teks],
      ),
      (nama: 'Tanda tanwin', kata: const ['أَحَدٌ']),
    ],
    besok: true,
    selesai: () {},
    lanjut: () {},
  );

  /// Kemajuan di papan Jalur: kemarin Tahap 1 dan sesi pertama Tahap 2 sudah
  /// selesai, lalu [hariIni] sesi keduanya.
  Future<(Jalur, Kemajuan)> isiPapanJalur({bool hariIni = false}) async {
    final jalur = jalurLengkap(
      ubah: (berkas) => {
        ...berkas,
        'tahap': [
          for (final Json t in (berkas['tahap'] as List).take(5))
            {...t, 'sesi': (t['sesi'] as List).take(5).toList()},
        ],
      },
    );
    var jam = rabu.subtract(const Duration(days: 1));
    final kemajuan = await Kemajuan.buka(null, () => jam);
    for (final s in jalur.sesi.take(6)) {
      await selesaikan(kemajuan, s);
    }
    jam = rabu;
    if (hariIni) await selesaikan(kemajuan, jalur.sesi[6]);
    return (jalur, kemajuan);
  }

  testWidgets('Beranda sama dengan desain', (tester) async {
    await tampilkan(tester, beranda());
    await cocok('Main');
    await tester.tap(find.bySemanticsLabel('Ganti hari libur'));
    await tester.pumpAndSettle();
    await cocok('LiburPilih');
  });

  testWidgets('Beranda sesudah sesi sama dengan desain', (tester) async {
    for (final MapEntry(key: papan, value: layar)
        in sesudahSesiDesain().entries) {
      await tampilkan(tester, layar);
      await tester.pumpAndSettle();
      await cocok(papan);
    }
  });

  testWidgets('hari libur lain dan tanpa hari libur sama dengan desain', (
    tester,
  ) async {
    await tampilkan(tester, beranda(libur: DateTime.sunday));
    await cocok('LiburGanti');
    await tampilkan(tester, beranda(libur: null));
    await cocok('LiburTanpa');
  });

  testWidgets('hari libur diganti dari Beranda', (tester) async {
    final kemajuan = await Kemajuan.buka(null, () => rabu);
    await tampilkan(
      tester,
      LayarUtama(
        isi,
        kemajuan: kemajuan,
        tanda: await DaftarTanda.buka(),
        jam: () => rabu,
      ),
    );
    Future<void> pilih(String hari, String tombol) async {
      final ganti = find.bySemanticsLabel('Ganti hari libur');
      await tester.ensureVisible(ganti);
      await tester.tap(ganti);
      await tester.pumpAndSettle();
      await tester.tap(find.text(hari));
      await tester.pump();
      await tester.tap(find.text(tombol));
      await tester.pumpAndSettle();
    }

    await pilih('Ahad', 'Batal');
    expect(find.textContaining('Jumat hari liburmu'), findsOneWidget);
    await pilih('Ahad', 'Simpan');
    expect(find.textContaining('Ahad hari liburmu'), findsOneWidget);
    expect(find.bySemanticsLabel('Ahd, libur'), findsOneWidget);
    expect(find.bySemanticsLabel('Jum'), findsOneWidget);
    await pilih('Tanpa', 'Simpan');
    expect(find.text('Kamu tidak memakai hari libur.'), findsOneWidget);
    expect((await Kemajuan.buka()).liburPada(rabu), isNull);
  });

  testWidgets('pilihan hari libur muat di layar kecil', (tester) async {
    for (final skala in [1.0, 1.5, 2.0]) {
      await tampilkan(
        tester,
        beranda(),
        ukuran: const Size(320, 568),
        skala: skala,
      );
      final ganti = find.bySemanticsLabel('Ganti hari libur');
      await tester.ensureVisible(ganti);
      await tester.tap(ganti);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tanpa'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Jalur sama dengan desain', (tester) async {
    final (jalur, kemajuan) = await isiPapanJalur();
    await tampilkan(
      tester,
      denganMenu(
        HalamanUtama.jalur,
        LayarJalur(
          jalur,
          kemajuan: kemajuan,
          buka: (_) {},
          latihan: () {},
          sumber: () {},
        ),
      ),
    );
    await cocok('Jalur');
  });

  testWidgets('sesi yang terbuka besok sama dengan desain', (tester) async {
    final (jalur, kemajuan) = await isiPapanJalur(hariIni: true);
    final dibuka = <Sesi>[];
    var latihan = 0;
    Future<void> pasang({
      Size ukuran = const Size(390, 844),
      double skala = 1,
    }) => tampilkan(
      tester,
      denganMenu(
        HalamanUtama.jalur,
        LayarJalur(
          jalur,
          kemajuan: kemajuan,
          buka: dibuka.add,
          latihan: () => latihan++,
          sumber: () {},
        ),
      ),
      ukuran: ukuran,
      skala: skala,
    );
    Future<void> ketuk(String teks) async {
      await tester.ensureVisible(find.text(teks));
      await tester.pumpAndSettle();
      await tester.tap(find.text(teks));
      await tester.pumpAndSettle();
    }

    await pasang();
    await cocok('JalurBesok');
    await ketuk('Nakirah dan ma\'rifah');
    await cocok('JalurBesokKetuk');
    await ketuk('Tutup');
    expect(latihan, 0);
    await ketuk('Nakirah dan ma\'rifah');
    await ketuk('Latihan lagi');
    expect(latihan, 1);
    expect(find.text('Tutup'), findsNothing);
    expect(dibuka, isEmpty);

    // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
    for (final skala in [1.0, 1.5, 2.0]) {
      await pasang(ukuran: const Size(320, 568), skala: skala);
      await ketuk('Nakirah dan ma\'rifah');
      expect(tester.takeException(), isNull);
      await ketuk('Tutup');
    }
  });

  testWidgets('Sesi selesai sama dengan desain', (tester) async {
    await tampilkan(tester, selesai());
    await cocok('Selesai');
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua layar muat di layar kecil dengan huruf besar', (
    tester,
  ) async {
    final (jalur, kemajuan) = await isiPapanJalur();
    for (final layar in [
      beranda(),
      ...sesudahSesiDesain().values,
      selesai(),
      for (final j in [jalur, isi.jalur])
        denganMenu(
          HalamanUtama.jalur,
          LayarJalur(
            j,
            kemajuan: kemajuan,
            buka: (_) {},
            latihan: () {},
            sumber: () {},
          ),
        ),
    ]) {
      for (final skala in [1.0, 1.5, 2.0]) {
        await tampilkan(
          tester,
          layar,
          ukuran: const Size(320, 568),
          skala: skala,
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  group('pelajaran terbuka berurutan', () {
    test('satu sesi baru sehari', () async {
      final jalur = jalurLengkap();
      var jam = DateTime(2026, 12, 23, 9);
      final kemajuan = await Kemajuan.buka(null, () => jam);
      final baris = [for (final t in jalur.tahap) ...t.sesi];
      List<KeadaanSesi> keadaan() => [
        for (final b in baris) jalur.keadaan(b, kemajuan),
      ];

      for (final (i, b) in baris.indexed) {
        final sesi = b.sesi!;
        expect(keadaan().take(i), everyElement(KeadaanSesi.selesai));
        expect(keadaan()[i], KeadaanSesi.sekarang);
        expect(jalur.besok(kemajuan), isNull);
        // Semua pelajaran dan latihan di satu sesi boleh dikerjakan sehari.
        for (final p in sesi.pelajaran) {
          await kemajuan.catatLulus(p.id);
          expect(keadaan()[i], KeadaanSesi.sekarang);
          expect(
            keadaan().skip(i + 1),
            everyElement(KeadaanSesi.terkunci),
            reason: 'latihan ${p.id} belum selesai',
          );
        }
        await kemajuan.catatLatihan(sesi.idLatihan, {});
        expect(keadaan()[i], KeadaanSesi.selesai);
        if (i + 1 == baris.length) break;
        expect(jalur.besok(kemajuan), baris[i + 1]);
        expect(keadaan()[i + 1], KeadaanSesi.besok);
        expect(keadaan().skip(i + 2), everyElement(KeadaanSesi.terkunci));

        // Satu menit sebelum tengah malam masih terkunci, juga setelah latihan.
        jam = DateTime(jam.year, jam.month, jam.day, 23, 59);
        await kemajuan.catatPutaranSelesai();
        expect(keadaan()[i + 1], KeadaanSesi.besok);
        jam = DateTime(jam.year, jam.month, jam.day + 1);
      }
      expect(jalur.tahap.every((t) => t.sudahSelesai(kemajuan)), isTrue);
      expect(jalur.sekarang(kemajuan), jalur.sesi.last);
      expect(jalur.besok(kemajuan), isNull);
    });

    test('versi development membuka semua sesi', () async {
      final jalur = jalurLengkap(bebas: true);
      final kemajuan = await Kemajuan.buka(null, () => rabu);
      final baris = [for (final t in jalur.tahap) ...t.sesi];
      expect(jalur.keadaan(baris.first, kemajuan), KeadaanSesi.sekarang);
      for (final b in baris.skip(1)) {
        expect(jalur.keadaan(b, kemajuan), KeadaanSesi.terbuka);
      }
      // Yang dibuka lebih dulu tidak mengubah sesi hari ini, dan sesi
      // berikutnya tidak menunggu besok.
      await selesaikan(kemajuan, baris.last.sesi!);
      expect(jalur.keadaan(baris.last, kemajuan), KeadaanSesi.selesai);
      await selesaikan(kemajuan, baris.first.sesi!);
      expect(jalur.besok(kemajuan), isNull);
      expect(jalur.keadaan(baris[1], kemajuan), KeadaanSesi.sekarang);
    });

    testWidgets('jalur versi development membuka sesi tahap mana pun', (
      tester,
    ) async {
      expect(isi.jalur.bebas, isFalse);
      final dev = (await tester.runAsync(Pemuat(rootBundle, bebas: true).isi))!
          .jalur;
      final kemajuan = await Kemajuan.buka(null, () => rabu);
      Sesi? dibuka;
      await tampilkan(
        tester,
        Scaffold(
          body: LayarJalur(
            dev,
            kemajuan: kemajuan,
            buka: (s) => dibuka = s,
            latihan: () {},
          ),
        ),
      );
      for (final b in [for (final t in dev.tahap) ...t.sesi]) {
        final judul = find.text(b.judul);
        expect(judul, findsWidgets);
        if (b.sesi == null) continue;
        await tester.ensureVisible(judul.first);
        await tester.tap(judul.first);
        expect(dibuka, b.sesi);
      }
    });

    test('latihan yang menyusul besoknya tidak mengunci', () async {
      final jalur = jalurLengkap();
      var jam = DateTime(2026, 12, 23, 9);
      final kemajuan = await Kemajuan.buka(null, () => jam);
      final [satu, dua, tiga, ...] = jalur.sesi;
      await kemajuan.catatLulus(satu.pelajaran.single.id);
      jam = DateTime(2026, 12, 24, 9);
      expect(jalur.sekarang(kemajuan), satu);
      await kemajuan.catatLatihan(satu.idLatihan, {});
      expect(jalur.besok(kemajuan), isNull);
      expect(jalur.sekarang(kemajuan), dua);
      await selesaikan(kemajuan, dua);
      expect(jalur.besok(kemajuan)?.sesi, tiga);

      // Hari yang terlewat tidak menabung sesi, dan mengulang tidak mengunci.
      jam = DateTime(2027, 1, 4, 9);
      await selesaikan(kemajuan, satu);
      expect(jalur.besok(kemajuan), isNull);
      await selesaikan(kemajuan, tiga);
      expect(jalur.besok(kemajuan), isNotNull);
    });

    test('kemajuan dari versi lama yang sudah melewati sesinya', () async {
      final jalur = jalurLengkap();
      final kemajuan = await Kemajuan.buka();
      final [satu, dua, tiga, ...] = [for (final t in jalur.tahap) ...t.sesi];
      await kemajuan.catatLulus(satu.sesi!.pelajaran.single.id);
      await kemajuan.catatLulus(dua.sesi!.pelajaran.single.id);
      expect(jalur.keadaan(satu, kemajuan), KeadaanSesi.sekarang);
      expect(jalur.keadaan(dua, kemajuan), KeadaanSesi.terbuka);
      expect(jalur.keadaan(tiga, kemajuan), KeadaanSesi.terkunci);
      // Yang sudah dimulai boleh diselesaikan di hari yang sama.
      await kemajuan.catatLatihan(satu.sesi!.idLatihan, {});
      expect(jalur.keadaan(dua, kemajuan), KeadaanSesi.sekarang);
      expect(jalur.besok(kemajuan), isNull);
    });

    test('sesi yang berkasnya belum lengkap dilewati', () async {
      final jalur = jalurLengkap(tanpa: {'1.2', '2.3'});
      var jam = rabu;
      final kemajuan = await Kemajuan.buka(null, () => jam);
      expect(jalur.sesi.any((s) => s.pelajaran.first.id == '2.2'), isFalse);
      await selesaikan(kemajuan, jalur.sesi.first);
      jam = jam.add(const Duration(days: 1));
      final tahap = jalur.tahap.first;
      expect(
        [for (final s in tahap.sesi.take(4)) jalur.keadaan(s, kemajuan)],
        [
          KeadaanSesi.selesai,
          KeadaanSesi.belumAda,
          KeadaanSesi.sekarang,
          KeadaanSesi.terkunci,
        ],
      );
      expect(tahap.sudahSelesai(kemajuan), isFalse);
    });

    testWidgets('yang terkunci tidak bisa dibuka', (tester) async {
      final jalur = jalurLengkap();
      var jam = rabu;
      final kemajuan = await Kemajuan.buka(null, () => jam);
      await selesaikan(kemajuan, jalur.sesi.first);
      jam = jam.add(const Duration(days: 1));
      final dibuka = <String>[];
      await tampilkan(
        tester,
        Scaffold(
          body: LayarJalur(
            jalur,
            kemajuan: kemajuan,
            buka: (s) => dibuka.add(s.pelajaran.first.id),
            latihan: () {},
          ),
        ),
      );
      for (final baris in jalur.tahap.first.sesi) {
        await tester.ensureVisible(find.text(baris.judul));
        await tester.tap(find.text(baris.judul));
      }
      expect(dibuka, ['1.1', '1.2']);
    });
  });

  group('kata yang menyala', () {
    test('mengikuti pelajaran yang lulus', () async {
      final surah = isi.surah.first;
      final kemajuan = await Kemajuan.buka();
      expect((surah.nama, surah.kata.length), ('al-Fatihah', 29));
      expect(surah.menyala(kemajuan), isEmpty);
      await kemajuan.catatLulus('2.2');
      // Kata yang berawalan ال dan artinya belum diajarkan: ٱلدِّينِ sampai ٱلضَّآلِّينَ.
      expect(surah.menyala(kemajuan), {12, 18, 19, 25, 28});
      expect(surah.dari(hanyaSesi(isi, '2.2').jalur.sesi.single), {
        12,
        18,
        19,
        25,
        28,
      });
    });

    test('surah berikutnya muncul setelah semuanya menyala', () async {
      SurahMenyala surah(String nama, String kata, String pelajaran) =>
          SurahMenyala(
            nama: nama,
            ayat: [
              AyatMenyala(
                surah: nama,
                nomor: 1,
                kata: [
                  KataMenyala(
                    kata,
                    isi: '',
                    dari: (id: pelajaran, judul: '', tahap: 1, namaTahap: ''),
                  ),
                ],
                arti: '',
              ),
            ],
          );
      final dua = [surah('a', 'ا', '1.1'), surah('b', 'ب', '1.2')];
      final kemajuan = await Kemajuan.buka();
      expect(dua.sekarang(kemajuan).nama, 'a');
      await kemajuan.catatLulus('1.1');
      expect(dua.sekarang(kemajuan).nama, 'b');
      await kemajuan.catatLulus('1.2');
      expect(dua.sekarang(kemajuan).nama, 'b');
    });
  });

  testWidgets('pekan ini menandai hari belajar, hari ini, dan hari libur', (
    tester,
  ) async {
    // Pekannya melewati pergantian tahun: 28 Desember sampai 3 Januari.
    final kemajuan = await Kemajuan.buka(
      null,
      () => DateTime(2026, 12, 31, 23, 30),
    );
    await kemajuan.catatLulus('2.2');
    await tampilkan(
      tester,
      Scaffold(
        body: PekanIni(
          hariIni: DateTime(2027, 1, 2),
          belajar: kemajuan.belajarPada,
          libur: kemajuan.liburPada,
          gantiLibur: kemajuan.gantiLibur,
        ),
      ),
    );
    for (final nama in [
      'Sen',
      'Kam, sudah belajar',
      'Jum, libur',
      'Sab, hari ini',
      'Ahd',
    ]) {
      expect(find.bySemanticsLabel(nama), findsOneWidget, reason: nama);
    }
  });

  testWidgets('menu hanya berisi halaman yang sudah ada', (tester) async {
    await tampilkan(
      tester,
      LayarUtama(
        isi,
        kemajuan: await Kemajuan.buka(),
        tanda: await DaftarTanda.buka(),
        jam: () => rabu,
      ),
    );
    expect(tester.widget<MenuUtama>(find.byType(MenuUtama)).halaman, [
      HalamanUtama.beranda,
      HalamanUtama.jalur,
      HalamanUtama.latihan,
    ]);
    await tester.tap(find.text('Jalur'));
    await tester.pump();
    expect(find.byType(LayarJalur), findsOneWidget);
    // Tombol kembali menuju Beranda dulu, tidak langsung menutup aplikasi.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(LayarBeranda), findsOneWidget);
  });
}

class _LatihanKosong extends Latihan {
  const _LatihanKosong();

  @override
  List<String> get idSoal => const [];

  @override
  String kataSoal(int soal) => '';

  @override
  Widget tampilkan(int soal, Giliran giliran) => const SizedBox();
}

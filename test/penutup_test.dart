import 'package:belajar_nahwu_sharaf/data/jalur.dart';
import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/sesi.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/layar/beranda.dart';
import 'package:belajar_nahwu_sharaf/layar/jalur.dart';
import 'package:belajar_nahwu_sharaf/layar/sesi.dart';
import 'package:belajar_nahwu_sharaf/layar/tahap_selesai.dart';
import 'package:belajar_nahwu_sharaf/main.dart';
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
  late Map<int, Penutup> penutup;
  late Pelajaran contoh;

  setUpAll(() async {
    await muatHuruf();
    final pemuat = Pemuat(rootBundle);
    isi = await pemuat.isi();
    penutup = await pemuat.penutup();
    contoh = await pemuat.pelajaran('2.2');
    berkasJalur = bacaJson('data/materi/jalur.json');
  });
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  /// Jalur yang semua berkas pelajarannya ada, kecuali [tanpa].
  Jalur jalur({Set<String> tanpa = const {}, Map<int, Penutup>? penutupLain}) =>
      Jalur.baca(
        berkasJalur,
        {
          for (final t in berkasJalur['tahap'])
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
                    const [],
                  ),
        },
        judul: judulKurikulum(),
        penutup: penutupLain ?? penutup,
      );

  Penutup baca(String berkas) {
    final json = bacaJson(berkas);
    return Penutup.baca(json, bacaLatihan(json, materiUji()));
  }

  Future<void> atur(
    WidgetTester tester, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> tampilkanHasil(
    WidgetTester tester,
    Penutup penutup, {
    int? lanjut = 2,
  }) => tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: temaAplikasi,
      home: LayarTahapSelesai(penutup, lanjut: lanjut, selesai: () {}),
    ),
  );

  testWidgets('hasilnya sama dengan desain', (tester) async {
    await atur(tester);
    await tampilkanHasil(tester, baca('test/data/latihan/penutup-desain.json'));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('golden/PenutupLulus.png'),
    );
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('hasil semua penutup muat di layar kecil', (tester) async {
    for (final p in penutup.values) {
      for (final skala in [1.0, 1.5, 2.0]) {
        await atur(tester, ukuran: const Size(320, 568), skala: skala);
        await tampilkanHasil(tester, p, lanjut: null);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('Selesai'));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.text('Selesai')).bottom,
          lessThanOrEqualTo(568),
        );
      }
    }
  });

  testWidgets('dari Beranda sampai tahap berikutnya terbuka', (tester) async {
    await atur(tester);
    final j = jalur();
    final tahap = j.tahap.first;
    final ujian = tahap.sesi.last;
    final sesudah = j.tahap[1].sesi.first;
    var jam = DateTime(2026, 12, 22, 9);
    final kemajuan = await Kemajuan.buka(null, () => jam);
    for (final s in tahap.sesi.take(tahap.sesi.length - 1)) {
      expect(j.keadaan(ujian, kemajuan), KeadaanSesi.terkunci);
      await kemajuan.catatLulus(s.sesi!.pelajaran.single.id);
    }
    // Penutupnya punya hari sendiri.
    expect(j.keadaan(ujian, kemajuan), KeadaanSesi.besok);
    jam = DateTime(2026, 12, 23, 9);
    expect(j.keadaan(ujian, kemajuan), KeadaanSesi.sekarang);
    expect(j.keadaan(sesudah, kemajuan), KeadaanSesi.terkunci);

    await tester.pumpWidget(
      BelajarApp(
        (
          materi: isi.materi,
          jalur: j,
          surah: isi.surah,
          sumber: isi.sumber,
          ulang: isi.ulang,
          latihan: isi.latihan,
          putaran: isi.putaran,
        ),
        kemajuan,
        await DaftarTanda.buka(),
        jam: () => jam,
      ),
    );
    expect(find.text('al-Fatihah ayat 1–3'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/beranda_penutup.png'),
    );
    Future<void> ketuk(String teks) async {
      await tester.ensureVisible(find.text(teks));
      await tester.tap(find.text(teks));
      await tester.pumpAndSettle();
    }

    // Tampil juga sebagai baris terakhir tahapnya di jalur.
    await ketuk('Jalur');
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/jalur_penutup.png'),
    );
    await ketuk('Penutup: al-Fatihah ayat 1–3');

    // Ditinggal di tengah jalan: belum tercatat.
    await ketuk('dengan nama Allah');
    await ketuk('Tandai');
    await ketuk('Penjelasannya');
    await tester.tap(find.widgetWithText(Tombol, 'Tandai'));
    await tester.pumpAndSettle();
    final tanda = (await DaftarTanda.buka()).semua.single;
    expect((tanda.id, tanda.asal), ('tahap-1/tutup-1', 'Penutup Tahap 1'));
    await ketuk('Lanjut');
    await tester.tap(find.bySemanticsLabel('Keluar dari latihan'));
    await tester.pumpAndSettle();
    expect(find.byType(LayarJalur), findsOneWidget);
    expect(j.keadaan(ujian, kemajuan), KeadaanSesi.sekarang);
    await ketuk('Beranda');
    await ketuk('Mulai sesi');

    await ketuk('bagi Allah');
    await ketuk('Lanjut');
    for (final arti in [
      'Maha Pemurah',
      'Maha Penyayang',
      'segala puji',
      'bagi Allah',
      'Tuhan semesta alam',
      'Maha Penyayang',
    ]) {
      await ketuk(arti);
      expect(find.text('Belum tepat'), findsNothing, reason: arti);
      await ketuk('Lanjut');
    }
    expect(kemajuan.pelajaran('tahap-1').latihan, isNull);
    await ketuk('dengan nama Allah');
    await ketuk('Lihat hasilnya');

    expect(find.byType(LayarTahapSelesai), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/tahap_selesai.png'),
    );
    expect(kemajuan.pelajaran('tahap-1').keliru, {'tutup-1'});
    expect(tahap.sudahSelesai(kemajuan), isTrue);
    await ketuk('Buka Tahap 2');
    expect(find.byType(LayarSesi), findsNothing);
    expect(find.byType(LayarBeranda), findsNothing);
    expect(j.keadaan(sesudah, kemajuan), KeadaanSesi.besok);
    expect(find.text(sesudah.judul), findsOneWidget);
    expect(find.text('Terbuka besok'), findsOneWidget);
    jam = DateTime(2026, 12, 24, 9);
    expect(j.keadaan(sesudah, kemajuan), KeadaanSesi.sekarang);
    // Mengulang penutupnya tidak mengunci hari itu.
    await kemajuan.catatLatihan('tahap-1', {});
    expect(j.keadaan(sesudah, kemajuan), KeadaanSesi.sekarang);
  });

  test(
    'penutup Tahap 1 terbuka setelah semua pelajaran di berkasnya',
    () async {
      var jam = DateTime(2026, 12, 1);
      final kemajuan = await Kemajuan.buka(null, () => jam);
      final [...pelajaran, ujian] = isi.jalur.tahap.first.sesi;
      expect(pelajaran, hasLength(10));
      for (final s in pelajaran) {
        expect(isi.jalur.keadaan(ujian, kemajuan), KeadaanSesi.terkunci);
        expect(isi.jalur.keadaan(s, kemajuan), KeadaanSesi.sekarang);
        final id = s.sesi!.pelajaran.single.id;
        await kemajuan.catatLulus(id);
        await kemajuan.catatLatihan(id, const {});
        jam = jam.add(const Duration(days: 1));
      }
      expect(isi.jalur.keadaan(ujian, kemajuan), KeadaanSesi.sekarang);
    },
  );

  test('belum terbuka selama pelajaran tahapnya belum lengkap', () async {
    var jam = DateTime(2026, 12, 1);
    final kemajuan = await Kemajuan.buka(null, () => jam);
    final j = jalur(tanpa: {'1.7'});
    expect(j.keadaan(j.tahap.first.sesi.last, kemajuan), KeadaanSesi.belumAda);
    for (final s in j.tahap.first.sesi) {
      if (s.sesi case final sesi?) {
        await kemajuan.catatLulus(sesi.pelajaran.single.id);
      }
    }
    jam = jam.add(const Duration(days: 1));
    // Tidak menghalangi tahap sesudahnya.
    expect(j.keadaan(j.tahap[1].sesi.first, kemajuan), KeadaanSesi.sekarang);
  });

  test('tahap lain cukup ditambah lewat berkas', () {
    final json = bacaJson('test/data/latihan/buru-isim-desain.json');
    final lain = Penutup.baca({
      ...json,
      'tahap': 2,
      'judul': "al-'Ashr",
      'hasil': {
        'isi': 'Bagian kuning isim yang kamu temukan.',
        'ayat': [
          for (final Json a in json['latihan'][0]['soal'][0]['ayat'])
            {...a, 'tandai': <int>[], 'arti': ''},
        ],
      },
    }, bacaLatihan({...json, 'tahap': 2}, materiUji()));
    final j = jalur(penutupLain: {1: penutup[1]!, 2: lain});
    expect(j.tahap[1].sesi.last.judul, "Penutup: al-'Ashr");
    expect(j.tahap[1].sesi.last.sesi, lain);
    expect(j.tahap[2].sesi.any((s) => s.sesi is Penutup), isFalse);
    expect((j.sesudah(1), j.sesudah(j.tahap.last.nomor)), (2, null));
  });
}

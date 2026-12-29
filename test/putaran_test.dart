import 'dart:convert';

import 'package:belajar_nahwu_sharaf/data/jadwal_ulang.dart';
import 'package:belajar_nahwu_sharaf/data/kemajuan.dart';
import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/data/tanda.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/cari_arti.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/latihan/pasang_arti.dart';
import 'package:belajar_nahwu_sharaf/latihan/putaran.dart';
import 'package:belajar_nahwu_sharaf/latihan/soal_beruntun.dart';
import 'package:belajar_nahwu_sharaf/latihan/ulang.dart';
import 'package:belajar_nahwu_sharaf/layar/beranda.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:belajar_nahwu_sharaf/layar/putaran.dart';
import 'package:belajar_nahwu_sharaf/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';
import 'tanda_uji.dart';

void main() {
  setUpAll(muatHuruf);
  setUp(siapkanTanda);

  late DateTime jam;
  setUp(() => jam = DateTime(2026, 12, 23, 9));
  Future<Kemajuan> buka() => Kemajuan.buka(null, () => jam);
  void besok() => jam = jam.add(const Duration(days: 1));

  Future<void> pasang(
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
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: layar,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> cocok(String papan) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('golden/$papan.png'),
  );

  Future<void> ketuk(WidgetTester tester, Finder apa) async {
    await tester.ensureVisible(apa);
    await tester.pumpAndSettle();
    await tester.tap(apa);
    await tester.pumpAndSettle();
  }

  group('sama dengan desain', () {
    Widget hasil() => LayarPutaranSelesai(
      benar: 9,
      jumlah: 10,
      ulang: const [
        (nama: 'Tuhan semesta alam', kata: ['رَبِّ ٱلْعَٰلَمِينَ']),
      ],
      lagi: () {},
      cukup: () {},
    );
    Widget semua() => LayarPutaranSelesai(
      benar: 10,
      jumlah: 10,
      ulang: const [],
      lagi: () {},
      cukup: () {},
    );
    Widget cukup() => LayarPutaranCukup(
      putaran: 3,
      benar: 9,
      jumlah: 10,
      pelajaran: 'Nakirah dan ma\'rifah',
      ulangan: '4 soal',
      lagi: () {},
      cukup: () {},
    );

    testWidgets('hasil', (tester) async {
      await pasang(tester, hasil());
      await cocok('PutaranHasil');
      await pasang(tester, semua());
      await cocok('PutaranSemua');
      await pasang(tester, cukup());
      await cocok('PutaranCukup');
    });

    // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
    testWidgets('hasil muat di layar kecil', (tester) async {
      for (final skala in [1.0, 1.5, 2.0]) {
        for (final layar in [hasil(), semua(), cukup()]) {
          await pasang(
            tester,
            layar,
            ukuran: const Size(320, 568),
            skala: skala,
          );
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('soal', (tester) async {
      Future<SoalLatihan> soal(String berkas, String id, String materi) async {
        final latihan = await tester.runAsync(
          () async =>
              bacaLatihan(bacaJson(berkas), await Pemuat(rootBundle).materi),
        );
        return soalLatihan(
          'uji',
          latihan!,
          materi: materi,
        ).firstWhere((s) => s.id == idUlangSoal('uji', id));
      }

      const desain = 'test/data/latihan';
      final arti = await soal(
        '$desain/penutup-desain.json',
        'tutup-4',
        'Frasa, gabungan dua kata',
      );
      final tanda = await soal(
        'data/pelajaran/2.3.json',
        'ketuk-1',
        'Tanda isim',
      );
      final buru = await soal(
        '$desain/buru-isim-desain.json',
        'buru-1',
        'Tanda isim',
      );
      SoalLatihan lain(int i) =>
          SoalLatihan('lain-$i', _LatihanUji(['lain-$i']), 0);

      Future<void> mulai(SoalLatihan yang, {required int ke}) async {
        await pasang(
          tester,
          LayarLatihan(
            [
              LatihanPutaran([
                for (var i = 0; i < 10; i++) i == ke ? yang : lain(i),
              ]),
            ],
            putaran: true,
            teksAkhir: 'Lihat hasilnya',
            tandai: penandaUji,
            keluar: () {},
            selesai: (_) {},
          ),
        );
        for (var i = 0; i < ke; i++) {
          await ketuk(tester, find.text('benar'));
        }
      }

      await mulai(arti, ke: 0);
      await cocok('PutaranArti');
      await ketuk(tester, find.text('Tuhan kami'));
      await cocok('PutaranArtiSalah');
      await ketuk(tester, find.text('Lanjut'));
      for (var i = 1; i < 10; i++) {
        await ketuk(tester, find.text('benar'));
      }
      await cocok('PutaranAkhir');
      await ketuk(tester, find.text('Tuhan semesta alam'));
      expect(
        tester.widget<Tombol>(find.byType(Tombol).last).gaya,
        GayaTombol.maju,
      );
      expect(find.text('Lihat hasilnya'), findsOneWidget);

      await mulai(tanda, ke: 3);
      await cocok('PutaranKetuk');
      await mulai(buru, ke: 6);
      await cocok('PutaranBuru');
    });
  });

  group('susunan', () {
    // Dua puluh soal setiap materi, dari dua jenis.
    BahanPutaran bahan(List<String> id, {List<Latihan>? latihan}) =>
        BahanPutaran(const [], {
          for (final i in id)
            i:
                latihan ??
                [
                  _LatihanUji([for (var n = 0; n < 10; n++) 'a$n']),
                  _LatihanLain([for (var n = 0; n < 10; n++) 'b$n']),
                ],
        });
    Map<String, int> asal(List<SoalLatihan> soal) {
      final hasil = <String, int>{};
      for (final s in soal) {
        hasil.update(
          s.id.split(':').last.split('/').first,
          (n) => n + 1,
          ifAbsent: () => 1,
        );
      }
      return hasil;
    }

    test('kosong sebelum ada yang dipelajari', () async {
      expect(bahan(['1.1']).susun(await buka()), isEmpty);
    });

    test('hanya materi yang sudah dipelajari', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.1');
      final soal = bahan(['1.1', '1.2']).susun(kemajuan);
      expect(asal(soal), {'1.1': 10});
      expect(soal.map((s) => s.id).toSet(), hasLength(10));
    });

    test('5 materi hari ini, 3 sebelumnya, dan 2 pernah keliru', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.1');
      await kemajuan.catatLulus('1.2');
      // Ketiganya sudah muncul, jadi hanya terpilih karena pernah keliru.
      for (final id in ['a0', 'a1', 'b0']) {
        await kemajuan.catatJawabanPutaran(
          idUlangSoal('1.1', id),
          benar: false,
        );
      }
      besok();
      await kemajuan.catatLulus('1.3');
      final soal = bahan(['1.1', '1.2', '1.3']).susun(kemajuan);
      expect(soal, hasLength(10));
      expect(asal(soal)['1.3'], 5);
      expect(soal.where((s) => kemajuan.pernahKeliru(s.id)), hasLength(2));
    });

    test('bagian yang kurang saling mengisi', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.1');
      besok();
      // Tanpa materi baru hari ini, semuanya dari materi sebelumnya.
      expect(asal(bahan(['1.1']).susun(kemajuan)), {'1.1': 10});
      // Materi hari ini hanya punya dua soal.
      await kemajuan.catatLulus('1.2');
      final sedikit = BahanPutaran(const [], {
        '1.1': [
          _LatihanUji([for (var n = 0; n < 10; n++) 'a$n']),
          _LatihanLain([for (var n = 0; n < 10; n++) 'b$n']),
        ],
        '1.2': const [
          _LatihanUji(['a0']),
          _LatihanLain(['b0']),
        ],
      });
      expect(asal(sedikit.susun(kemajuan)), {'1.1': 8, '1.2': 2});
    });

    test('soal yang sedikit tidak diulang di putaran yang sama', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.1');
      final soal = bahan(
        ['1.1'],
        latihan: const [
          _LatihanUji(['a', 'b', 'c']),
        ],
      ).susun(kemajuan);
      expect(soal.map((s) => kemajuanId(s)).toSet(), {'a', 'b', 'c'});
      expect(soal, hasLength(3));
    });

    test('yang belum muncul dulu, lalu yang paling lama', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.1');
      final b = bahan(['1.1']);
      final muncul = <String>[];
      for (var putaran = 0; putaran < 6; putaran++) {
        final soal = b.susun(kemajuan);
        // Susunannya tetap selama kemajuannya sama.
        expect(
          b.susun(kemajuan).map((s) => s.id),
          soal.map((s) => s.id).toList(),
        );
        for (final s in soal) {
          jam = jam.add(const Duration(minutes: 1));
          muncul.add(s.id);
          await kemajuan.catatJawabanPutaran(s.id, benar: true);
        }
        await kemajuan.catatPutaranSelesai();
      }
      // Setiap dua putaran, kedua puluh soalnya muncul tepat sekali.
      for (var i = 0; i < 60; i += 20) {
        expect(muncul.skip(i).take(20).toSet(), hasLength(20));
      }
    });

    test('paling banyak dua soal sejenis berturut-turut', () async {
      final kemajuan = await buka();
      await kemajuan.catatLulus('1.1');
      final b = bahan(
        ['1.1'],
        latihan: [
          _LatihanUji([for (var n = 0; n < 40; n++) 'a$n']),
          _LatihanLain([for (var n = 0; n < 4; n++) 'b$n']),
        ],
      );
      for (var putaran = 0; putaran < 10; putaran++) {
        final soal = b.susun(kemajuan);
        expect(soal, hasLength(10));
        for (var i = 2; i < soal.length; i++) {
          expect({
            for (final s in soal.sublist(i - 2, i + 1)) s.jenis,
          }, hasLength(2));
        }
        for (final s in soal) {
          jam = jam.add(const Duration(minutes: 1));
          await kemajuan.catatJawabanPutaran(s.id, benar: true);
        }
        await kemajuan.catatPutaranSelesai();
      }
    });

    test('dengan isi aplikasi yang sebenarnya', () async {
      final isi = await Pemuat(rootBundle).isi();
      final kemajuan = await buka();
      final dipelajari = <String>{};
      for (final sesi in isi.jalur.sesi) {
        for (final p in sesi.pelajaran) {
          await kemajuan.catatLulus(p.id);
          dipelajari.add(p.id);
        }
        await kemajuan.catatLatihan(sesi.idLatihan, {});
        dipelajari.add(sesi.idLatihan);
        final soal = isi.putaran.susun(kemajuan);
        expect(soal, hasLength(BahanPutaran.jumlah));
        // Nama materinya tidak menyebut jawaban soal 2.2 dan 2.3.
        for (final s in soal) {
          expect(s.materi, isIn([for (final x in isi.jalur.sesi) x.materi]));
          expect(s.materi, isNot(contains('tanwin')));
        }
        // Di 1.1 baru ada satu soal yang jenisnya lain, jadi belum bisa
        // diselingi.
        final awal = sesi == isi.jalur.sesi.first;
        for (var i = 2; !awal && i < soal.length; i++) {
          expect(
            {for (final s in soal.sublist(i - 2, i + 1)) s.jenis}.length,
            greaterThan(1),
          );
        }
        expect(dipelajari, containsAll(asal(soal).keys));
        besok();
      }
      expect(isi.putaran.susun(kemajuan), hasLength(BahanPutaran.jumlah));
      // Bank soalnya ikut terbaca.
      expect(
        isi.putaran.susun(kemajuan).any((s) => s.id.contains('/bank-')),
        isTrue,
      );
    });
  });

  test('bank soal dibaca dari folder data', () async {
    final Json arti = bacaJson('data/penutup/tahap-1.json')['latihan'][0];
    final isi = await Pemuat(
      _Bundel({
        'data/bank/1.1.json': {
          'format': 1,
          'id': '1.1',
          'latihan': [
            {
              ...arti,
              'soal': [
                for (final Json s in arti['soal'])
                  {...s, 'id': 'bank-${s['id']}'},
              ],
            },
          ],
        },
      }),
    ).isi();
    final kemajuan = await buka();
    expect(isi.putaran.susun(kemajuan), isEmpty);
    await kemajuan.catatLulus('1.1');
    final bank = isi.putaran
        .susun(kemajuan)
        .where((s) => s.id.startsWith(idUlangSoal('1.1', 'bank-')));
    expect(bank, isNotEmpty);
    // Yang keliru bisa muncul di ulangan.
    await kemajuan.catatJawabanPutaran(bank.first.id, benar: false);
    besok();
    expect(isi.ulang.jadwal(kemajuan).jatuhTempo, contains(bank.first.id));
  });

  group('di aplikasi', () {
    late Isi isi;
    late Kemajuan kemajuan;

    Future<void> bukaAplikasi(WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      kemajuan = await buka();
      await tester.pumpWidget(
        BelajarApp(
          isi,
          kemajuan,
          await DaftarTanda.buka(),
          jam: () => jam,
          key: UniqueKey(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tombol(WidgetTester tester, String teks) =>
        ketuk(tester, find.widgetWithText(Tombol, teks).last);

    /// Menyelesaikan [jumlah] sesi pertama, satu sesi sehari. Yang terakhir hari
    /// ini.
    Future<void> selesaikan(WidgetTester tester, int jumlah) async {
      isi = (await tester.runAsync(Pemuat(rootBundle).isi))!;
      final kemajuan = await buka();
      for (final (i, sesi) in isi.jalur.sesi.take(jumlah).indexed) {
        if (i > 0) besok();
        for (final p in sesi.pelajaran) {
          await kemajuan.catatLulus(p.id);
        }
        await kemajuan.catatLatihan(sesi.idLatihan, {});
      }
    }

    /// Menjawab soal yang sedang tampil. Jenisnya hanya yang ada di Tahap 1.
    Future<void> jawab(WidgetTester tester, {bool benar = true}) async {
      jam = jam.add(const Duration(seconds: 20));
      if (find.byType(SoalBeruntun).evaluate().isNotEmpty) {
        final soal = tester.widget<SoalBeruntun>(find.byType(SoalBeruntun));
        await ketuk(
          tester,
          find
              .byType(KartuPilihan)
              .at((soal.kunci + (benar ? 0 : 1)) % soal.pilihan.length),
        );
      } else if (find.byType(SoalCari).evaluate().isNotEmpty) {
        final soal = tester.widget<SoalCari>(find.byType(SoalCari));
        final ubin = find.byType(UbinKata);
        final jumlah = ubin.evaluate().length;
        await ketuk(tester, ubin.at((soal.kunci + (benar ? 0 : 1)) % jumlah));
      } else {
        while (find.text('Semua terpasang').evaluate().isEmpty) {
          await tombol(tester, 'Saya belum yakin');
        }
      }
      await ketuk(tester, find.byType(Tombol).last);
    }

    /// Langsung dari Jalur, tanpa mengerjakan ulangannya dulu.
    Future<void> bukaPutaran(WidgetTester tester) async {
      await ketuk(tester, find.text('Jalur'));
      await ketuk(tester, find.text(isi.jalur.besok(kemajuan)!.judul));
      await tombol(tester, 'Latihan lagi');
    }

    Future<void> satuPutaran(WidgetTester tester) async {
      while (find.byType(LayarLatihan).evaluate().isNotEmpty) {
        await jawab(tester);
      }
    }

    testWidgets('sesudah sesi, ulangan, lalu tiga putaran', (tester) async {
      await selesaikan(tester, 3);
      await bukaAplikasi(tester);
      expect(find.text('Tinggal ulangan'), findsOneWidget);
      expect(find.text('Terbuka besok'), findsOneWidget);
      final jadwal = isi.ulang.jadwal(kemajuan);
      for (final id in jadwal.jatuhTempo) {
        await kemajuan.catatUlang(jadwal, id, benar: true);
      }
      await kemajuan.catatUlanganSelesai();
      await tester.pumpAndSettle();
      expect(find.text('Sesi hari ini selesai'), findsOneWidget);
      // Tidak ada sesi baru lagi, jadi yang ditawarkan latihan.
      await ketuk(tester, find.text('Ulang'));
      expect(find.text('Lanjut belajar'), findsNothing);
      await tombol(tester, 'Latihan lagi');

      for (var putaran = 1; putaran <= 4; putaran++) {
        expect(find.byType(LayarPutaran), findsOneWidget);
        await satuPutaran(tester);
        expect(kemajuan.putaranHariIni, putaran);
        if (putaran < 3) {
          expect(find.byType(LayarPutaranSelesai), findsOneWidget);
        } else {
          expect(
            find.textContaining('$putaran putaran selesai,'),
            findsOneWidget,
          );
          expect(find.text(isi.jalur.besok(kemajuan)!.judul), findsOneWidget);
        }
        await tombol(
          tester,
          putaran < 4 ? 'Satu putaran lagi' : 'Cukup untuk hari ini',
        );
      }
      expect(find.byType(LayarBeranda), findsOneWidget);
      expect(find.text('Cukup untuk hari ini'), findsOneWidget);
      expect(find.text('4 putaran'), findsOneWidget);

      // Besoknya mulai lagi dari sesi berikutnya.
      besok();
      await bukaAplikasi(tester);
      expect(find.text('Mulai sesi'), findsOneWidget);
      expect(find.text('Terbuka besok'), findsNothing);
    });

    testWidgets('yang keliru muncul lagi di akhir dan besok', (tester) async {
      await selesaikan(tester, 3);
      await bukaAplikasi(tester);
      await bukaPutaran(tester);
      final semua = <String>{};
      String? keliru;
      final LatihanPutaran(:soal) =
          tester.widget<LayarLatihan>(find.byType(LayarLatihan)).latihan.single
              as LatihanPutaran;
      while (find.byType(LayarLatihan).evaluate().isNotEmpty) {
        final pilihan = find.byType(SoalBeruntun).evaluate().isNotEmpty;
        final selesai = tester
            .widget<KepalaLatihan>(find.byType(KepalaLatihan))
            .maju;
        if (keliru == null && pilihan) {
          keliru = soal[selesai].id;
          await jawab(tester, benar: false);
          continue;
        }
        if (selesai == soal.length - 1 && keliru != null) {
          expect(find.text('Coba sekali lagi'), findsOneWidget);
        }
        semua.add('$selesai');
        await jawab(tester);
      }
      expect(keliru, isNotNull);
      final pasangan = soal.where((s) => s.latihan is LatihanPasangArti).length;
      expect(
        find.textContaining(
          '${soal.length - 1 - pasangan} dari ${soal.length} soal',
        ),
        findsOneWidget,
      );
      expect(find.text('Diulang besok'), findsOneWidget);
      expect(isi.ulang.jadwal(kemajuan).berikutnya[1], contains(keliru));
      expect(
        kemajuan.pelajaran(isi.jalur.sesi.first.idLatihan).keliru,
        isEmpty,
      );
    });

    testWidgets('kata yang keliru dicari diulang besok', (tester) async {
      await selesaikan(tester, 3);
      kemajuan = await buka();
      final cari = isi.putaran
          .susun(kemajuan)
          .firstWhere((s) => s.latihan is LatihanCariArti);
      await kemajuan.catatJawabanPutaran(cari.id, benar: false);
      besok();
      await bukaAplikasi(tester);
      await ketuk(tester, find.text('Ulang'));
      var ketemu = false;
      while (find.byType(LayarLatihan).evaluate().isNotEmpty) {
        ketemu |= find.byType(SoalCari).evaluate().isNotEmpty;
        await jawab(tester);
      }
      expect(ketemu, isTrue);
    });

    testWidgets('ditinggal di tengah jalan tidak dihitung', (tester) async {
      await selesaikan(tester, 3);
      await bukaAplikasi(tester);
      await bukaPutaran(tester);
      final LatihanPutaran(:soal) =
          tester.widget<LayarLatihan>(find.byType(LayarLatihan)).latihan.single
              as LatihanPutaran;
      await jawab(tester);
      await ketuk(tester, find.bySemanticsLabel('Keluar dari latihan'));
      expect(find.byType(LayarBeranda), findsOneWidget);
      expect(kemajuan.putaranHariIni, 0);
      expect(kemajuan.terakhirMuncul(soal.first.id), isNotNull);
      expect(kemajuan.terakhirMuncul(soal.last.id), isNull);
    });
  });
}

/// Id [soal] di berkasnya.
String kemajuanId(SoalLatihan soal) => soal.latihan.idSoal[soal.nomor];

/// Isi aplikasi ditambah [_tambahan].
class _Bundel extends CachingAssetBundle {
  _Bundel(this._tambahan);

  final Map<String, Json> _tambahan;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      final daftar = await AssetManifest.loadFromAssetBundle(rootBundle);
      return const StandardMessageCodec().encodeMessage({
        for (final nama in {...daftar.listAssets(), ..._tambahan.keys})
          nama: [
            {'asset': nama},
          ],
      })!;
    }
    final json = _tambahan[key];
    return json == null
        ? rootBundle.load(key)
        : ByteData.sublistView(utf8.encode(jsonEncode(json)));
  }
}

/// Jenis latihan paling sederhana: satu tombol.
class _LatihanUji extends Latihan {
  const _LatihanUji(this.idSoal);

  @override
  final List<String> idSoal;

  @override
  String kataSoal(int soal) => idSoal[soal];

  @override
  Widget tampilkan(int soal, Giliran giliran) => TextButton(
    onPressed: () {
      giliran.jawab(benar: true);
      giliran.lanjut();
    },
    child: const Text('benar'),
  );
}

class _LatihanLain extends _LatihanUji {
  const _LatihanLain(super.idSoal);
}

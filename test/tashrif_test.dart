import 'dart:convert';
import 'dart:io';

import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_latihan.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/latihan/latihan.dart';
import 'package:belajar_nahwu_sharaf/latihan/tashrif.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'muat_huruf.dart';
import 'tanda_uji.dart';

const _desain = 'test/data/latihan/tashrif-desain.json';

Json _berkas() => jsonDecode(File(_desain).readAsStringSync());

void main() {
  setUpAll(muatHuruf);
  setUp(siapkanTanda);

  final pemuat = Pemuat(rootBundle);

  Future<List<Latihan>> baca(WidgetTester tester) async => (await tester
      .runAsync(() async => bacaLatihan(_berkas(), await pemuat.materi)))!;

  Future<void> pasang(
    WidgetTester tester,
    List<Latihan> latihan, {
    Size ukuran = const Size(390, 844),
    double skala = 1,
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
          materi: 'Memilah setiap kata',
          key: UniqueKey(),
          keluar: () {},
          selesai: selesai ?? (_) {},
          tandai: penandaUji,
          teksAkhir: 'Lihat hasilnya',
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Kata yang dicoba juga tampil besar di atas, jadi pilihannya yang terakhir.
  Future<void> ketuk(WidgetTester tester, String teks) async {
    final tujuan = find.text(teks).last;
    await tester.ensureVisible(tujuan);
    await tester.pumpAndSettle();
    await tester.tap(tujuan);
    await tester.pumpAndSettle();
  }

  testWidgets('sama dengan desain', (tester) async {
    const lain = _Lewat();
    final tashrif = await baca(tester);
    await pasang(tester, [lain, lain, lain, ...tashrif, lain, lain]);
    for (var i = 0; i < 3; i++) {
      await ketuk(tester, 'lewat');
    }
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/Tashrif.png'),
    );
    await ketuk(tester, 'نَعْبُدُ');
    await ketuk(tester, 'Periksa');
    await expectLater(
      find.byType(LayarLatihan),
      matchesGoldenFile('golden/JawabTashrif.png'),
    );
  });

  testWidgets('bentuk dicoba dulu, lalu diperiksa', (tester) async {
    final hasil = <Set<String>>[];
    await pasang(tester, await baca(tester), selesai: hasil.add);
    int maju() => tester.widget<KepalaLatihan>(find.byType(KepalaLatihan)).maju;

    // Belum ada yang dipilih, jadi belum bisa diperiksa.
    expect(find.text('؟'), findsNWidgets(2));
    expect(tester.widget<Tombol>(find.byType(Tombol)).ketuk, isNull);

    // Mencoba bentuk lain mengganti awalan dan akhirannya, tanpa dinilai.
    await ketuk(tester, 'تَعْبُدُونَ');
    expect(find.text('تَ'), findsOneWidget);
    expect(find.text('ـُونَ'), findsOneWidget);
    await ketuk(tester, 'أَعْبُدُ');
    expect(find.text('أَ'), findsOneWidget);
    expect(find.text('ــُــ'), findsOneWidget);
    expect(find.text('Belum tepat'), findsNothing);

    await ketuk(tester, 'Periksa');
    expect(find.text('Belum tepat'), findsOneWidget);
    expect(
      find.textContaining(
        'Jawabannya نَعْبُدُ\u200E, ada di al-Fatihah ayat 5.',
      ),
      findsOneWidget,
    );
    expect(maju(), 0);
    // Jawabannya tidak bisa diganti.
    await tester.tap(find.text('نَعْبُدُ').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('أَ'), findsOneWidget);
    await ketuk(tester, 'Lanjut');

    // Diulang dari awal, sampai benar.
    expect(find.text('؟'), findsNWidgets(2));
    await ketuk(tester, 'نَعْبُدُ');
    await ketuk(tester, 'Periksa');
    expect(maju(), 1);
    await ketuk(tester, 'Lihat hasilnya');
    expect(hasil, [
      {'tashrif-1'},
    ]);
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('muat di layar lain', (tester) async {
    final latihan = await baca(tester);
    for (final ukuran in const [
      Size(320, 568),
      Size(412, 915),
      Size(800, 600),
    ]) {
      for (final skala in [1.0, 1.5, 2.0]) {
        await pasang(tester, latihan, ukuran: ukuran, skala: skala);
        void tombolTerlihat() => expect(
          tester.getRect(find.byType(Tombol)).bottom,
          lessThanOrEqualTo(ukuran.height - 20),
        );
        tombolTerlihat();
        await ketuk(tester, 'تَعْبُدُونَ');
        await ketuk(tester, 'Periksa');
        tombolTerlihat();
        expect(find.text('Belum tepat'), findsOneWidget);
      }
    }
  });

  test('bentuk dipecah di sekitar akarnya', () {
    (String, String) pecah(String teks, String akar) {
      final b = BentukTashrif.pecah(teks, akar);
      return (b.awalan, b.akhiran);
    }

    expect(pecah('خَلَقْنَا', 'خ ل ق'), ('', 'ـْـنَا'));
    expect(pecah('قَرَأَ', 'ق ر ء'), ('', 'ــَــ'));
    expect(pecah('يَسْجُدَانِ', 'س ج د'), ('يَ', 'ـَانِ'));
    expect(() => pecah('قَالَا', 'ق و ل'), throwsFormatException);
  });
}

class _Lewat extends Latihan {
  const _Lewat();

  @override
  List<String> get idSoal => ['lewat'];

  @override
  String kataSoal(int soal) => 'lewat';

  @override
  Widget tampilkan(int soal, Giliran giliran) => TextButton(
    onPressed: () {
      giliran.jawab(benar: true);
      giliran.lanjut();
    },
    child: const Text('lewat'),
  );
}

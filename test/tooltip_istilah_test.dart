import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/huruf.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/gaya/warna.dart';
import 'package:belajar_nahwu_sharaf/komponen/kalimat.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/kepala_pelajaran.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/komponen/tooltip_istilah.dart';
import 'package:belajar_nahwu_sharaf/layar/penjelasan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'materi_uji.dart';
import 'muat_huruf.dart';

void main() {
  setUpAll(muatHuruf);

  final materi = materiUji();
  final tooltip = find.byType(TooltipIstilah);
  final kotak = find.descendant(
    of: tooltip,
    matching: find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == 'Arti istilah',
    ),
  );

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

  Widget layarKalimat(String kalimat, {String pelajaran = '2.3'}) => Scaffold(
    body: Center(
      child: Kalimat(bacaKalimat(kalimat, materi, pelajaran: pelajaran)),
    ),
  );

  /// Tes biasanya menggambar bayangan sebagai bidang hitam.
  Future<void> denganBayangan(Future<void> Function() gambar) async {
    debugDisableShadows = false;
    try {
      await gambar();
    } finally {
      debugDisableShadows = true;
    }
  }

  group('sama dengan desain', () {
    final data = bacaJson('test/data/tanda.json');
    for (final Json tanda in data['tanda']) {
      for (final MapEntry(key: papan, value: istilah)
          in (tanda['papan'] as Json).entries) {
        testWidgets(papan, (tester) async {
          await denganBayangan(() async {
            await pasang(tester, _LayarTanda(data, tanda, materi));
            await tester.tap(find.text(istilah));
            await tester.pumpAndSettle();
            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile('golden/$papan.png'),
            );
          });
        });
      }
    }
  });

  testWidgets('istilah di pelajaran sungguhan membuka ringkasannya', (
    tester,
  ) async {
    final pelajaran = await tester.runAsync(
      () => Pemuat(rootBundle).pelajaran('2.2'),
    );
    await denganBayangan(() async {
      await pasang(
        tester,
        LayarPenjelasan(
          pelajaran!,
          bagian: (ke: 1, dari: 5),
          keluar: () {},
          cek: () {},
        ),
      );
      await tester.tap(find.text('isim'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('gambar/tooltip_isim.png'),
      );
    });
    final Istilah(:arti, :contoh) = materi.istilah('isim', pelajaran: '2.2');
    expect(find.text(arti), findsOneWidget);
    for (final (label: _, :kata) in contoh) {
      expect(
        find.descendant(
          of: tooltip,
          matching: find.text(kata.teks, findRichText: true),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('bisa ditutup lewat silang, istilahnya, tempat lain, dan tombol '
      'kembali', (tester) async {
    await pasang(tester, layarKalimat('Akhirnya {tanwin|tanwin}.'));
    final istilah = find.descendant(
      of: find.byType(Kalimat),
      matching: find.text('tanwin'),
    );
    final letak = tester.getCenter(istilah);
    for (final tutup in [
      () => tester.tap(find.bySemanticsLabel('Tutup arti istilah')),
      () => tester.tapAt(letak),
      () => tester.tapAt(const Offset(5, 5)),
      () => tester.binding.handlePopRoute(),
    ]) {
      await tester.tapAt(letak);
      await tester.pumpAndSettle();
      expect(tooltip, findsOneWidget);
      await tutup();
      await tester.pumpAndSettle();
      expect(tooltip, findsNothing);
    }
  });

  testWidgets('istilah lain bisa langsung dibuka', (tester) async {
    await pasang(tester, layarKalimat('{irab|Irab}nya {jar|jar}.'));
    final jar = tester.getCenter(find.text('jar'));
    await tester.tap(find.text('Irab'));
    await tester.pumpAndSettle();
    expect(find.text("I'rab"), findsOneWidget);
    await tester.tapAt(jar);
    await tester.pumpAndSettle();
    expect(find.text("I'rab"), findsNothing);
    expect(find.text('Jar'), findsOneWidget);
  });

  testWidgets('bisa dibuka oleh pembaca layar', (tester) async {
    final semantik = tester.ensureSemantics();
    await pasang(tester, layarKalimat('Akhirnya {tanwin|tanwin}.'));
    tester.semantics.tap(find.semantics.byLabel('tanwin'));
    await tester.pumpAndSettle();
    expect(tooltip, findsOneWidget);
    expect(find.semantics.byLabel('Tutup arti istilah'), findsOne);
    semantik.dispose();
  });

  // Teks yang tidak muat akan melempar galat dan menggagalkan tes.
  testWidgets('semua istilah muat di layar kecil, di atas atau di bawah '
      'tulisannya', (tester) async {
    const layar = Size(320, 568);
    final Json semua = bacaJson('data/materi/istilah.json')['istilah'];
    for (final MapEntry(key: id, value: isi) in semua.entries) {
      if (isi['arti'] == null) continue;
      for (final skala in [1.0, 1.5, 2.0]) {
        for (final letak in [
          Alignment.topCenter,
          Alignment.center,
          Alignment.bottomCenter,
        ]) {
          await pasang(
            tester,
            Scaffold(
              body: Align(
                alignment: letak,
                child: Kalimat(
                  bacaKalimat(
                    'Ini {$id|istilahnya}.',
                    materi,
                    pelajaran: '2.3',
                  ),
                ),
              ),
            ),
            ukuran: layar,
            skala: skala,
          );
          final tulisan = tester.getRect(find.text('istilahnya'));
          await tester.tap(find.text('istilahnya'));
          await tester.pumpAndSettle();
          final isiKotak = tester.getRect(kotak);
          expect(
            (Offset.zero & layar).expandToInclude(isiKotak),
            Offset.zero & layar,
          );
          expect(isiKotak.overlaps(tulisan), isFalse);
        }
      }
    }
  });

  test('keterangannya mengikuti pelajaran yang sedang dibuka', () {
    WaktuIstilah waktu(String id, String pelajaran) =>
        materi.istilah(id, pelajaran: pelajaran).waktu;
    expect(waktu('isim', '1.1'), WaktuIstilah.nanti);
    expect(waktu('isim', '2.1'), WaktuIstilah.sekarang);
    expect(waktu('isim', '2.10'), WaktuIstilah.sudah);
    expect(waktu('tanwin', '1.2'), WaktuIstilah.sekarang);
    expect(waktu('tanwin', '2.3'), WaktuIstilah.dikenalkan);
    expect(waktu('jar', '4.10'), WaktuIstilah.sudah);
    expect(waktu('irab', '4.10'), WaktuIstilah.nanti);
  });

  test('istilah tanpa ringkasan ditolak', () {
    final kosong = materiUji(tanpaRingkasan: 'badal');
    for (final id in ['badal', 'tidakada']) {
      expect(() => kosong.istilah(id, pelajaran: '2.3'), throwsFormatException);
    }
  });
}

/// Layar "Empat tanda isim" di desain, tempat papan tooltip digambar. Empat
/// pilihannya tidak ada di sini karena seluruhnya tertutup tooltip.
class _LayarTanda extends StatelessWidget {
  const _LayarTanda(this.data, this.tanda, this.materi);

  final Json data;
  final Json tanda;
  final Materi materi;

  @override
  Widget build(BuildContext context) {
    final kata = KataArab.baca(tanda['kata'], materi);
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KepalaPelajaran(
            materi: 'Tanda isim: tanwin',
            bagian: (ke: 3, dari: 5),
            keluar: () {},
            pintasan: 'Lewati',
            ketukPintasan: () {},
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            child: Text(data['judul'], style: Huruf.judulLayar),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 252,
              child: KartuKata(
                jenis: JenisKartu.isim,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TeksArab(
                      [
                        for (final (i, teks) in kata.bagian.indexed)
                          PotonganArab(
                            teks,
                            warna: kata.tandai.contains(i)
                                ? Warna.kuning
                                : null,
                          ),
                      ],
                      ukuran: 92,
                      tinggi: 1.7,
                      warna: Warna.latar,
                    ),
                    Text('${kata.surah} ayat ${kata.ayat}'),
                  ],
                ),
              ),
            ),
          ),
          // Dua baris pilihan setinggi 56 dan jaraknya. Jarak terakhirnya 15,
          // bukan 16, seperti di `LayarPenjelasan`.
          const SizedBox(height: 16 + 56 + 10 + 56 + 15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Kalimat(
              bacaKalimat(tanda['isi'], materi, pelajaran: data['pelajaran']),
            ),
          ),
          const Spacer(),
          Text(
            data['kaki'],
            textAlign: TextAlign.center,
            style: Huruf.kecil.copyWith(color: Warna.tintaRedup),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Tombol('Lanjut', ketuk: () {}),
          ),
        ],
      ),
    );
  }
}

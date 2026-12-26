import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/huruf.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/gaya/warna.dart';
import 'package:belajar_nahwu_sharaf/komponen/kalimat.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_menyala.dart';
import 'package:belajar_nahwu_sharaf/latihan/daftar.dart';
import 'package:belajar_nahwu_sharaf/layar/latihan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'muat_huruf.dart';

final _tandaBaca = RegExp('[\u06D6-\u06ED]');

void main() {
  setUpAll(muatHuruf);

  final Json data = jsonDecode(
    File('test/data/tanda_baca.json').readAsStringSync(),
  );

  Future<void> pasang(WidgetTester tester, Widget isi, Size ukuran) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaAplikasi,
        home: Scaffold(body: isi),
      ),
    );
  }

  /// Font setiap potongan teks yang tampil dan memuat huruf Arab.
  Set<String?> fontArab(WidgetTester tester) {
    final font = <String?>{};
    for (final t in tester.widgetList<RichText>(find.byType(RichText))) {
      void telusuri(InlineSpan span, String? induk) {
        if (span is! TextSpan) return;
        final keluarga = span.style?.fontFamily ?? induk;
        if (span.text?.contains(RegExp('[\u0621-\u06D3]')) ?? false) {
          font.add(keluarga);
        }
        span.children?.forEach((s) => telusuri(s, keluarga));
      }

      telusuri(t.text, null);
    }
    return font;
  }

  testWidgets('papan font tanda baca sama dengan desain', (tester) async {
    await pasang(tester, _Papan(data), const Size(390, 844));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('golden/TandaB.png'),
    );
  });

  testWidgets('semua teks kurikulum yang bertanda tampil lengkap', (
    tester,
  ) async {
    final contoh = {
      for (final Json p in _kurikulum['pelajaran'])
        for (final Json c in p['contoh'])
          if (_tandaBaca.hasMatch(c['teks'])) c['teks'] as String,
    };
    expect(contoh.length, greaterThan(20));
    await pasang(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          textDirection: TextDirection.rtl,
          spacing: 24,
          children: [
            for (final teks in contoh)
              TeksArab([PotonganArab(teks)], ukuran: 34, tinggi: 1.9),
          ],
        ),
      ),
      const Size(780, 1000),
    );
    expect(fontArab(tester), {HurufArab.notoSansArabic.keluarga});
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('gambar/tanda_baca.png'),
    );
  });

  test('font yang dipilih punya semua tanda di kurikulum dan al-Quran', () {
    final punya = {
      for (final (huruf, berkas) in berkasHuruf)
        huruf: _karakter('aset/font/$berkas.ttf'),
    };
    final teks = <String>{
      for (final m in RegExp(
        r'[\u0600-\u06FF]+',
      ).allMatches(File('kurikulum/kurikulum.json').readAsStringSync()))
        m[0]!,
      for (final baris in File('data/olahan/kata.tsv').readAsLinesSync())
        if (!baris.startsWith('#') && !baris.startsWith('lokasi'))
          if (baris.split('\t') case [_, final kata, final tanda, ...])
            tanda == '-' ? kata : '$kata $tanda',
    };
    expect(teks.length, greaterThan(10000));
    expect([
      for (final t in teks)
        if (!punya[HurufArab.untuk(t)]!.containsAll(t.runes)) t,
    ], isEmpty);
  });

  group('satu huruf untuk seluruh frasa yang bertanda', () {
    // Ayat pertama di bank soal 1.1: al-Baqarah ayat 2, dengan tanda waqaf.
    final Json bank = jsonDecode(File('data/bank/1.1.json').readAsStringSync());
    final Json latihan = bank['latihan'][0];
    final List<String> ayat = [...latihan['ayat'][0]['kata']];
    final frasa = ayat.join(' ');
    final noto = {HurufArab.notoSansArabic.keluarga};

    test('huruf yang diminta diganti kalau tidak punya tandanya', () {
      TextSpan susun(String teks) => susunTeksArab(
        [PotonganArab(teks)],
        ukuran: 30,
        tinggi: 1.7,
        huruf: HurufArab.balooBhaijaan,
      );
      expect(susun(frasa).style!.fontFamily, noto.single);
      expect(
        susun(ayat.first).style!.fontFamily,
        HurufArab.balooBhaijaan.keluarga,
      );
    });

    testWidgets('di kalimat', (tester) async {
      Future<void> kalimat(String teks) => pasang(
        tester,
        Kalimat([(teks: teks, istilah: null)], gaya: Huruf.isi),
        const Size(390, 844),
      );
      await kalimat('Contohnya $frasa di sini.');
      expect(fontArab(tester), noto);
      await kalimat('Ada ${ayat.first}, lalu $frasa di sini.');
      expect(fontArab(tester), {HurufArab.readexPro.keluarga, noto.single});
    });

    testWidgets('di latihan arti ayat', (tester) async {
      final siap = await tester.runAsync(
        () async => bacaLatihan({
          ...bank,
          'latihan': [
            {
              ...latihan,
              'soal': [latihan['soal'][0]],
            },
          ],
        }, await Pemuat(rootBundle).materi),
      );
      await pasang(
        tester,
        LayarLatihan(siap!, keluar: () {}, selesai: (_) {}),
        const Size(390, 844),
      );
      expect(fontArab(tester), noto);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('gambar/ayat_waqaf.png'),
      );
    });

    testWidgets('di surah yang menyala', (tester) async {
      await pasang(
        tester,
        TeksMenyala(ayat, menyala: const {1}, baru: const {0}),
        const Size(390, 844),
      );
      expect(fontArab(tester), noto);
    });
  });
}

final Json _kurikulum = jsonDecode(
  File('kurikulum/kurikulum.json').readAsStringSync(),
);

/// Karakter yang ada di font, dari tabel `cmap` format 4 dan 12.
Set<int> _karakter(String berkas) {
  final d = ByteData.sublistView(File(berkas).readAsBytesSync());
  final cmap = [for (var i = 0; i < d.getUint16(4); i++) 12 + i * 16]
      .firstWhere((t) => d.getUint32(t) == 0x636D6170);
  final awal = d.getUint32(cmap + 8);
  final hasil = <int>{};
  for (var i = 0; i < d.getUint16(awal + 2); i++) {
    final t = awal + d.getUint32(awal + 4 + i * 8 + 4);
    switch (d.getUint16(t)) {
      case 4:
        final ruas2 = d.getUint16(t + 6);
        for (var r = 0; r < ruas2; r += 2) {
          final akhir = d.getUint16(t + 14 + r);
          final mulai = d.getUint16(t + 16 + ruas2 + r);
          final selisih = d.getUint16(t + 16 + ruas2 * 2 + r);
          final letak = t + 16 + ruas2 * 3 + r;
          final geser = d.getUint16(letak);
          for (var k = mulai; k <= akhir && k != 0xFFFF; k++) {
            final g = geser == 0
                ? k + selisih
                : d.getUint16(letak + geser + (k - mulai) * 2);
            if (g & 0xFFFF != 0) hasil.add(k);
          }
        }
      case 12:
        for (var g = 0; g < d.getUint32(t + 12); g++) {
          final k = t + 16 + g * 12;
          for (var c = d.getUint32(k); c <= d.getUint32(k + 4); c++) {
            hasil.add(c);
          }
        }
    }
  }
  return hasil;
}

/// Papan TandaB di desain. Bukan layar aplikasi, hanya untuk mencocokkan
/// bentuk dan letak hurufnya.
class _Papan extends StatelessWidget {
  const _Papan(this.data);

  final Json data;

  @override
  Widget build(BuildContext context) {
    const jenis = JenisKartu.netral;
    final redup = Huruf.kecil.copyWith(color: Warna.tintaRedup);
    Widget arab(String teks, double ukuran, double tinggi) =>
        TeksArab([PotonganArab(teks)], ukuran: ukuran, tinggi: tinggi);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(data['judul'], style: Huruf.judulLayar),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Text(
                  data['keterangan'],
                  style: Huruf.keterangan.copyWith(color: Warna.tintaRedup),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: KartuKata(
            jenis: jenis,
            jarak: const EdgeInsets.fromLTRB(18, 6, 18, 18),
            child: Column(
              spacing: 8,
              children: [
                arab(data['besar'], 68, 1.75),
                for (final Json b in data['baris'])
                  PanelKartu(
                    jenis: jenis,
                    jarak: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          b['sumber'],
                          style: Huruf.kecil.copyWith(color: jenis.redup),
                        ),
                        arab(b['teks'], 32, 2),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: Text('Berdampingan dengan Readex Pro', style: redup),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            spacing: 10,
            children: [
              for (final String teks in data['banding'])
                Expanded(
                  child: Container(
                    height: 92,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Warna.lembut,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: arab(teks, 34, 1.75),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Text(data['ayat']['sumber'], style: redup),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            // 1.95 di desain. Barisnya 54,6 px, dibulatkan ke atas oleh Flutter
            // dan ke bawah di desain.
            child: arab(data['ayat']['teks'], 28, 54 / 28),
          ),
        ),
      ],
    );
  }
}

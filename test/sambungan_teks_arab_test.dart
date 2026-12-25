import 'dart:io';
import 'dart:ui' as ui;

import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'muat_huruf.dart';

const _hitam = Color(0xFF000000);
// Berbeda satu tingkat dari hitam: tetap dihitung sebagai warna lain, tetapi gambarnya bisa dibandingkan.
const _hampirHitam = Color(0xFF010101);
const _toleransi = 2;

void main() {
  setUpAll(muatHuruf);

  final kata = _kataKurikulum();

  test('kata uji terbaca dari kurikulum', () {
    expect(kata.length, greaterThan(500));
  });

  for (final huruf in HurufArab.values) {
    testWidgets(
      'mewarnai satu huruf tidak mengubah bentuk kata (${huruf.name})',
      (tester) async {
        final berubah = <String>[];
        await tester.runAsync(() async {
          for (final k in kata) {
            final hurufKata = _pecah(k);
            // Gambar kata tanpa pewarnaan, menurut dipakai tidaknya huruf gabungan.
            final utuh = <bool, List<int>>{};
            for (var i = 0; i < hurufKata.length; i++) {
              final span = susunTeksArab(
                [
                  if (i > 0) PotonganArab(hurufKata.take(i).join()),
                  PotonganArab(hurufKata[i], warna: _hampirHitam),
                  if (i + 1 < hurufKata.length)
                    PotonganArab(hurufKata.skip(i + 1).join()),
                ],
                ukuran: 40,
                tinggi: 2.5,
                warna: _hitam,
                huruf: huruf,
              );
              final gabungan = span.style!.fontFeatures == null;
              final acuan = utuh[gabungan] ??= await _gambar(
                TextSpan(text: k, style: span.style),
              );
              if (!_sama(acuan, await _gambar(span))) {
                berubah.add('$k huruf ke-${i + 1}');
              }
            }
          }
        });
        expect(berubah, isEmpty);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  }

  test('harakat yang terpisah dari hurufnya ditolak', () {
    final [awal, ...] = _pecah(kata.firstWhere((k) => _pecah(k)[0].length > 1));
    expect(
      () => susunTeksArab(
        [PotonganArab(awal[0]), PotonganArab(awal.substring(1))],
        ukuran: 40,
        tinggi: 2,
      ),
      throwsAssertionError,
    );
  });

  test('kata bertanwin dhammah memakai Baloo Bhaijaan 2', () {
    final tanwin = kata.firstWhere((k) => k.contains('\u064C'));
    final biasa = kata.firstWhere((k) => !k.contains('\u064C'));
    expect(HurufArab.untuk(tanwin), HurufArab.balooBhaijaan);
    expect(HurufArab.untuk(biasa), HurufArab.readexPro);
  });
}

Set<String> _kataKurikulum() {
  final isi = File('kurikulum/kurikulum.json').readAsStringSync();
  return RegExp(
    '[\u0621-\u063A\u0641-\u064A\u0671][\u0621-\u063A\u0641-\u065F\u0670\u0671\u06D6-\u06ED]+',
  ).allMatches(isi).map((m) => m[0]!).toSet();
}

/// Huruf beserta harakatnya.
List<String> _pecah(String kata) => kata.characters.toList();

Future<List<int>> _gambar(TextSpan span) async {
  final pelukis = TextPainter(text: span, textDirection: TextDirection.rtl)
    ..layout();
  final perekam = ui.PictureRecorder();
  final kanvas = Canvas(perekam)
    ..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  pelukis.paint(kanvas, const Offset(20, 0));
  final gambar = await perekam.endRecording().toImage(
    pelukis.width.ceil() + 40,
    pelukis.height.ceil(),
  );
  final data = await gambar.toByteData();
  gambar.dispose();
  pelukis.dispose();
  return data!.buffer.asUint8List();
}

bool _sama(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if ((a[i] - b[i]).abs() > _toleransi) return false;
  }
  return true;
}

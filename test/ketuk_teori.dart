import 'package:belajar_nahwu_sharaf/data/teori.dart';
import 'package:belajar_nahwu_sharaf/komponen/gambar_kitab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:belajar_nahwu_sharaf/layar/coba_sendiri.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pilihan ke-[ke] di halaman coba.
Finder pilihanCoba(CobaSendiri coba, int ke) =>
    coba.ronde.first.pilihan.first is Kitab
    ? find.byType(TombolKitab).at(ke)
    : find
          .descendant(
            of: find.byType(LayarCoba),
            matching: find.byWidgetPredicate(
              (w) => w is InkWell && w.child is Container,
            ),
          )
          .at(ke);

/// Kata Arab di tengah kalimat ditulis terpisah, jadi yang dicari potongan
/// terpanjang di antaranya.
void adaKalimat(String teks) {
  final potongan = teks.split(RegExp(r'\s*[\u0600-\u06ff][\u0600-\u06ff ]*'))
    ..sort((a, b) => b.length - a.length);
  expect(
    find.textContaining(potongan.first, findRichText: true),
    findsWidgets,
    reason: teks,
  );
}

Future<void> ketukTeori(WidgetTester tester, Finder apa) async {
  await tester.ensureVisible(apa);
  await tester.pumpAndSettle();
  await tester.tap(apa);
  await tester.pumpAndSettle();
}

/// Maju sampai halaman yang berjudul [judul].
Future<void> sampaiTeori(WidgetTester tester, String judul) async {
  while (find.text(judul).evaluate().isEmpty) {
    await ketukTeori(tester, find.byType(Tombol).last);
  }
}

/// Dari halaman arti sampai selesai mencoba. Setiap ronde sempat keliru kalau
/// ada pilihan yang keliru. [setiap] dipanggil di setiap keadaan.
Future<void> lewatiTeori(
  WidgetTester tester,
  Teori teori, {
  void Function()? setiap,
}) async {
  Finder tombol() => find.byType(Tombol).last;
  while (find.byType(LayarCoba).evaluate().isEmpty) {
    setiap?.call();
    await ketukTeori(tester, tombol());
  }
  var tadi = 0;
  for (final ronde in teori.coba.ronde) {
    expect(find.byType(LayarCoba), findsOneWidget);
    adaKalimat(ronde.ajak);
    expect(tester.widget<Tombol>(tombol()).ketuk, isNull);
    setiap?.call();
    final benar = ronde.benar ?? {tadi};
    for (var i = 0; i < ronde.pilihan.length; i++) {
      if (benar.contains(i)) continue;
      await ketukTeori(tester, pilihanCoba(teori.coba, i));
      adaKalimat(ronde.salah!);
      expect(tester.widget<Tombol>(tombol()).ketuk, isNull);
      setiap?.call();
      break;
    }
    tadi = benar.first;
    await ketukTeori(tester, pilihanCoba(teori.coba, tadi));
    expect(find.text(ronde.nama), findsWidgets);
    setiap?.call();
    await ketukTeori(tester, tombol());
  }
}

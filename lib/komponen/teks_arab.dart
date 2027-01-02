import 'package:flutter/widgets.dart';

enum HurufArab {
  readexPro('Readex Pro'),
  balooBhaijaan('Baloo Bhaijaan 2'),
  notoSansArabic('Noto Sans Arabic');

  const HurufArab(this.keluarga);

  final String keluarga;

  // Tanda waqaf dan tanda bacaan lain, misalnya bulatan kecil di ءَامَنُوا۟.
  static final _tandaBacaan = RegExp('[\u06D6-\u06ED]');

  /// Di Readex Pro, tanwin dhammah tampak seperti dhammah biasa.
  static HurufArab untuk(String teks) =>
      untukFrasa([teks]) ??
      (teks.contains('\u064C') ? balooBhaijaan : readexPro);

  /// Satu huruf untuk seluruh frasa atau ayat yang memuat tanda bacaan, karena
  /// dua huruf lainnya tidak punya tanda itu. Kosong kalau tidak ada tandanya.
  static HurufArab? untukFrasa(Iterable<String> kata) =>
      kata.any(_tandaBacaan.hasMatch) ? notoSansArabic : null;

  /// Semua tanwin memakai Baloo, untuk layar yang desainnya begitu.
  static HurufArab bertanwin(String teks) =>
      teks.contains(RegExp('[\u064B-\u064D]')) ? balooBhaijaan : readexPro;
}

/// Sepotong teks Arab. Tanpa [warna], warnanya mengikuti teks di sekitarnya.
class PotonganArab {
  const PotonganArab(this.teks, {this.warna});

  final String teks;
  final Color? warna;
}

/// Teks Arab yang sebagian hurufnya bisa diwarnai tanpa memutus sambungannya.
///
/// Potongannya harus berupa huruf utuh: harakat ikut di potongan hurufnya.
class TeksArab extends StatelessWidget {
  const TeksArab(
    this.potongan, {
    super.key,
    required this.ukuran,
    required this.tinggi,
    this.tebal = FontWeight.w600,
    this.warna,
    this.huruf,
    this.barisReadex = false,
    this.satuBaris = false,
  });

  final List<PotonganArab> potongan;
  final double ukuran;

  /// Tinggi baris, sama dengan `line-height` di desain.
  final double tinggi;
  final FontWeight tebal;
  final Color? warna;

  /// Kalau kosong, dipilih dari teksnya dengan [HurufArab.untuk]. Teks yang
  /// memuat tanda bacaan tetap memakai [HurufArab.notoSansArabic].
  final HurufArab? huruf;

  /// Di sebagian papan, huruf lain duduk di garis dasar Readex Pro, jadi
  /// barisnya sedikit lebih tinggi.
  final bool barisReadex;

  /// Untuk teks yang mengecil kalau tidak muat. Tanpa ini, tinggi kartunya
  /// dihitung seolah-olah teksnya turun ke beberapa baris.
  final bool satuBaris;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      susunTeksArab(
        potongan,
        ukuran: ukuran,
        tinggi: tinggi,
        tebal: tebal,
        warna: warna,
        huruf: huruf,
      ),
      strutStyle: barisReadex
          ? StrutStyle(
              fontFamily: HurufArab.readexPro.keluarga,
              fontSize: ukuran,
              fontWeight: tebal,
              height: tinggi,
              leadingDistribution: TextLeadingDistribution.even,
            )
          : null,
      softWrap: !satuBaris,
      textDirection: TextDirection.rtl,
      locale: const Locale('ar'),
    );
  }
}

// Fathatain sampai sukun, alif kecil, dan tanda baca al-Quran yang menempel di huruf.
const _harakat =
    r'\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E4\u06E7\u06E8\u06EA-\u06ED';
final _semuaHarakat = RegExp('[$_harakat\u0640]');

/// Hurufnya saja, tanpa harakat dan garis sambung.
String tanpaHarakat(String teks) => teks.replaceAll(_semuaHarakat, '');

final _diawaliHarakat = RegExp('^[$_harakat]');
const _hurufHijaiyah = '\u0620-\u064A\u066E\u066F\u0671-\u06D3';

// Pasangan huruf yang digambar Baloo sebagai satu gambar: lam-alif, dan huruf apa pun sebelum ya di akhir kata.
final _hurufTergabung = [
  RegExp('(\u0644[$_harakat]*)[\u0627\u0622\u0623\u0625\u0671]'),
  RegExp(
    '([$_hurufHijaiyah][$_harakat]*)[\u0649\u064A\u0626][$_harakat]*(?![$_hurufHijaiyah])',
  ),
];

TextSpan susunTeksArab(
  List<PotonganArab> potongan, {
  required double ukuran,
  required double tinggi,
  FontWeight tebal = FontWeight.w600,
  Color? warna,
  HurufArab? huruf,
}) {
  assert(
    !potongan.any((p) => _diawaliHarakat.hasMatch(p.teks)),
    'Harakat terpisah dari hurufnya: ${potongan.map((p) => p.teks).join('|')}',
  );
  final teks = potongan.map((p) => p.teks).join();
  final dipakai =
      HurufArab.untukFrasa([teks]) ?? huruf ?? HurufArab.untuk(teks);
  return TextSpan(
    style: TextStyle(
      fontFamily: dipakai.keluarga,
      fontFamilyFallback: [HurufArab.readexPro.keluarga],
      fontSize: ukuran,
      fontWeight: tebal,
      height: tinggi,
      leadingDistribution: TextLeadingDistribution.even,
      color: warna,
      // Satu gambar untuk dua huruf membuat warnanya terbelah di tempat yang salah.
      // Tanpa gabungan, keduanya tetap bersambung dan bisa diwarnai sendiri-sendiri.
      fontFeatures: _membelahGabungan(potongan)
          ? const [FontFeature.disable('rlig')]
          : null,
    ),
    children: [
      for (final p in potongan)
        TextSpan(
          text: p.teks,
          style: p.warna == null ? null : TextStyle(color: p.warna),
        ),
    ],
  );
}

bool _membelahGabungan(List<PotonganArab> potongan) {
  final teks = potongan.map((p) => p.teks).join();
  final batas = {
    for (final pola in _hurufTergabung)
      for (final m in pola.allMatches(teks)) m.start + m[1]!.length,
  };
  var letak = 0;
  return potongan.any((p) => batas.contains(letak += p.teks.length));
}

const _bersambungKeDepan =
    '\u0626\u0628\u062A-\u062E\u0633-\u063A\u0640-\u0647\u0649\u064A';
const _bersambungKeBelakang = '\u0622-\u064A\u0671';
final _ujungBersambung = RegExp('[$_bersambungKeDepan][$_harakat]*\$');
final _ujungTatweel = RegExp('\u0640[$_harakat]*\$');
final _awalBersambung = RegExp('^[$_bersambungKeBelakang]');

/// Bentuk setiap bagian kata kalau ditampilkan terpisah. Huruf yang di dalam
/// katanya bersambung diberi garis sambung, supaya bentuknya tidak berubah.
List<String> bagianTerpisah(List<String> bagian) {
  bool sambung(int i) =>
      i > 0 &&
      i < bagian.length &&
      _ujungBersambung.hasMatch(bagian[i - 1]) &&
      _awalBersambung.hasMatch(bagian[i]);
  return [
    for (final (i, teks) in bagian.indexed)
      [
        if (sambung(i) && !teks.startsWith('\u0640')) '\u0640',
        teks,
        if (sambung(i + 1) && !_ujungTatweel.hasMatch(teks)) '\u0640',
      ].join(),
  ];
}

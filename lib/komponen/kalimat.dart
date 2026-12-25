import 'package:flutter/widgets.dart';

import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'teks_arab.dart';

/// Kalimat dari berkas data. Istilahnya diberi garis titik.
class Kalimat extends StatelessWidget {
  const Kalimat(this.potongan, {super.key, this.gaya = Huruf.penjelasan});

  final List<PotonganKalimat> potongan;
  final TextStyle gaya;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          for (final p in potongan)
            if (p.istilah == null)
              ..._denganArab(p.teks)
            else
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: _Istilah(p.teks, gaya: gaya),
              ),
        ],
      ),
      style: gaya,
      // Tanpa ini, baris yang memuat huruf Arab dari font lain menjadi lebih tinggi.
      strutStyle: StrutStyle.fromTextStyle(gaya, forceStrutHeight: true),
    );
  }
}

final _kataArab = RegExp(r'[\u0600-\u06FF]+');
final _tandaBaca = RegExp(r'^[.,:;?!]');

/// Tanpa penanda kiri-ke-kanan ini, "tidak ada ال. ٱلْحَمْدُ diawali" tampil
/// dengan kedua kata Arabnya bertukar tempat.
const _kiriKeKanan = '\u200E';

/// Kata Arab di tengah kalimat memakai huruf yang harakatnya terbaca.
List<TextSpan> _denganArab(String teks) {
  final hasil = <TextSpan>[];
  teks.splitMapJoin(
    _kataArab,
    onMatch: (m) {
      final kata = m[0]!;
      hasil.add(
        TextSpan(
          text: kata,
          style: TextStyle(fontFamily: HurufArab.untuk(kata).keluarga),
        ),
      );
      return '';
    },
    onNonMatch: (s) {
      if (s.isNotEmpty) {
        final penanda = hasil.isNotEmpty && _tandaBaca.hasMatch(s);
        hasil.add(TextSpan(text: penanda ? '$_kiriKeKanan$s' : s));
      }
      return '';
    },
  );
  return hasil;
}

class _Istilah extends StatelessWidget {
  const _Istilah(this.teks, {required this.gaya});

  final String teks;
  final TextStyle gaya;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _GarisTitik(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        // Ukurannya sudah diperbesar oleh kalimat di luarnya.
        child: Text(
          teks,
          textScaler: TextScaler.noScaling,
          style: gaya.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Sama dengan `border-bottom: 2px dotted` di desain.
class _GarisTitik extends CustomPainter {
  const _GarisTitik();

  static const _tebal = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final jumlah = (size.width / (_tebal * 2)).round();
    final jarak = (size.width - _tebal) / jumlah;
    final kuas = Paint()..color = Warna.ungu;
    for (var i = 0; i <= jumlah; i++) {
      canvas.drawCircle(
        Offset(_tebal / 2 + i * jarak, size.height + _tebal / 2 - 1),
        _tebal / 2,
        kuas,
      );
    }
  }

  @override
  bool shouldRepaint(_GarisTitik lama) => false;
}

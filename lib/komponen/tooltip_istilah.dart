import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'teks_arab.dart';
import 'tombol.dart';

/// Ringkasan dan contoh satu istilah, dengan panah ke tulisan yang diketuk.
/// Mengisi seluruh layar supaya ketukan di luarnya bisa menutupnya.
class TooltipIstilah extends StatelessWidget {
  const TooltipIstilah(
    this.istilah, {
    super.key,
    required this.tulisan,
    required this.letak,
    required this.kalimat,
    required this.jarak,
    this.gelap = false,
    required this.ketukLuar,
    required this.tutup,
  });

  final Istilah istilah;

  /// Tulisan yang diketuk, digambar lagi di atas bayangan kotaknya.
  final Widget tulisan;

  /// Letak [tulisan] di layar.
  final Rect letak;

  /// Letak seluruh kalimatnya di layar. Kotaknya selebar kalimat ini.
  final Rect kalimat;

  /// Jarak kotaknya ke [letak].
  final double jarak;

  /// Kalimatnya di latar ungu, jadi kotaknya diberi garis tepi supaya terlihat.
  final bool gelap;
  final GestureTapUpCallback ketukLuar;
  final VoidCallback tutup;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: ketukLuar,
          ),
        ),
        Positioned.fill(
          child: CustomMultiChildLayout(
            delegate: _TataLetak(
              letak: letak,
              kalimat: kalimat,
              aman: MediaQuery.paddingOf(context),
              jarak: jarak,
            ),
            children: [
              LayoutId(
                id: _Bagian.kotak,
                child: _Kotak(istilah, gelap: gelap, tutup: tutup),
              ),
              LayoutId(
                id: _Bagian.tulisan,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: FittedBox(fit: BoxFit.fill, child: tulisan),
                  ),
                ),
              ),
              LayoutId(
                id: _Bagian.panah,
                child: const IgnorePointer(
                  child: CustomPaint(painter: _Panah()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum _Bagian { kotak, tulisan, panah }

/// Kotaknya di atas baris yang diketuk. Kalau tidak muat dan di bawah lebih
/// lapang, kotaknya di bawah.
class _TataLetak extends MultiChildLayoutDelegate {
  _TataLetak({
    required this.letak,
    required this.kalimat,
    required this.aman,
    required this.jarak,
  });

  final Rect letak;
  final Rect kalimat;
  final EdgeInsets aman;

  final double jarak;
  static const _tepiLayar = 8.0;

  @override
  void performLayout(Size size) {
    final kiri = max(_tepiLayar, kalimat.left - 6);
    final kanan = min(size.width - _tepiLayar, kalimat.right + 6);
    final atas = letak.top - jarak - aman.top - _tepiLayar - 1;
    // Garis titiknya sedikit melewati tepi bawah tulisan.
    final awalBawah = letak.bottom + jarak + 3;
    final bawah = size.height - aman.bottom - _tepiLayar - awalBawah;
    final kotak = layoutChild(
      _Bagian.kotak,
      BoxConstraints(
        minWidth: kanan - kiri,
        maxWidth: kanan - kiri,
        maxHeight: max(0, max(atas, bawah)),
      ),
    );
    final diAtas = kotak.height <= atas || atas >= bawah;
    final tepi = (diAtas ? letak.top - jarak : awalBawah).roundToDouble();
    positionChild(
      _Bagian.kotak,
      Offset(kiri, diAtas ? tepi - kotak.height : tepi),
    );

    layoutChild(_Bagian.tulisan, BoxConstraints.tight(letak.size));
    positionChild(_Bagian.tulisan, letak.topLeft);

    layoutChild(_Bagian.panah, BoxConstraints.tight(Size.zero));
    positionChild(_Bagian.panah, Offset(letak.center.dx, tepi));
  }

  @override
  bool shouldRelayout(_TataLetak lama) =>
      letak != lama.letak ||
      kalimat != lama.kalimat ||
      aman != lama.aman ||
      jarak != lama.jarak;
}

/// Kotak 12 × 12 yang diputar 45 derajat, berpusat di tepi kotak ringkasan.
class _Panah extends CustomPainter {
  const _Panah();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.rotate(pi / 4);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 12, height: 12),
      Paint()..color = Warna.ungu,
    );
  }

  @override
  bool shouldRepaint(_Panah lama) => false;
}

class _Kotak extends StatelessWidget {
  const _Kotak(this.istilah, {required this.gelap, required this.tutup});

  final Istilah istilah;
  final bool gelap;
  final VoidCallback tutup;

  @override
  Widget build(BuildContext context) {
    final Istilah(:nama, :arti, :contoh, :tahap, :waktu) = istilah;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: true,
      label: 'Arti istilah',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Warna.ungu,
          borderRadius: BorderRadius.circular(22),
          border: gelap ? Border.all(color: Warna.garisPudar, width: 2) : null,
          boxShadow: const [
            BoxShadow(
              color: Warna.bayangan,
              offset: Offset(0, 10),
              // Di desain 28. Flutter menghitung sebarannya dengan rumus lain.
              blurRadius: 23.4,
            ),
          ],
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 36),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      spacing: 10,
                      children: [
                        Flexible(
                          child: Text(
                            nama,
                            style: Huruf.judulKecil.copyWith(
                              height: 1.3,
                              color: Warna.kuning,
                            ),
                          ),
                        ),
                        Flexible(
                          child: Text(switch (waktu) {
                            WaktuIstilah.nanti => 'dipelajari di Tahap $tahap',
                            WaktuIstilah.sekarang => 'sedang dipelajari',
                            WaktuIstilah.sudah => 'sudah dipelajari',
                            WaktuIstilah.dikenalkan =>
                              'dikenalkan di Tahap $tahap',
                          }, style: _keterangan),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    arti,
                    textAlign: TextAlign.start,
                    style: Huruf.isi.copyWith(height: 1.4, color: Warna.latar),
                  ),
                  const SizedBox(height: 10),
                  _Contoh(contoh),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 2,
              child: TombolSilang(
                nama: 'Tutup arti istilah',
                ketuk: tutup,
                ukuran: 20,
                warna: Warna.latar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final _keterangan = Huruf.label.copyWith(
  fontWeight: FontWeight.w400,
  color: Warna.terangRedup,
);

/// Contoh berjajar dari kanan ke kiri.
class _Contoh extends StatelessWidget {
  const _Contoh(this.contoh);

  final List<BarisKata> contoh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 2, 6, 7),
      decoration: BoxDecoration(
        color: Warna.unguSedang,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (:label, :kata) in contoh)
            Expanded(
              child: Column(
                children: [
                  // Mengecil kalau lebih lebar dari tempatnya, supaya tidak terpotong.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TeksArab(
                      [PotonganArab(kata.teks)],
                      ukuran: 28,
                      tinggi: 1.7,
                      warna: Warna.latar,
                      huruf: HurufArab.balooBhaijaan,
                    ),
                  ),
                  if (label != null)
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: _keterangan,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

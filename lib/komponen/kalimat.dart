import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'kamus_istilah.dart';
import 'teks_arab.dart';
import 'tooltip_istilah.dart';

/// Kalimat dari berkas data. Istilahnya bergaris titik, dan membuka
/// [TooltipIstilah] saat diketuk.
class Kalimat extends StatefulWidget {
  const Kalimat(
    this.potongan, {
    super.key,
    this.pembuka,
    this.gaya = Huruf.penjelasan,
    this.gayaArab,
    this.jarakTooltip = 5,
    this.tautkan = false,
  });

  final List<PotonganKalimat> potongan;

  /// Tulisan tebal sebelum kalimatnya, misalnya "Fi'il.".
  final String? pembuka;
  final TextStyle gaya;

  /// Tambahan untuk kata Arab, misalnya kalau di desain lebih besar.
  final TextStyle? gayaArab;

  /// Di desain 6. Baris [Huruf.penjelasan] setinggi 24,65 dibulatkan Flutter
  /// menjadi 25 dan dimulai 1 lebih atas, jadi di sana jaraknya 5.
  final double jarakTooltip;

  /// Istilah yang belum ditautkan di datanya dicari di [KamusIstilah].
  final bool tautkan;

  @override
  State<Kalimat> createState() => _KalimatState();
}

class _KalimatState extends State<Kalimat> {
  // Selalu terpasang. Isinya kosong selama tidak ada istilah yang dibuka.
  final _lapisan = OverlayPortalController()..show();
  final _kunciKalimat = GlobalKey();
  late List<PotonganKalimat> _potongan;
  late Map<PotonganKalimat, GlobalKey> _kunci;

  /// Istilah yang sedang dibuka, dan letaknya di dalam kalimat.
  ({PotonganKalimat potongan, Rect letak})? _terbuka;

  @override
  void didUpdateWidget(Kalimat lama) {
    super.didUpdateWidget(lama);
    if (lama.tautkan == widget.tautkan &&
        listEquals(lama.potongan, widget.potongan)) {
      return;
    }
    _terbuka = null;
    _bacaPotongan();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Letak istilahnya berubah kalau layar diputar atau ukuran hurufnya diganti.
    MediaQuery.sizeOf(context);
    MediaQuery.textScalerOf(context);
    _terbuka = null;
    _bacaPotongan();
  }

  void _bacaPotongan() {
    _potongan = widget.tautkan
        ? KamusIstilah.tautkan(context, widget.potongan)
        : widget.potongan;
    _kunci = Map.identity()
      ..addEntries([
        for (final p in _potongan)
          if (p.istilah != null) MapEntry(p, GlobalKey()),
      ]);
  }

  RenderBox _kotak(GlobalKey kunci) =>
      kunci.currentContext!.findRenderObject()! as RenderBox;

  Rect _letak(PotonganKalimat potongan) {
    final kotak = _kotak(_kunci[potongan]!);
    return MatrixUtils.transformRect(
      kotak.getTransformTo(_kotak(_kunciKalimat)),
      Offset.zero & kotak.size,
    );
  }

  void _buka(PotonganKalimat potongan) =>
      setState(() => _terbuka = (potongan: potongan, letak: _letak(potongan)));

  void _tutup() => setState(() => _terbuka = null);

  /// Mengetuk istilah membukanya. Mengetuk istilah yang terbuka atau tempat
  /// lain menutupnya.
  void _ketuk(TapUpDetails ketukan) {
    final titik = _kotak(_kunciKalimat).globalToLocal(ketukan.globalPosition);
    PotonganKalimat? dipilih;
    var terdekat = double.infinity;
    for (final p in _kunci.keys) {
      final letak = _letak(p);
      // Tempat ketuknya lebih besar dari tulisannya, sama dengan di desain.
      final area = const EdgeInsets.symmetric(
        horizontal: 3,
        vertical: 11,
      ).inflateRect(letak);
      final jarak = (titik - letak.center).distance;
      if (area.contains(titik) && jarak < terdekat) {
        dipilih = p;
        terdekat = jarak;
      }
    }
    if (dipilih != null && !identical(dipilih, _terbuka?.potongan)) {
      _buka(dipilih);
    } else if (_terbuka != null) {
      _tutup();
    }
  }

  @override
  Widget build(BuildContext context) {
    final gaya = widget.gaya;
    final kalimat = Text.rich(
      key: _kunciKalimat,
      TextSpan(
        children: [
          if (widget.pembuka case final pembuka?)
            TextSpan(
              text: '$pembuka ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          for (final p in _potongan)
            if (p.istilah == null)
              ..._denganArab(p.teks, widget.gayaArab)
            else
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Semantics(
                  key: _kunci[p],
                  container: true,
                  button: true,
                  expanded: identical(p, _terbuka?.potongan),
                  onTap: () => _buka(p),
                  child: TulisanIstilah(p.teks, gaya: gaya),
                ),
              ),
        ],
      ),
      style: gaya,
      // Tanpa ini, baris yang memuat huruf Arab dari font lain menjadi lebih tinggi.
      strutStyle: StrutStyle.fromTextStyle(gaya, forceStrutHeight: true),
    );
    if (_kunci.isEmpty) return kalimat;
    return PopScope(
      canPop: _terbuka == null,
      onPopInvokedWithResult: (keluar, _) {
        if (!keluar) _tutup();
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: _ketuk,
        child: OverlayPortal.overlayChildLayoutBuilder(
          controller: _lapisan,
          overlayChildBuilder: (context, tata) {
            final terbuka = _terbuka;
            if (terbuka == null) return const SizedBox.shrink();
            Rect diLayar(Rect letak) =>
                MatrixUtils.transformRect(tata.childPaintTransform, letak);
            return TooltipIstilah(
              terbuka.potongan.istilah!,
              tulisan: TulisanIstilah(
                terbuka.potongan.teks,
                gaya: gaya,
                menyala: true,
              ),
              letak: diLayar(terbuka.letak),
              kalimat: diLayar(Offset.zero & tata.childSize),
              jarak: widget.jarakTooltip,
              gelap: gaya.color == Warna.latar,
              ketukLuar: _ketuk,
              tutup: _tutup,
            );
          },
          child: kalimat,
        ),
      ),
    );
  }
}

/// Huruf yang dipisah spasi tetap, misalnya ع ل م, dianggap satu kata.
final _kataArab = RegExp(r'[\u0600-\u06FF]+(?:\u00A0[\u0600-\u06FF]+)*');

/// Kata-kata Arab yang berurutan, misalnya ثَقُلَتْ مَوَٰزِينُهُۥ.
final _frasaArab = RegExp(r'[\u0600-\u06FF]+(?:[ \u00A0][\u0600-\u06FF]+)*');
final _tandaBaca = RegExp(r'^[.,:;?!]');

/// Tanpa penanda kiri-ke-kanan ini, "tidak ada ال. ٱلْحَمْدُ diawali" tampil
/// dengan kedua kata Arabnya bertukar tempat.
const _kiriKeKanan = '\u200E';

/// Kata Arab di tengah kalimat memakai huruf yang harakatnya terbaca.
List<TextSpan> _denganArab(String teks, TextStyle? gaya) {
  final hasil = <TextSpan>[];
  final frasaBertanda = [
    for (final m in _frasaArab.allMatches(teks))
      if (HurufArab.untukFrasa([m[0]!]) case final huruf?)
        (awal: m.start, akhir: m.end, huruf: huruf),
  ];
  teks.splitMapJoin(
    _kataArab,
    onMatch: (m) {
      final kata = m[0]!;
      final frasa = frasaBertanda
          .where((f) => f.awal <= m.start && m.end <= f.akhir)
          .firstOrNull;
      final huruf = frasa?.huruf ?? HurufArab.untuk(kata);
      hasil.add(
        TextSpan(
          text: kata,
          style: (gaya ?? const TextStyle()).copyWith(
            fontFamily: huruf.keluarga,
          ),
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

/// Tulisan istilah dengan garis titik di bawahnya. Latarnya [menyala] selama
/// ringkasannya terbuka. Di latar gelap, garisnya kuning.
class TulisanIstilah extends StatelessWidget {
  const TulisanIstilah(
    this.teks, {
    super.key,
    required this.gaya,
    this.menyala = false,
  });

  final String teks;
  final TextStyle gaya;
  final bool menyala;

  @override
  Widget build(BuildContext context) {
    final gelap = gaya.color == Warna.latar;
    return CustomPaint(
      painter: _LatarIstilah(
        menyala: menyala,
        garis: gelap && !menyala ? Warna.kuning : Warna.ungu,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        // Ukurannya sudah diperbesar oleh kalimat di luarnya.
        child: Text(
          teks,
          textScaler: TextScaler.noScaling,
          style: gaya.copyWith(
            fontWeight: FontWeight.w600,
            color: gelap && menyala ? Warna.tinta : null,
          ),
        ),
      ),
    );
  }
}

/// Garisnya sama dengan `border-bottom: 2px dotted` di desain.
class _LatarIstilah extends CustomPainter {
  const _LatarIstilah({required this.menyala, required this.garis});

  final bool menyala;
  final Color garis;

  static const _tebal = 2.0;
  static const _lengkung = 5.0;

  /// Tinggi ujung garis di sudut.
  static const _naik = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final latar = RRect.fromLTRBR(
      0,
      1,
      size.width,
      size.height + 1,
      const Radius.circular(_lengkung),
    );
    if (menyala) canvas.drawRRect(latar, Paint()..color = Warna.kuning);

    // Garisnya ikut melengkung dan menipis di kedua sudut bawah.
    final Rect(:right, :bottom) = latar.outerRect;
    final jalur = Path()
      ..moveTo(0, bottom - _naik)
      ..quadraticBezierTo(
        0,
        bottom - _tebal / 2,
        _lengkung,
        bottom - _tebal / 2,
      )
      ..lineTo(right - _lengkung, bottom - _tebal / 2)
      ..quadraticBezierTo(right, bottom - _tebal / 2, right, bottom - _naik);
    canvas.clipRRect(latar);
    final kuas = Paint()..color = garis;
    for (final ukur in jalur.computeMetrics()) {
      final jumlah = (ukur.length / (_tebal * 2)).round();
      for (var i = 0; i <= jumlah; i++) {
        final titik = ukur.getTangentForOffset(ukur.length * i / jumlah)!;
        canvas.drawCircle(titik.position, _tebal / 2, kuas);
      }
    }
  }

  @override
  bool shouldRepaint(_LatarIstilah lama) =>
      menyala != lama.menyala || garis != lama.garis;
}

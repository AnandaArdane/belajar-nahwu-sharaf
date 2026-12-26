import 'package:material_ui/material_ui.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'ikon.dart';

enum GayaTombol {
  /// Langkah berikutnya di bagian yang sama.
  utama(Warna.ungu, Warna.latar),

  /// Membuka bagian baru, misalnya "Saya paham, cek sekarang".
  maju(Warna.kuning, Warna.ungu),

  /// Pilihan kedua di samping tombol lain.
  garis(Warna.latar, Warna.ungu, BorderSide(color: Warna.ungu, width: 2)),

  /// Pilihan kedua di atas latar ungu.
  garisTerang(
    Colors.transparent,
    Warna.latar,
    BorderSide(color: Warna.garisPudar, width: 2),
  );

  const GayaTombol(this.latar, this.tulisan, [this.tepi = BorderSide.none]);

  final Color latar;
  final Color tulisan;
  final BorderSide tepi;
}

const _tinggi = 56.0;
const _lengkung = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(16)),
);
const _redup = 0.4;

/// Tombol selebar tempatnya. Tanpa [ketuk], tombolnya redup dan tidak bisa ditekan.
class Tombol extends StatelessWidget {
  const Tombol(
    this.teks, {
    super.key,
    required this.ketuk,
    this.gaya = GayaTombol.utama,
    this.panah = false,
    this.redup = _redup,
  });

  final String teks;
  final VoidCallback? ketuk;
  final GayaTombol gaya;
  final bool panah;

  /// Kepekatannya selama tidak bisa ditekan.
  final double redup;

  @override
  Widget build(BuildContext context) {
    final tulisan = Text(teks, textAlign: TextAlign.center);
    return Opacity(
      opacity: ketuk == null ? redup : 1,
      child: TextButton(
        onPressed: ketuk,
        style: _gayaDasar(gaya).copyWith(
          minimumSize: const WidgetStatePropertyAll(
            Size(double.infinity, _tinggi),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),
        child: !panah
            ? tulisan
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Flexible(child: tulisan),
                  const Ikon(GambarIkon.panahKanan, ukuran: 20),
                ],
              ),
      ),
    );
  }
}

/// Dua tombol berdampingan. Yang [pertama] bergaris tepi.
class DuaTombol extends StatelessWidget {
  const DuaTombol(
    this.pertama,
    this.kedua, {
    super.key,
    this.lebar = const (172, 168),
  });

  final Tombol pertama;
  final Tombol kedua;

  /// Perbandingan lebarnya. Garis tepi di desain menambah lebar yang pertama.
  final (int, int) lebar;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Expanded(flex: lebar.$1, child: pertama),
          Expanded(flex: lebar.$2, child: kedua),
        ],
      ),
    );
  }
}

/// Tombol kotak berisi ikon saja. [nama] dibacakan pembaca layar.
class TombolIkon extends StatelessWidget {
  const TombolIkon(
    this.gambar, {
    super.key,
    required this.nama,
    required this.ketuk,
    this.tebal = 2.5,
    this.latar,
  });

  final GambarIkon gambar;
  final String nama;
  final VoidCallback? ketuk;

  /// Lihat [Ikon.tebal].
  final double tebal;

  /// Kalau kosong, putih.
  final Color? latar;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: ketuk == null ? _redup : 1,
      child: TextButton(
        onPressed: ketuk,
        style: _gayaDasar(GayaTombol.garis).copyWith(
          backgroundColor: latar == null ? null : WidgetStatePropertyAll(latar),
          fixedSize: const WidgetStatePropertyAll(Size.square(_tinggi)),
          minimumSize: const WidgetStatePropertyAll(Size.square(_tinggi)),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        child: Semantics(
          label: nama,
          child: Ikon(gambar, tebal: tebal),
        ),
      ),
    );
  }
}

/// Tombol silang tanpa garis tepi, untuk keluar atau menutup.
class TombolSilang extends TombolPolos {
  const TombolSilang({
    super.key,
    required super.nama,
    required super.ketuk,
    super.ukuran,
    super.warna,
  }) : super(GambarIkon.silang);
}

/// Ikon tanpa garis tepi, misalnya untuk kembali.
class TombolPolos extends StatelessWidget {
  const TombolPolos(
    this.gambar, {
    super.key,
    required this.nama,
    required this.ketuk,
    this.ukuran = 24,
    this.warna = Warna.ungu,
  });

  final GambarIkon gambar;
  final String nama;
  final VoidCallback ketuk;

  /// Ukuran ikonnya. Tempat ketuknya selalu 48.
  final double ukuran;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: ketuk,
      style: _gayaDasar(GayaTombol.garis).copyWith(
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        side: const WidgetStatePropertyAll(BorderSide.none),
        fixedSize: const WidgetStatePropertyAll(Size.square(48)),
        minimumSize: const WidgetStatePropertyAll(Size.square(48)),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      ),
      child: Semantics(
        label: nama,
        child: Ikon(gambar, ukuran: ukuran, warna: warna),
      ),
    );
  }
}

/// Tulisan bergaris bawah yang bisa diketuk, misalnya "Baca lagi" di atas layar.
class TombolTeks extends StatelessWidget {
  const TombolTeks(
    this.teks, {
    super.key,
    required this.ketuk,
    this.gaya = Huruf.kecil,
    this.redup = _redup,
    this.letak = Alignment.center,
  });

  final String teks;
  final VoidCallback? ketuk;
  final TextStyle gaya;

  /// Kepekatannya selama tidak bisa ditekan.
  final double redup;

  /// Letak tulisannya di tempat ketuk yang tingginya paling sedikit 48.
  final Alignment letak;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: ketuk == null ? redup : 1,
      child: TextButton(
        onPressed: ketuk,
        style: _gayaDasar(GayaTombol.garis).copyWith(
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          side: const WidgetStatePropertyAll(BorderSide.none),
          textStyle: WidgetStatePropertyAll(gaya),
          alignment: letak,
          minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        // Garis bawah bawaan Flutter menempel di huruf, sedangkan di desain berjarak 4.
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Warna.ungu)),
          ),
          child: Text(teks),
        ),
      ),
    );
  }
}

ButtonStyle _gayaDasar(GayaTombol gaya) => TextButton.styleFrom(
  backgroundColor: gaya.latar,
  foregroundColor: gaya.tulisan,
  disabledBackgroundColor: gaya.latar,
  disabledForegroundColor: gaya.tulisan,
  iconColor: gaya.tulisan,
  disabledIconColor: gaya.tulisan,
  side: gaya.tepi,
  shape: _lengkung,
  textStyle: Huruf.tombol,
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  visualDensity: VisualDensity.standard,
);

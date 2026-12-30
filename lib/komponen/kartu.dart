import 'package:material_ui/material_ui.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';

/// Kartu besar berwarna menurut jenis kata, tempat kata yang dibahas.
class KartuKata extends StatelessWidget {
  const KartuKata({
    super.key,
    required this.jenis,
    required this.child,
    this.tinggi = 0,
    this.lengkung = 28,
    this.jarak = EdgeInsets.zero,
  });

  final JenisKartu jenis;
  final Widget child;

  /// Tinggi paling kecil. Kartunya memanjang kalau isinya tidak muat.
  final double tinggi;
  final double lengkung;
  final EdgeInsets jarak;

  @override
  Widget build(BuildContext context) {
    return _Kotak(
      warna: jenis.latar,
      lengkung: lengkung,
      tinggi: tinggi,
      jarak: jarak,
      tulisan: Huruf.kecil.copyWith(color: jenis.tulisan),
      child: child,
    );
  }
}

/// Kotak di dalam [KartuKata].
class PanelKartu extends StatelessWidget {
  const PanelKartu({
    super.key,
    required this.jenis,
    required this.child,
    this.tinggi = 0,
    this.lengkung = 18,
    this.jarak = const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
  });

  final JenisKartu jenis;
  final Widget child;
  final double tinggi;
  final double lengkung;
  final EdgeInsets jarak;

  @override
  Widget build(BuildContext context) {
    return _Kotak(
      warna: jenis.panel,
      lengkung: lengkung,
      tinggi: tinggi,
      jarak: jarak,
      tulisan: Huruf.kecil.copyWith(color: jenis.tulisan),
      child: child,
    );
  }
}

/// Kotak keterangan berwarna lembut di luar kartu kata.
class KartuKeterangan extends StatelessWidget {
  const KartuKeterangan({
    super.key,
    required this.child,
    this.lengkung = 18,
    this.jarak = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.warna = Warna.lembut,
  });

  final Widget child;
  final double lengkung;
  final EdgeInsets jarak;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return _Kotak(
      warna: warna,
      lengkung: lengkung,
      jarak: jarak,
      tulisan: Huruf.keterangan.copyWith(color: Warna.tinta),
      child: child,
    );
  }
}

enum KeadaanPilihan {
  biasa(Warna.lembut),

  /// Sedang dipilih, misalnya kata pertama di latihan pasangkan arti.
  dipilih(Warna.latar, Warna.ungu),
  benar(Warna.kuning, Warna.ungu),

  /// Sudah dipasangkan. Tanpa garis tepi, karena bisa memenuhi layar.
  cocok(Warna.kuning),
  keliru(Warna.pudar);

  const KeadaanPilihan(this.latar, [this.tepi = Colors.transparent]);

  final Color latar;
  final Color tepi;
}

const _tebalTepi = 3.0;

/// Pilihan jawaban. Isinya tulisan Indonesia bergaya [Huruf.pilihan], atau `TeksArab`.
class KartuPilihan extends StatelessWidget {
  const KartuPilihan({
    super.key,
    required this.child,
    required this.ketuk,
    this.keadaan = KeadaanPilihan.biasa,
    this.label,
    this.labelRapat = false,
    this.tinggi = 84,
    this.jarak = 10,
  });

  final Widget child;

  /// Kosong setelah soal dijawab. Tampilannya tidak berubah.
  final VoidCallback? ketuk;
  final KeadaanPilihan keadaan;

  /// Tulisan kecil di bawah isi, misalnya "Benar". Teks kosong tetap memakan
  /// tempat, supaya isinya tidak bergeser saat labelnya muncul.
  final String? label;

  /// Untuk label di bawah kata Arab, yang barisnya sudah tinggi. Labelnya
  /// selalu satu baris dan mengecil kalau tidak muat.
  final bool labelRapat;

  /// Tinggi paling kecil.
  final double tinggi;

  /// Jarak isi ke garis tepi di kiri dan kanan.
  final double jarak;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Semantics(
      button: true,
      enabled: ketuk != null,
      child: Material(
        color: keadaan.latar,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: keadaan.tepi, width: _tebalTepi),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ketuk,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: double.infinity,
              minHeight: tinggi,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: jarak + _tebalTepi,
                vertical: _tebalTepi,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DefaultTextStyle(
                    style: Huruf.pilihan.copyWith(color: Warna.tinta),
                    textAlign: TextAlign.center,
                    child: child,
                  ),
                  if (label != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: labelRapat ? 0 : 20,
                      ),
                      child: labelRapat
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _tulisanLabel(label, tinggi: 1.2),
                            )
                          : _tulisanLabel(label),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _tulisanLabel(String label, {double? tinggi}) => Text(
  label,
  textAlign: TextAlign.center,
  style: Huruf.label.copyWith(color: Warna.tinta, height: tinggi),
);

class _Kotak extends StatelessWidget {
  const _Kotak({
    required this.warna,
    required this.lengkung,
    required this.jarak,
    required this.tulisan,
    required this.child,
    this.tinggi = 0,
  });

  final Color warna;
  final double lengkung;
  final double tinggi;
  final EdgeInsets jarak;
  final TextStyle tulisan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: tinggi),
      padding: jarak,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(lengkung),
      ),
      child: DefaultTextStyle(style: tulisan, child: child),
    );
  }
}

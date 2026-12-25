import 'package:material_ui/material_ui.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'ikon.dart';

/// Halaman di menu bawah. Yang layarnya belum ada tidak ditampilkan.
enum HalamanUtama {
  beranda('Beranda', GambarIkon.beranda),
  jalur('Jalur', GambarIkon.jalur),
  latihan('Latihan', GambarIkon.latihan),
  kosakata('Kosakata', GambarIkon.kosakata);

  const HalamanUtama(this.nama, this.ikon);

  final String nama;
  final GambarIkon ikon;
}

class MenuUtama extends StatelessWidget {
  const MenuUtama({
    super.key,
    required this.halaman,
    required this.dipilih,
    required this.pilih,
  });

  final Iterable<HalamanUtama> halaman;
  final HalamanUtama dipilih;
  final ValueChanged<HalamanUtama> pilih;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Warna.latar,
        border: Border(top: BorderSide(color: Warna.pudar)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 7, 10, 10),
          child: Row(
            children: [
              for (final h in halaman)
                Expanded(
                  child: _Pilihan(
                    h,
                    dipilih: h == dipilih,
                    ketuk: () => pilih(h),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pilihan extends StatelessWidget {
  const _Pilihan(this.halaman, {required this.dipilih, required this.ketuk});

  final HalamanUtama halaman;
  final bool dipilih;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    final warna = dipilih ? Warna.ungu : Warna.tintaRedup;
    return Semantics(
      container: true,
      button: true,
      selected: dipilih,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ketuk,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: dipilih ? Warna.kuning : null,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Ikon(halaman.ikon, ukuran: 22, tebal: 2, warna: warna),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  halaman.nama,
                  style: Huruf.label.copyWith(
                    color: warna,
                    fontWeight: dipilih ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'tombol.dart';

/// Letak layar di dalam satu sesi belajar, misalnya bagian 1 dari 5.
typedef LetakBagian = ({int ke, int dari});

/// Baris paling atas di layar pelajaran: keluar, kemajuan, dan satu pintasan.
class KepalaPelajaran extends StatelessWidget {
  const KepalaPelajaran({
    super.key,
    required this.nama,
    required this.bagian,
    required this.keluar,
    required this.pintasan,
    required this.ketukPintasan,
  });

  final String nama;
  final LetakBagian bagian;
  final VoidCallback keluar;
  final String pintasan;
  final VoidCallback ketukPintasan;

  @override
  Widget build(BuildContext context) {
    // Baris ini tidak bisa dilipat, jadi pembesaran hurufnya dibatasi.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 18, 20, 6),
        child: Row(
          spacing: 8,
          children: [
            TombolSilang(nama: 'Keluar dari pelajaran', ketuk: keluar),
            Text(
              nama,
              style: Huruf.keterangan.copyWith(
                color: Warna.ungu,
                fontWeight: FontWeight.w600,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: _Kemajuan(bagian),
              ),
            ),
            TombolTeks(pintasan, ketuk: ketukPintasan),
          ],
        ),
      ),
    );
  }
}

class _Kemajuan extends StatelessWidget {
  const _Kemajuan(this.bagian);

  final LetakBagian bagian;

  @override
  Widget build(BuildContext context) {
    final (:ke, :dari) = bagian;
    return Semantics(
      label: 'Bagian $ke dari $dari',
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          spacing: 5,
          children: [
            for (var i = 1; i <= dari; i++)
              Container(
                width: i == ke ? 22 : 10,
                height: 10,
                decoration: BoxDecoration(
                  color: i <= ke ? Warna.kuning : Warna.pudar,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

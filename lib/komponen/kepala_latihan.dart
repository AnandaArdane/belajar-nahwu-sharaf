import 'package:flutter/widgets.dart';

import '../gaya/warna.dart';
import 'label_materi.dart';
import 'tombol.dart';

/// Baris paling atas di layar latihan: keluar dan kemajuan.
class KepalaLatihan extends StatelessWidget {
  const KepalaLatihan({
    super.key,
    this.materi,
    required this.nama,
    required this.maju,
    required this.dari,
    required this.keluar,
    this.ungu = false,
  });

  /// Lihat [LabelMateri.nama].
  final String? materi;

  /// Yang dihitung, untuk pembaca layar, misalnya "Latihan".
  final String nama;
  final int maju;
  final int dari;
  final VoidCallback keluar;

  /// Di atas latar ungu, lihat `Latihan.kepalaUngu`.
  final bool ungu;

  @override
  Widget build(BuildContext context) {
    // Baris ini tidak bisa digulir, jadi pembesaran hurufnya dibatasi.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 18, 20, 6),
        child: Row(
          spacing: 10,
          children: [
            TombolSilang(
              nama: 'Keluar dari latihan',
              ketuk: keluar,
              warna: ungu ? Warna.latar : Warna.ungu,
            ),
            Expanded(
              child: LabelMateri(
                materi,
                warna: ungu ? Warna.latar : Warna.ungu,
                kemajuan: Semantics(
                  label: '$nama $maju dari $dari',
                  child: Row(
                    spacing: 5,
                    children: [
                      for (var i = 0; i < dari; i++)
                        Expanded(
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: i < maju
                                  ? Warna.kuning
                                  : ungu
                                  ? Warna.unguSedang
                                  : Warna.pudar,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

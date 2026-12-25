import 'package:flutter/widgets.dart';

import '../gaya/warna.dart';
import 'tombol.dart';

/// Baris paling atas di layar latihan: keluar dan kemajuan.
class KepalaLatihan extends StatelessWidget {
  const KepalaLatihan({
    super.key,
    required this.nama,
    required this.maju,
    required this.dari,
    required this.keluar,
  });

  /// Yang dihitung, untuk pembaca layar, misalnya "Latihan".
  final String nama;
  final int maju;
  final int dari;
  final VoidCallback keluar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 18, 20, 6),
      child: Row(
        spacing: 10,
        children: [
          TombolSilang(nama: 'Keluar dari latihan', ketuk: keluar),
          Expanded(
            child: Semantics(
              label: '$nama $maju dari $dari',
              child: Row(
                spacing: 5,
                children: [
                  for (var i = 0; i < dari; i++)
                    Expanded(
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: i < maju ? Warna.kuning : Warna.pudar,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

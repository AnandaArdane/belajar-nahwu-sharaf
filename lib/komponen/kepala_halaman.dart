import 'package:material_ui/material_ui.dart';

import '../gaya/huruf.dart';
import 'ikon.dart';
import 'tombol.dart';

/// Judul halaman dengan tombol kembali di kirinya.
class KepalaHalaman extends StatelessWidget {
  const KepalaHalaman(this.judul, {super.key});

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 18, 20, 0),
      child: Row(
        spacing: 4,
        children: [
          TombolPolos(
            GambarIkon.panahKiri,
            nama: 'Kembali',
            ketuk: () => Navigator.pop(context),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(judul, style: Huruf.judulLayar),
            ),
          ),
        ],
      ),
    );
  }
}

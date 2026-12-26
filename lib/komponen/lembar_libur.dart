import 'package:flutter/widgets.dart';

import '../gaya/huruf.dart';
import 'lembar.dart';
import 'pekan_ini.dart';

/// Menanyakan hari libur, lalu memanggil [simpan]. Kosong berarti tanpa hari
/// libur.
Future<void> bukaLembarLibur(
  BuildContext context, {
  required int? sekarang,
  required ValueChanged<int?> simpan,
}) => bukaLembar(context, _LembarLibur(sekarang, simpan));

class _LembarLibur extends StatefulWidget {
  const _LembarLibur(this.sekarang, this.simpan);

  final int? sekarang;
  final ValueChanged<int?> simpan;

  @override
  State<_LembarLibur> createState() => _LembarLiburState();
}

class _LembarLiburState extends State<_LembarLibur> {
  late int? _pilih = widget.sekarang;

  static const _kolom = 4;

  /// Hari Senin sampai Ahad, lalu tanpa hari libur.
  static const List<int?> _pilihan = [1, 2, 3, 4, 5, 6, 7, null];

  @override
  Widget build(BuildContext context) {
    return IsiLembar(
      judul: 'Mau libur hari apa?',
      keterangan:
          'Runtutanmu tidak putus kalau tidak belajar di hari itu. '
          'Kalau tetap belajar, harinya tetap dicatat.',
      teksSimpan: 'Simpan',
      simpan: () => widget.simpan(_pilih),
      child: Column(
        spacing: 8,
        children: [
          for (var i = 0; i < _pilihan.length; i += _kolom)
            Row(
              spacing: 8,
              children: [
                for (final hari in _pilihan.sublist(i, i + _kolom))
                  Expanded(
                    child: PilihanLembar(
                      dipilih: hari == _pilih,
                      ketuk: () => setState(() => _pilih = hari),
                      jarak: 3,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          hari == null ? 'Tanpa' : namaHari(hari),
                          style: Huruf.keterangan.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

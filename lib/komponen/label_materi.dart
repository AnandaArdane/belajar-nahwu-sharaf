import 'package:flutter/widgets.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';

/// Nama materi yang sedang dipelajari, di atas garis kemajuannya.
class LabelMateri extends StatelessWidget {
  const LabelMateri(
    this.nama, {
    super.key,
    this.warna = Warna.ungu,
    required this.kemajuan,
  });

  /// Misalnya "Tanda isim". Kosong kalau soalnya tidak dari satu materi.
  final String? nama;
  final Color warna;
  final Widget kemajuan;

  @override
  Widget build(BuildContext context) {
    final nama = this.nama;
    if (nama == null) return kemajuan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Text(
          nama,
          style: Huruf.kecil.copyWith(
            color: warna,
            height: 18 / 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        kemajuan,
      ],
    );
  }
}

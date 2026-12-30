import 'package:flutter/widgets.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';

/// Nama materi yang sedang dipelajari, di atas garis kemajuannya.
class LabelMateri extends StatelessWidget {
  const LabelMateri(
    this.nama, {
    super.key,
    this.warna = Warna.ungu,
    this.jarak = 6,
    required this.kemajuan,
  });

  /// Misalnya "Tanda isim". Kosong kalau soalnya tidak dari satu materi.
  final String? nama;
  final Color warna;
  final Widget kemajuan;

  /// Jarak nama ke [kemajuan].
  final double jarak;

  @override
  Widget build(BuildContext context) {
    final nama = this.nama;
    if (nama == null) return kemajuan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: jarak,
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

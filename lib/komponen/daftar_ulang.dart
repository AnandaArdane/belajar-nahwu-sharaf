import 'package:flutter/widgets.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'teks_arab.dart';

/// Misalnya "Tanda ال" atau "3 hari lagi", dengan kata-katanya.
typedef BarisUlang = ({String nama, List<String> kata});

/// Kotak berjudul di layar ungu.
class KotakHasil extends StatelessWidget {
  const KotakHasil({super.key, required this.judul, required this.isi});

  final String judul;
  final Widget isi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
      decoration: const BoxDecoration(
        color: Warna.unguSedang,
        borderRadius: BorderRadius.all(Radius.circular(22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              judul,
              style: Huruf.tombol.copyWith(color: Warna.latar),
            ),
          ),
          isi,
        ],
      ),
    );
  }
}

/// Kotak di layar ungu berisi kata yang akan muncul lagi.
class DaftarUlang extends StatelessWidget {
  const DaftarUlang(
    this.judul,
    this.baris, {
    super.key,
    this.tinggi = 72,
    this.terbanyak,
  });

  final String judul;
  final List<BarisUlang> baris;

  /// Tinggi baris paling kecil.
  final double tinggi;

  /// Paling banyak kata yang ditulis di satu baris. Sisanya menjadi "…".
  final int? terbanyak;

  @override
  Widget build(BuildContext context) {
    return KotakHasil(
      judul: judul,
      isi: Table(
        // Namanya selebar isinya, tetapi menyisakan ruang untuk katanya.
        columnWidths: const {
          0: MinColumnWidth(IntrinsicColumnWidth(), FractionColumnWidth(0.6)),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (final (i, b) in baris.indexed)
            TableRow(
              decoration: i == 0
                  ? null
                  : const BoxDecoration(
                      border: Border(top: BorderSide(color: Warna.ungu)),
                    ),
              children: [
                Padding(
                  // Tanpa jarak bawah, pembulatan tinggi baris menurunkannya.
                  padding: EdgeInsets.only(
                    top: i == 0 ? 0 : 1,
                    right: 14,
                    bottom: 2,
                  ),
                  child: Text(
                    b.nama,
                    style: Huruf.isi.copyWith(color: Warna.latar),
                  ),
                ),
                Container(
                  // Garisnya menambah tinggi baris, sama dengan di desain.
                  constraints: BoxConstraints(
                    minHeight: i == 0 ? tinggi : tinggi + 1,
                  ),
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 1),
                  alignment: Alignment.centerRight,
                  child: _kata(b.kata),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _kata(List<String> kata) {
    final tampil = kata.take(terbanyak ?? kata.length);
    TextSpan tulisan(String teks) => susunTeksArab(
      [PotonganArab(teks)],
      ukuran: 22,
      tinggi: 1.8,
      tebal: HurufArab.untuk(teks) == HurufArab.readexPro
          ? FontWeight.w500
          : FontWeight.w600,
      warna: Warna.latar,
    );
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, teks) in tampil.indexed) ...[
            if (i > 0) tulisan('، '),
            tulisan(teks),
          ],
          if (tampil.length < kata.length) tulisan('، …'),
        ],
      ),
      // Akhir baris teks Arab ada di kiri, sedangkan di desain ratanya ke kanan.
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      locale: const Locale('ar'),
    );
  }
}

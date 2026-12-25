import 'package:flutter/widgets.dart';

import '../data/tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'ikon.dart';
import 'lembar.dart';

/// Menanyakan bagian mana yang meragukan, lalu menyimpannya.
Future<void> bukaLembarTandai(BuildContext context, SoalDitandai soal) =>
    bukaLembar(context, _LembarTandai(soal));

class _LembarTandai extends StatefulWidget {
  const _LembarTandai(this.soal);

  final SoalDitandai soal;

  @override
  State<_LembarTandai> createState() => _LembarTandaiState();
}

class _LembarTandaiState extends State<_LembarTandai> {
  late AlasanTanda? _pilih = widget.soal.alasan;

  @override
  Widget build(BuildContext context) {
    return IsiLembar(
      judul: 'Apa yang meragukan?',
      keterangan: 'Soal ini masuk ke daftarmu supaya bisa diperiksa.',
      teksSimpan: 'Tandai',
      simpan: switch (_pilih) {
        final alasan? => () => widget.soal.tandai(alasan),
        null => null,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final a in AlasanTanda.values)
            PilihanLembar(
              dipilih: a == _pilih,
              ketuk: () => setState(() => _pilih = a),
              child: Row(
                children: [
                  Expanded(
                    // Pembulatan tinggi baris menurunkan tulisannya dari desain.
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        a.teks,
                        style: Huruf.isi.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  if (a == _pilih)
                    const Ikon(
                      GambarIkon.centang,
                      ukuran: 18,
                      tebal: 3.5,
                      warna: Warna.ungu,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'ikon.dart';
import 'tombol.dart';

/// Menanyakan bagian mana yang meragukan, lalu menyimpannya.
Future<void> bukaLembarTandai(BuildContext context, SoalDitandai soal) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: Warna.tirai,
      barrierLabel: 'Batal',
      backgroundColor: Warna.latar,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (context) => _LembarTandai(soal),
    );

class _LembarTandai extends StatefulWidget {
  const _LembarTandai(this.soal);

  final SoalDitandai soal;

  @override
  State<_LembarTandai> createState() => _LembarTandaiState();
}

class _LembarTandaiState extends State<_LembarTandai> {
  late AlasanTanda? _pilih = widget.soal.alasan;

  void _simpan() {
    widget.soal.tandai(_pilih!);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Apa yang meragukan?',
                    style: Huruf.judulBagian,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Soal ini masuk ke daftarmu supaya bisa diperiksa.',
                  style: Huruf.keterangan.copyWith(color: Warna.tintaRedup),
                ),
                const SizedBox(height: 14),
                for (final (i, a) in AlasanTanda.values.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _Pilihan(
                    a.teks,
                    dipilih: a == _pilih,
                    ketuk: () => setState(() => _pilih = a),
                  ),
                ],
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Row(
              spacing: 10,
              children: [
                // Garis tepi di desain menambah lebar tombol pertama.
                Expanded(
                  flex: 172,
                  child: Tombol(
                    'Batal',
                    gaya: GayaTombol.garis,
                    ketuk: () => Navigator.pop(context),
                  ),
                ),
                Expanded(
                  flex: 168,
                  child: Tombol(
                    'Tandai',
                    ketuk: _pilih == null ? null : _simpan,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Pilihan extends StatelessWidget {
  const _Pilihan(this.teks, {required this.dipilih, required this.ketuk});

  final String teks;
  final bool dipilih;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: dipilih,
      child: Material(
        color: dipilih ? Warna.kuning : Warna.lembut,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: dipilih
              ? const BorderSide(color: Warna.ungu, width: 3)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ketuk,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 3),
            child: Row(
              children: [
                Expanded(
                  // Pembulatan tinggi baris menurunkan tulisannya dari desain.
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      teks,
                      style: Huruf.isi.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                if (dipilih)
                  const Ikon(
                    GambarIkon.centang,
                    ukuran: 18,
                    tebal: 3.5,
                    warna: Warna.ungu,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

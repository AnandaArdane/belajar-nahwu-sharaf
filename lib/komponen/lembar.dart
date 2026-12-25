import 'package:material_ui/material_ui.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'tombol.dart';

/// Lembar putih yang naik dari bawah layar, di atas tirai gelap.
Future<void> bukaLembar(BuildContext context, Widget isi) =>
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
      builder: (context) => isi,
    );

/// Isi [bukaLembar]: satu pertanyaan, pilihannya, dan tombol untuk
/// menyimpannya.
class IsiLembar extends StatelessWidget {
  const IsiLembar({
    super.key,
    required this.judul,
    required this.keterangan,
    required this.teksSimpan,
    required this.simpan,
    required this.child,
  });

  final String judul;
  final String keterangan;
  final String teksSimpan;

  /// Lembarnya ditutup sesudahnya. Kosong selama belum ada yang dipilih.
  final VoidCallback? simpan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final simpan = this.simpan;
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
                  child: Text(judul, style: Huruf.judulBagian),
                ),
                const SizedBox(height: 4),
                Text(
                  keterangan,
                  style: Huruf.keterangan.copyWith(color: Warna.tintaRedup),
                ),
                const SizedBox(height: 14),
                child,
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
                    teksSimpan,
                    ketuk: simpan == null
                        ? null
                        : () {
                            simpan();
                            Navigator.pop(context);
                          },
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

/// Satu pilihan di [IsiLembar]. Hanya satu yang bisa [dipilih].
class PilihanLembar extends StatelessWidget {
  const PilihanLembar({
    super.key,
    required this.dipilih,
    required this.ketuk,
    this.jarak = 19,
    required this.child,
  });

  final bool dipilih;
  final VoidCallback ketuk;

  /// Jarak isinya dari tepi kiri dan kanan.
  final double jarak;
  final Widget child;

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
            padding: EdgeInsets.symmetric(horizontal: jarak, vertical: 3),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

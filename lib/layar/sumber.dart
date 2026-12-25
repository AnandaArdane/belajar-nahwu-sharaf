import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/sumber.dart';
import '../data/tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/ikon.dart';
import '../komponen/kepala_halaman.dart';
import 'tanda.dart';

/// Semua sumber data, dan jalan ke soal yang ditandai.
class LayarSumber extends StatelessWidget {
  const LayarSumber(this.sumber, {super.key, required this.tanda});

  final List<SumberData> sumber;
  final DaftarTanda tanda;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const KepalaHalaman('Sumber data'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                    child: Text(
                      'Teks ayat dan data asli tidak diubah. Penjelasan kaidah '
                      'ditulis untuk aplikasi ini dan belum diperiksa ahli.',
                      style: Huruf.isi.copyWith(color: Warna.tintaRedup),
                    ),
                  ),
                  for (final s in sumber) _BarisSumber(s),
                  const SizedBox(height: 20),
                  const Spacer(),
                  _KeDaftarTanda(tanda),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarisSumber extends StatelessWidget {
  const _BarisSumber(this.sumber);

  final SumberData sumber;

  Future<void> _buka(BuildContext context) async {
    final pesan = ScaffoldMessenger.of(context);
    var terbuka = false;
    try {
      terbuka = await launchUrl(
        sumber.tautan,
        mode: LaunchMode.externalApplication,
      );
    } on Exception catch (galat) {
      debugPrint('Tautan tidak terbuka: $galat');
    }
    if (terbuka) return;
    // Tanpa peramban, alamatnya tetap harus bisa dibaca.
    pesan.showSnackBar(SnackBar(content: Text('Alamatnya: ${sumber.tautan}')));
  }

  @override
  Widget build(BuildContext context) {
    final kecil = Huruf.label.copyWith(
      fontWeight: FontWeight.w400,
      color: Warna.tintaRedup,
    );
    return Semantics(
      container: true,
      link: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _buka(context),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(vertical: 8),
          constraints: const BoxConstraints(minHeight: 76),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Warna.pudar)),
          ),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sumber.isi, style: kecil),
                    Text(
                      sumber.nama,
                      style: Huruf.isi.copyWith(
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(sumber.lisensi, style: kecil),
                  ],
                ),
              ),
              const Ikon(GambarIkon.panahKanan, ukuran: 20, warna: Warna.ungu),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeDaftarTanda extends StatelessWidget {
  const _KeDaftarTanda(this.tanda);

  final DaftarTanda tanda;

  @override
  Widget build(BuildContext context) {
    final gaya = Huruf.isi.copyWith(
      fontWeight: FontWeight.w600,
      color: Warna.ungu,
    );
    return Semantics(
      container: true,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (context) => LayarTanda(tanda)),
        ),
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          constraints: const BoxConstraints(minHeight: 72),
          decoration: BoxDecoration(
            color: Warna.lembut,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            spacing: 12,
            children: [
              const Ikon(GambarIkon.bendera, tebal: 2, warna: Warna.ungu),
              // Tanpa jarak bawah ini, pembulatan tinggi baris menurunkannya.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text('Soal yang kamu tandai', style: gaya),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: ListenableBuilder(
                  listenable: tanda,
                  builder: (context, _) => Text('${tanda.jumlah}', style: gaya),
                ),
              ),
              const Ikon(GambarIkon.panahKanan, ukuran: 20, warna: Warna.ungu),
            ],
          ),
        ),
      ),
    );
  }
}

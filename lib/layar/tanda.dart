import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/ikon.dart';
import '../komponen/kepala_halaman.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';

/// Soal yang ditandai pengguna, untuk disalin dan dikirim sendiri.
class LayarTanda extends StatefulWidget {
  const LayarTanda(this.tanda, {super.key});

  final DaftarTanda tanda;

  @override
  State<LayarTanda> createState() => _LayarTandaState();
}

class _LayarTandaState extends State<LayarTanda> {
  bool _disalin = false;

  Future<void> _salin() async {
    await Clipboard.setData(ClipboardData(text: widget.tanda.salinan));
    if (mounted) setState(() => _disalin = true);
  }

  void _hapus(Tanda tanda) {
    setState(() => _disalin = false);
    widget.tanda.hapus(tanda.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.tanda,
          builder: (context, _) {
            final semua = widget.tanda.semua;
            return semua.isEmpty ? const _Kosong() : _daftar(semua);
          },
        ),
      ),
    );
  }

  Widget _daftar(List<Tanda> semua) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: KepalaHalaman('Soal yang kamu tandai'),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Text(
                  'Salin daftarnya, lalu kirim ke pembuat aplikasi. Tidak ada '
                  'yang terkirim otomatis.',
                  style: Huruf.isi.copyWith(color: Warna.tintaRedup),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: semua.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _BarisTanda(
                  semua[i],
                  key: ValueKey(semua[i].id),
                  hapus: () => _hapus(semua[i]),
                ),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: _disalin
            ? const _SudahDisalin()
            : Tombol('Salin semua', ketuk: _salin),
      ),
    ],
  );
}

class _BarisTanda extends StatelessWidget {
  const _BarisTanda(this.tanda, {super.key, required this.hapus});

  final Tanda tanda;
  final VoidCallback hapus;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.fromLTRB(18, 6, 4, 6),
      decoration: BoxDecoration(
        color: Warna.lembut,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tanda.alasan.teks,
                  style: Huruf.isi.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  tanda.asal,
                  style: Huruf.kecil.copyWith(color: Warna.tintaRedup),
                ),
              ],
            ),
          ),
          // Mengecil kalau katanya panjang, supaya keterangannya tetap muat.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.35,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: TeksArab(
                [PotonganArab(tanda.kata)],
                ukuran: 30,
                tinggi: 1.75,
                warna: Warna.tinta,
              ),
            ),
          ),
          TombolPolos(
            GambarIkon.silang,
            nama: 'Hapus tanda ${tanda.kata}',
            ukuran: 20,
            ketuk: hapus,
          ),
        ],
      ),
    );
  }
}

class _SudahDisalin extends StatelessWidget {
  const _SudahDisalin();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Warna.kuning,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            const Ikon(
              GambarIkon.centang,
              ukuran: 18,
              tebal: 3.5,
              warna: Warna.ungu,
            ),
            Flexible(
              child: Text(
                'Sudah disalin',
                style: Huruf.tombol.copyWith(color: Warna.ungu),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: KepalaHalaman('Soal yang kamu tandai')),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            // Daftar kosong di desain masih menyisakan jaraknya di atas.
            padding: const EdgeInsets.fromLTRB(40, 14, 40, 60),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Ikon(
                  GambarIkon.bendera,
                  ukuran: 48,
                  tebal: 2,
                  warna: Warna.ungu,
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    'Belum ada yang ditandai',
                    textAlign: TextAlign.center,
                    style: Huruf.judulKecil.copyWith(color: Warna.ungu),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Kalau ada soal yang meragukan, ketuk Tandai setelah '
                  'menjawabnya.',
                  textAlign: TextAlign.center,
                  style: Huruf.isi,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

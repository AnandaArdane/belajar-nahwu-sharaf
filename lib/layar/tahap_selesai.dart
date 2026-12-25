import 'package:material_ui/material_ui.dart';

import '../data/sesi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kepala_ungu.dart';
import '../komponen/teks_menyala.dart';
import '../komponen/tombol.dart';

/// Hasil penutup tahap: ayatnya, kata yang sudah diartikan, dan artinya.
class LayarTahapSelesai extends StatelessWidget {
  const LayarTahapSelesai(
    this.penutup, {
    super.key,
    required this.lanjut,
    required this.selesai,
  });

  final Penutup penutup;

  /// Nomor tahap berikutnya. Kosong kalau tidak ada.
  final int? lanjut;
  final VoidCallback selesai;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: gayaBarUngu,
      child: Scaffold(
        backgroundColor: Warna.ungu,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 45, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text.rich(
                          TextSpan(
                            text: 'Tahap ${penutup.tahap}\n',
                            children: const [
                              TextSpan(
                                text: 'selesai',
                                style: TextStyle(color: Warna.kuning),
                              ),
                            ],
                          ),
                          style: Huruf.judulLayar.copyWith(
                            fontSize: 34,
                            height: 1.1,
                            color: Warna.latar,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        penutup.isi,
                        style: Huruf.isi.copyWith(color: Warna.latar),
                      ),
                      const SizedBox(height: 16),
                      for (final (i, a) in penutup.ayat.indexed) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _Ayat(a),
                      ],
                      const SizedBox(height: 14),
                      const Spacer(),
                      Tombol(
                        lanjut == null ? 'Selesai' : 'Buka Tahap $lanjut',
                        gaya: GayaTombol.maju,
                        ketuk: selesai,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ayat extends StatelessWidget {
  const _Ayat(this.ayat);

  final AyatHasil ayat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      decoration: const BoxDecoration(
        color: Warna.unguSedang,
        borderRadius: BorderRadius.all(Radius.circular(22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TeksMenyala(
            ayat.kata,
            menyala: ayat.menyala,
            ukuran: 27,
            tinggi: 1.9,
            tebal: FontWeight.w600,
            rata: TextAlign.start,
          ),
          const SizedBox(height: 2),
          Text(ayat.arti, style: Huruf.keterangan.copyWith(color: Warna.latar)),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'kepala_ungu.dart';
import 'tombol.dart';

/// Hasil di latar ungu: judul besar, satu kalimat, kotak isinya, lalu
/// tombolnya. Dipakai ulangan dan putaran latihan.
class HalamanHasil extends StatelessWidget {
  const HalamanHasil({
    super.key,
    required this.judul,
    required this.kuning,
    required this.isi,
    this.daftar,
    required this.tombol,
  });

  final String judul;

  /// Baris kedua judulnya.
  final String kuning;
  final String isi;
  final Widget? daftar;

  /// Tombol di bawah layar, dari atas ke bawah.
  final List<Tombol> tombol;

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
                            text: '$judul\n',
                            children: [
                              TextSpan(
                                text: kuning,
                                style: const TextStyle(color: Warna.kuning),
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
                      Text(isi, style: Huruf.isi.copyWith(color: Warna.latar)),
                      // Di desain 20. Flutter membulatkan tinggi baris di atasnya.
                      const SizedBox(height: 19),
                      ?daftar,
                      const SizedBox(height: 14),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: tombol,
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

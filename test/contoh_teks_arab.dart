import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:flutter/widgets.dart';

const _tinta = Color(0xFF2A0D33);
const _sorot = Color(0xFFB8400A);

/// Halaman uji untuk tes golden dan percobaan di ponsel, bukan layar aplikasi.
/// Isinya dari `test/data/teks_arab.json`.
class ContohTeksArab extends StatelessWidget {
  const ContohTeksArab(this.data, {super.key});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle(
      style: const TextStyle(
        fontFamily: 'Readex Pro',
        fontSize: 15,
        height: 1.5,
        color: _tinta,
      ),
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Judul('Hurufnya tetap bersambung?'),
              for (final d in data['diwarnai'] as List)
                _Baris(
                  keterangan: d['sumber'],
                  potongan: [
                    for (final (i, teks) in (d['potongan'] as List).indexed)
                      if (teks != '')
                        PotonganArab(teks, warna: i == 1 ? _sorot : null),
                  ],
                  huruf: d['huruf'] == null
                      ? null
                      : HurufArab.values.byName(d['huruf']),
                ),
              const SizedBox(height: 16),
              const _Judul('Semua harakatnya terbaca?'),
              for (final d in data['harakat'] as List)
                _Baris(
                  keterangan: d['tanda'],
                  potongan: [PotonganArab(d['kata'])],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  const _Judul(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) => Text(
    teks,
    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
  );
}

class _Baris extends StatelessWidget {
  const _Baris({required this.keterangan, required this.potongan, this.huruf});

  final String keterangan;
  final List<PotonganArab> potongan;
  final HurufArab? huruf;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(keterangan)),
      TeksArab(potongan, ukuran: 44, tinggi: 2, huruf: huruf),
    ],
  );
}

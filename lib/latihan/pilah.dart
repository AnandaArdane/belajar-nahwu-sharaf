import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kerangka_panel.dart';
import '../komponen/kerangka_ungu.dart';
import '../komponen/teks_arab.dart';
import 'latihan.dart';

/// Memilih jenis kata yang menyala: isim, fi'il, atau huruf.
class LatihanPilah extends Latihan {
  const LatihanPilah._(this.judul, this._pilihan, this._soal);

  factory LatihanPilah.baca(Json json, Materi materi) => LatihanPilah._(
    json['judul'],
    [
      for (final jenis in _bentuk.keys)
        (
          jenis: jenis,
          nama: materi.syarat('jenis=${jenis.name}'),
          padanan: materi.padanan('jenis=${jenis.name}'),
        ),
    ],
    [for (final Json s in json['soal']) _Soal.baca(s, materi)],
  );

  final String judul;
  final List<_Pilihan> _pilihan;
  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  @override
  String kataSoal(int soal) => _soal[soal].kata.teks;

  @override
  String namaSoal(int soal) => judul;

  @override
  bool get kepalaUngu => true;

  @override
  Widget tampilkan(int soal, Giliran giliran) => _SoalPilah(
    judul: judul,
    pilihan: _pilihan,
    soal: _soal[soal],
    // Di putaran, nomornya di latihan asalnya tidak berarti apa-apa.
    petunjuk: giliran.putaran
        ? 'Ketuk bentuk yang sesuai.'
        : 'Ketuk bentuk yang sesuai. Soal ${soal + 1} dari ${_soal.length}.',
    giliran: giliran,
  );
}

/// Bentuk setiap jenis kata, menurut urutannya di layar.
const _bentuk = {
  JenisKartu.isim: BoxDecoration(
    color: Warna.isim,
    borderRadius: BorderRadius.all(Radius.circular(16)),
  ),
  JenisKartu.fiil: BoxDecoration(color: Warna.fiil, shape: BoxShape.circle),
  JenisKartu.huruf: BoxDecoration(
    color: Warna.huruf,
    borderRadius: BorderRadius.all(Radius.circular(14)),
  ),
};

/// [padanan] adalah sebutan yang lebih umum, misalnya "kata benda".
typedef _Pilihan = ({JenisKartu jenis, String nama, String padanan});

class _Soal {
  const _Soal({
    required this.id,
    required this.kata,
    required this.jawab,
    required this.alasan,
  });

  factory _Soal.baca(Json json, Materi materi) {
    final jawab = JenisKartu.values.byName(json['jawab']);
    // Tanpa ini, soalnya tidak akan pernah bisa dijawab benar.
    if (!_bentuk.containsKey(jawab)) {
      throw FormatException('Jawaban ${json['id']} bukan jenis kata');
    }
    return _Soal(
      id: json['id'],
      kata: KataArab.baca(json['kata'], materi),
      jawab: jawab,
      alasan: json['alasan'],
    );
  }

  final String id;

  /// Yang menyala adalah bagian yang ditandai, atau seluruhnya kalau katanya
  /// tidak dipotong.
  final KataArab kata;
  final JenisKartu jawab;
  final String alasan;
}

class _SoalPilah extends StatefulWidget {
  const _SoalPilah({
    required this.judul,
    required this.pilihan,
    required this.soal,
    required this.petunjuk,
    required this.giliran,
  });

  final String judul;
  final List<_Pilihan> pilihan;
  final _Soal soal;
  final String petunjuk;
  final Giliran giliran;

  @override
  State<_SoalPilah> createState() => _SoalPilahState();
}

class _SoalPilahState extends State<_SoalPilah> {
  JenisKartu? _dipilih;

  bool get _benar => _dipilih == widget.soal.jawab;

  void _jawab(JenisKartu jenis) {
    setState(() => _dipilih = jenis);
    widget.giliran.jawab(benar: _benar);
  }

  @override
  Widget build(BuildContext context) {
    final _SoalPilah(:judul, :pilihan, :soal, :petunjuk, :giliran) = widget;
    final akhir = giliran.teksAkhir;
    return KerangkaUngu(
      judul: TextSpan(text: judul),
      tinggiKepala: 400,
      tinggiPanel: 212,
      soal: _KataMenyala(soal.kata),
      isi: Padding(
        padding: const EdgeInsets.fromLTRB(14, 30, 14, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in pilihan)
              Expanded(
                child: _Bentuk(
                  p,
                  dipilih: p.jenis == _dipilih,
                  // Jawabannya tetap terang, dan pilihan yang keliru setengah
                  // redup supaya masih dikenali.
                  terang: _dipilih == null || p.jenis == soal.jawab
                      ? 1
                      : p.jenis == _dipilih
                      ? 0.55
                      : 0.25,
                  ketuk: _dipilih == null ? () => _jawab(p.jenis) : null,
                ),
              ),
          ],
        ),
      ),
      panel: _dipilih == null
          ? PetunjukPolos(giliran.petunjuk(petunjuk))
          : PanelHasil(
              judul: _benar ? 'Benar' : 'Belum tepat',
              pembuka:
                  '${pilihan.firstWhere((p) => p.jenis == soal.jawab).nama}.',
              isi: _benar
                  ? soal.alasan
                  : '${soal.alasan}${giliran.kalimatUlang}',
              benar: _benar,
              tandai: giliran.tandai,
              ulang: giliran.ulang,
              teksLanjut: giliran.terakhir && _benar && akhir != null
                  ? akhir
                  : 'Lanjut',
              lanjut: giliran.lanjut,
            ),
    );
  }
}

class _KataMenyala extends StatelessWidget {
  const _KataMenyala(this.kata);

  final KataArab kata;

  @override
  Widget build(BuildContext context) {
    final KataArab(:bagian, :tandai, :surah, :ayat) = kata;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Mengecil kalau lebih lebar dari layarnya. Tidak ikut membesar dengan
        // huruf ponselnya, supaya pilihannya tetap terlihat.
        MediaQuery.withNoTextScaling(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: TeksArab(
              [
                for (final (i, teks) in bagian.indexed)
                  PotonganArab(
                    teks,
                    warna: tandai.isEmpty || tandai.contains(i)
                        ? Warna.kuning
                        : Warna.garisPudar,
                  ),
              ],
              ukuran: 87,
              tinggi: 1.75,
            ),
          ),
        ),
        // Tinggi baris yang dibulatkan Flutter menurunkan katanya 2 px.
        const SizedBox(height: 2),
        Text(
          '$surah ayat $ayat',
          textAlign: TextAlign.center,
          style: Huruf.kecil.copyWith(color: Warna.terangRedup),
        ),
        const SizedBox(height: 2),
      ],
    );
  }
}

/// Satu jenis kata dengan bentuknya sendiri, supaya tidak dibedakan hanya dari
/// warnanya.
class _Bentuk extends StatelessWidget {
  const _Bentuk(
    this.pilihan, {
    required this.dipilih,
    required this.terang,
    required this.ketuk,
  });

  final _Pilihan pilihan;
  final bool dipilih;
  final double terang;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) {
    final (:jenis, :nama, :padanan) = pilihan;
    Widget latar = DecoratedBox(decoration: _bentuk[jenis]!);
    if (jenis == JenisKartu.huruf) {
      latar = Transform.rotate(
        angle: pi / 4,
        child: Transform.scale(scale: 0.76, child: latar),
      );
    }
    return Semantics(
      container: true,
      button: true,
      enabled: ketuk != null,
      selected: dipilih,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ketuk,
        child: Opacity(
          opacity: terang,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              spacing: 8,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 108),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        latar,
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              nama,
                              style: Huruf.tombol.copyWith(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: jenis.tulisan,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  padanan,
                  textAlign: TextAlign.center,
                  style: Huruf.kecil.copyWith(color: Warna.tintaRedup),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

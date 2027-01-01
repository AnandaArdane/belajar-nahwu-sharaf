import 'package:material_ui/material_ui.dart';

import '../data/ayat.dart';
import '../data/isian.dart';
import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kerangka_panel.dart';
import '../komponen/kerangka_ungu.dart';
import '../komponen/teks_arab.dart';
import '../komponen/teks_menyala.dart';
import 'latihan.dart';

/// “Kenapa harakatnya begitu?”: memilih alasan harakat akhir satu isim di dalam
/// ayatnya.
class LatihanKenapa extends Latihan {
  const LatihanKenapa._(this._soal);

  factory LatihanKenapa.baca(Json json, Materi materi) => LatihanKenapa._([
    for (final Json s in json['soal'])
      _Soal.baca(s, materi, judul: json['judul']),
  ]);

  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  @override
  String kataSoal(int soal) => _soal[soal].kata;

  @override
  String namaSoal(int soal) => _soal[soal].judul;

  @override
  bool get kepalaUngu => true;

  @override
  Widget tampilkan(int soal, Giliran giliran) =>
      _SoalKenapa(_soal[soal], giliran);
}

/// Setiap harakat dan tanwinnya. Sama dengan `HARAKAT` di
/// `alat/pelajaran/kenapa.mjs`.
const _namaHarakat = {
  '\u064F': 'dhammah',
  '\u064C': 'dhammah',
  '\u064E': 'fathah',
  '\u064B': 'fathah',
  '\u0650': 'kasrah',
  '\u064D': 'kasrah',
};

class _Soal {
  const _Soal({
    required this.id,
    required this.judul,
    required this.kata,
    required this.harakat,
    required this.ayat,
    required this.nyala,
    required this.pilihan,
    required this.kunci,
    required this.petunjuk,
    required this.alasan,
    required this.kaidah,
  });

  factory _Soal.baca(Json json, Materi materi, {required String judul}) {
    final data = KataArab.baca(json['kata'], materi);
    final harakat = [
      for (final i in data.tandai)
        ...data.bagian[i].split('').where(_namaHarakat.containsKey),
    ];
    final ayat = Ayat.baca(json['ayat'], materi);
    final nyala = [for (var i = 0; i < ayat.kata.length; i++) ayat.lokasi(i)]
        .indexOf(json['kata']['lokasi']);
    final pilihan = [...json['pilihan']].cast<String>();
    final int kunci = json['jawab'];
    if (harakat.length != 1 || nyala < 0 || kunci >= pilihan.length) {
      throw FormatException('Kata atau jawaban ${json['id']} salah');
    }
    final isian = {'kata': data.teks};
    return _Soal(
      id: json['id'],
      judul: isiKalimat(judul, {'harakat': _namaHarakat[harakat.single]!}),
      kata: data.teks,
      harakat: harakat.single,
      ayat: ayat,
      nyala: nyala,
      pilihan: [for (final p in pilihan) 'Karena ${materi.sebutanSyarat(p)}'],
      kunci: kunci,
      petunjuk: isiKalimat(json['petunjuk'], isian),
      alasan: isiKalimat(json['alasan'], isian),
      kaidah: materi.kaidah(pilihan[kunci]),
    );
  }

  final String id;

  /// Misalnya "Kenapa akhirnya dhammah?".
  final String judul;
  final String kata;

  /// Harakat akhir isimnya, tanpa hurufnya.
  final String harakat;
  final Ayat ayat;

  /// Nomor [kata] di [ayat], mulai dari 0.
  final int nyala;
  final List<String> pilihan;

  /// Nomor pilihan yang benar, mulai dari 0.
  final int kunci;
  final String petunjuk;
  final String alasan;

  /// Kutipan kitabnya, kalau ada.
  final String? kaidah;
}

class _SoalKenapa extends StatefulWidget {
  const _SoalKenapa(this.soal, this.giliran);

  final _Soal soal;
  final Giliran giliran;

  @override
  State<_SoalKenapa> createState() => _SoalKenapaState();
}

class _SoalKenapaState extends State<_SoalKenapa> {
  int? _pilih;

  bool get _benar => _pilih == widget.soal.kunci;

  void _jawab(int i) {
    setState(() => _pilih = i);
    widget.giliran.jawab(benar: _benar);
  }

  @override
  Widget build(BuildContext context) {
    final _SoalKenapa(:soal, :giliran) = widget;
    final dijawab = _pilih != null;
    final akhir = giliran.teksAkhir;
    return KerangkaUngu(
      judul: TextSpan(text: soal.judul),
      tinggiKepala: 378,
      tinggiPanel: 244,
      soal: _KataDiAyat(soal),
      isi: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            for (final (i, teks) in soal.pilihan.indexed)
              _Pilihan(
                teks,
                dipilih: i == _pilih,
                jawabannya: dijawab && i == soal.kunci,
                ketuk: dijawab ? null : () => _jawab(i),
              ),
          ],
        ),
      ),
      panel: !dijawab
          ? PetunjukPolos(
              giliran.petunjuk(soal.petunjuk),
              gayaArab: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            )
          : PanelHasil(
              judul: _benar ? 'Benar' : 'Belum tepat',
              benar: _benar,
              isi: _benar
                  ? soal.alasan
                  : '${soal.alasan}${giliran.kalimatUlang}',
              gayaArab: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
              kaidah: soal.kaidah,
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

/// Ayatnya, lalu katanya dengan harakat akhirnya di dalam lingkaran.
class _KataDiAyat extends StatelessWidget {
  const _KataDiAyat(this.soal);

  final _Soal soal;

  @override
  Widget build(BuildContext context) {
    final _Soal(:kata, :harakat, :ayat, :nyala) = soal;
    return Padding(
      // Di layar pendek, tulisannya tidak menempel di tepi bagian ungu.
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TeksMenyala(
            ayat.kata,
            menyala: {nyala},
            redup: Warna.latar,
            ukuran: 23,
            tinggi: 2,
          ),
          // Mengecil kalau lebih lebar dari layarnya. Tidak ikut membesar dengan
          // huruf ponselnya, supaya pilihannya tetap terlihat.
          MediaQuery.withNoTextScaling(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.rtl,
                spacing: 22,
                children: [
                  TeksArab(
                    [PotonganArab(kata)],
                    ukuran: 67,
                    tinggi: 1.55,
                    warna: Warna.latar,
                  ),
                  ExcludeSemantics(
                    child: Container(
                      width: 84,
                      height: 84,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Warna.kuning,
                        shape: BoxShape.circle,
                      ),
                      child: TeksArab(
                        [PotonganArab('ــ$harakatــ')],
                        ukuran: 44,
                        tinggi: 1,
                        warna: Warna.ungu,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Kasrah di bawah huruf berekor, misalnya رٍ, turun sampai ke tulisan ini.
          if (_namaHarakat[harakat] == 'kasrah') const SizedBox(height: 16),
          Text(
            letakAyat([ayat]),
            textAlign: TextAlign.center,
            style: Huruf.kecil.copyWith(color: Warna.terangRedup),
          ),
        ],
      ),
    );
  }
}

class _Pilihan extends StatelessWidget {
  const _Pilihan(
    this.teks, {
    required this.dipilih,
    required this.jawabannya,
    required this.ketuk,
  });

  final String teks;
  final bool dipilih;

  /// Ditunjukkan setelah soalnya dijawab.
  final bool jawabannya;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      enabled: ketuk != null,
      selected: dipilih,
      hint: jawabannya ? 'Ini jawabannya' : null,
      child: Material(
        color: jawabannya ? Warna.kuning : Warna.lembut,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: dipilih
              ? const BorderSide(color: Warna.ungu, width: 3)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ketuk,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 6),
            alignment: Alignment.centerLeft,
            child: Text(teks, style: Huruf.tombol),
          ),
        ),
      ),
    );
  }
}

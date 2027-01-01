import 'package:material_ui/material_ui.dart';

import '../data/ayat.dart';
import '../data/isian.dart';
import '../data/pelajaran.dart';
import '../gaya/warna.dart';
import '../komponen/kerangka_panel.dart';
import '../komponen/kerangka_ungu.dart';
import '../komponen/teks_arab.dart';
import 'latihan.dart';

/// “Kembar beda”: memilih satu dari dua kata yang tulisannya mirip.
class LatihanKembar extends Latihan {
  const LatihanKembar._(this._judul, this._soal);

  factory LatihanKembar.baca(Json json, Materi materi) => LatihanKembar._(
    isiKalimat(json['judul'], {'syarat': materi.sebutanSyarat(json['syarat'])}),
    [for (final Json s in json['soal']) _Soal.baca(s, materi)],
  );

  /// Misalnya "Mana yang majhul?".
  final String _judul;
  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  @override
  String kataSoal(int soal) => _soal[soal].kata[_soal[soal].kunci];

  @override
  String namaSoal(int soal) => _judul;

  @override
  Widget tampilkan(int soal, Giliran giliran) =>
      _SoalKembar(_judul, _soal[soal], giliran);
}

class _Soal {
  const _Soal({
    required this.id,
    required this.kata,
    required this.kunci,
    required this.letak,
    required this.petunjuk,
    required this.alasan,
  });

  factory _Soal.baca(Json json, Materi materi) {
    final pilihan = [...json['pilihan']].cast<Json>();
    final int kunci = json['jawab'];
    if (pilihan.length != 2 || kunci < 0 || kunci > 1) {
      throw FormatException('Pilihan atau jawaban ${json['id']} salah');
    }
    final kata = [for (final p in pilihan) KataArab.baca(p, materi).teks];
    final isian = {'kata': kata[kunci], 'lain': kata[1 - kunci]};
    return _Soal(
      id: json['id'],
      kata: kata,
      kunci: kunci,
      letak: letakAyat([
        for (final p in pilihan)
          Ayat.baca({
            'lokasi': p['lokasi'],
            'kata': [p['teks']],
          }, materi),
      ]),
      petunjuk: isiKalimat(json['petunjuk'], isian),
      alasan: isiKalimat(json['alasan'], isian),
    );
  }

  final String id;

  /// Kedua kata, dari atas ke bawah.
  final List<String> kata;

  /// Nomor [kata] yang benar, mulai dari 0.
  final int kunci;

  /// Misalnya "al-Ikhlas ayat 3".
  final String letak;
  final String petunjuk;
  final String alasan;
}

class _SoalKembar extends StatefulWidget {
  const _SoalKembar(this.judul, this.soal, this.giliran);

  final String judul;
  final _Soal soal;
  final Giliran giliran;

  @override
  State<_SoalKembar> createState() => _SoalKembarState();
}

class _SoalKembarState extends State<_SoalKembar> {
  final _jawabannya = GlobalKey();
  int? _pilih;

  bool get _benar => _pilih == widget.soal.kunci;

  void _jawab(int i) {
    setState(() => _pilih = i);
    widget.giliran.jawab(benar: _benar);
    // Di layar pendek, panel hasilnya bisa menutupi jawabannya.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_jawabannya.currentContext case final jawaban?) {
        Scrollable.ensureVisible(
          jawaban,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
        Scrollable.ensureVisible(
          jawaban,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final _SoalKembar(:judul, :soal, :giliran) = widget;
    final dijawab = _pilih != null;
    final akhir = giliran.teksAkhir;
    const gayaArab = TextStyle(fontSize: 18, fontWeight: FontWeight.w500);
    return KerangkaPanel(
      judul: judul,
      keterangan: isiKalimat('${soal.letak}. Pilih salah satu.', const {}),
      tinggiPanel: dijawab ? 226 : 60,
      isi: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            for (final (i, teks) in soal.kata.indexed)
              Expanded(
                child: _Pilihan(
                  teks,
                  key: i == soal.kunci ? _jawabannya : null,
                  // Supaya kedua katanya memakai huruf yang sama.
                  huruf: HurufArab.untukFrasa(soal.kata),
                  atas: i == 0,
                  dipilih: i == _pilih,
                  jawabannya: dijawab ? i == soal.kunci : null,
                  ketuk: dijawab ? null : () => _jawab(i),
                ),
              ),
          ],
        ),
      ),
      panel: !dijawab
          ? PetunjukPolos(giliran.petunjuk(soal.petunjuk), gayaArab: gayaArab)
          : PanelHasil(
              judul: _benar ? 'Benar' : 'Belum tepat',
              benar: _benar,
              isi: _benar
                  ? soal.alasan
                  : '${soal.alasan}${giliran.kalimatUlang}',
              gayaArab: gayaArab,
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

class _Pilihan extends StatelessWidget {
  const _Pilihan(
    this.teks, {
    super.key,
    required this.huruf,
    required this.atas,
    required this.dipilih,
    required this.jawabannya,
    required this.ketuk,
  });

  final String teks;
  final HurufArab? huruf;

  /// Pilihan yang atas ungu, yang bawah pudar.
  final bool atas;
  final bool dipilih;

  /// Kosong selama soalnya belum dijawab.
  final bool? jawabannya;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) {
    final (latar, tulisan) = switch (jawabannya) {
      true => (Warna.kuning, Warna.ungu),
      false => (Warna.lembut, Warna.tintaRedup),
      null when atas => (Warna.ungu, Warna.latar),
      null => (Warna.pudar, Warna.ungu),
    };
    return Semantics(
      container: true,
      button: true,
      enabled: ketuk != null,
      selected: dipilih,
      hint: jawabannya == true ? 'Ini jawabannya' : null,
      child: Material(
        color: latar,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ketuk,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            // Katanya mengisi kotaknya dan mengecil di layar pendek, tanpa ikut
            // menentukan tingginya. Tidak ikut membesar dengan huruf ponselnya.
            child: Stack(
              children: [
                Positioned.fill(
                  child: MediaQuery.withNoTextScaling(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        // Harakat dan ekor hurufnya melewati tinggi barisnya.
                        padding: const EdgeInsets.fromLTRB(16, 25, 16, 31),
                        child: TeksArab(
                          [PotonganArab(teks)],
                          ukuran: 84,
                          tinggi: 1,
                          warna: tulisan,
                          huruf: huruf,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

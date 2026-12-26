import 'package:material_ui/material_ui.dart';

import '../data/isian.dart';
import '../data/pelajaran.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/kerangka_panel.dart';
import '../komponen/kerangka_ungu.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';
import 'latihan.dart';

/// Memilih bentuk fi'il untuk satu pelaku. Awalan dan akhirannya berganti
/// mengikuti bentuk yang dicoba, sedangkan akarnya tetap.
class LatihanTashrif extends Latihan {
  const LatihanTashrif._(this.judul, this.petunjuk, this._soal);

  factory LatihanTashrif.baca(Json json, Materi materi) => LatihanTashrif._(
    json['judul'],
    json['petunjuk'],
    [for (final Json s in json['soal']) _Soal.baca(s, materi)],
  );

  /// Disusul pelakunya, misalnya “kami”.
  final String judul;
  final String petunjuk;
  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  /// Bentuk yang benar.
  @override
  String kataSoal(int soal) => switch (_soal[soal]) {
    _Soal(:final pilihan, :final kunci) => pilihan[kunci].teks,
  };

  @override
  String namaSoal(int soal) => judul;

  @override
  bool get kepalaUngu => true;

  @override
  Widget tampilkan(int soal, Giliran giliran) => _SoalTashrif(
    judul: judul,
    petunjuk: petunjuk,
    soal: _soal[soal],
    giliran: giliran,
  );
}

/// Satu bentuk fi'il yang dipecah di sekitar huruf akarnya.
class BentukTashrif {
  const BentukTashrif._(this.teks, this.awalan, this.akhiran);

  /// [akar] dipisah spasi, dengan hamzah ditulis ء. Pemecahannya sama dengan
  /// `pecahBentuk` di `alat/pelajaran/tashrif.mjs`.
  factory BentukTashrif.pecah(String teks, String akar) {
    final huruf = [for (final m in _hurufBerharakat.allMatches(teks)) m[0]!];
    final dicari = akar.split(' ');
    for (var awal = 0; awal + dicari.length <= huruf.length; awal++) {
      final akhir = awal + dicari.length;
      final cocok = dicari.indexed.every(
        (a) => huruf[awal + a.$1][0].replaceAll(_hamzah, 'ء') == a.$2,
      );
      if (!cocok) continue;
      final harakat = huruf[akhir - 1].substring(1);
      final sisa = huruf.sublist(akhir).join();
      // Harakatnya diberi tempat sendiri, supaya tidak bertumpuk dengan harakat
      // ن dan ت.
      final jarak = harakat.isNotEmpty && sisa.startsWith(_nunTa) ? 'ـ' : '';
      return BentukTashrif._(
        teks,
        huruf.sublist(0, awal).join(),
        sisa.isEmpty ? 'ــ$harakatــ' : 'ـ$harakat$jarak$sisa',
      );
    }
    throw FormatException('Akar $akar tidak tampak di $teks');
  }

  final String teks;

  /// Kosong kalau bentuknya langsung diawali akarnya, misalnya خَلَقْنَا.
  final String awalan;

  /// Diawali garis sambung dan harakat huruf akar terakhir.
  final String akhiran;
}

final _hurufBerharakat = RegExp(r'\P{M}\p{M}*', unicode: true);
final _nunTa = RegExp('[نت]');
final _hamzah = RegExp('[أإؤئ]');

class _Soal {
  const _Soal({
    required this.id,
    required this.akar,
    required this.pelaku,
    required this.pilihan,
    required this.kunci,
    required this.alasan,
    required this.letak,
  });

  factory _Soal.baca(Json json, Materi materi) {
    final String akar = json['akar'];
    final pelaku = materi.syarat(json['syarat']);
    final List<dynamic> data = json['pilihan'];
    final pilihan = [
      for (final Json p in data) BentukTashrif.pecah(p['teks'], akar),
    ];
    final int kunci = json['jawab'];
    final benar = pilihan[kunci];
    final [surah, ayat, ...] = (data[kunci]['lokasi'] as String).split(':');
    return _Soal(
      id: json['id'],
      akar: akar,
      pelaku: pelaku,
      pilihan: pilihan,
      kunci: kunci,
      alasan: isiKalimat(json['alasan'], {
        'awalan': benar.awalan,
        'akhiran': benar.akhiran,
        'pelaku': pelaku,
      }),
      letak: '${materi.surah(surah)} ayat $ayat',
    );
  }

  final String id;
  final String akar;

  /// Misalnya "kami".
  final String pelaku;
  final List<BentukTashrif> pilihan;

  /// Nomor pilihan yang benar, mulai dari 0.
  final int kunci;
  final String alasan;

  /// Tempat bentuk yang benar ada di al-Quran.
  final String letak;
}

class _SoalTashrif extends StatefulWidget {
  const _SoalTashrif({
    required this.judul,
    required this.petunjuk,
    required this.soal,
    required this.giliran,
  });

  final String judul;
  final String petunjuk;
  final _Soal soal;
  final Giliran giliran;

  @override
  State<_SoalTashrif> createState() => _SoalTashrifState();
}

class _SoalTashrifState extends State<_SoalTashrif> {
  int? _pilih;
  bool _dijawab = false;

  bool get _benar => _pilih == widget.soal.kunci;

  void _periksa() {
    setState(() => _dijawab = true);
    widget.giliran.jawab(benar: _benar);
  }

  @override
  Widget build(BuildContext context) {
    final _SoalTashrif(:judul, :petunjuk, :soal, :giliran) = widget;
    final pilih = _pilih;
    final akhir = giliran.teksAkhir;
    return KerangkaUngu(
      judul: TextSpan(
        text: '$judul ',
        children: [
          TextSpan(
            text: '“${soal.pelaku}”',
            style: const TextStyle(color: Warna.kuning),
          ),
        ],
      ),
      tinggiKepala: 384,
      soal: _Mesin(
        akar: soal.akar,
        bentuk: pilih == null ? null : soal.pilihan[pilih],
      ),
      isi: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          spacing: 10,
          children: [
            for (var i = 0; i < soal.pilihan.length; i += 2)
              Row(
                textDirection: TextDirection.rtl,
                spacing: 10,
                children: [
                  for (final n in [i, i + 1])
                    Expanded(
                      child: _Pilihan(
                        soal.pilihan[n].teks,
                        dipilih: n == pilih,
                        ketuk: _dijawab
                            ? null
                            : () => setState(() => _pilih = n),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
      tinggiPanel: 226,
      panel: !_dijawab
          ? PetunjukPolos(
              giliran.petunjuk(petunjuk),
              tombol: Tombol(
                'Periksa',
                redup: 0.45,
                ketuk: pilih == null ? null : _periksa,
              ),
            )
          : PanelHasil(
              benar: _benar,
              judul: _benar ? 'Benar' : 'Belum tepat',
              isi: _benar
                  ? '${soal.alasan} Bentuk ini ada di ${soal.letak}.'
                  : 'Jawabannya ${soal.pilihan[soal.kunci].teks}, ada di '
                        '${soal.letak}. ${soal.alasan} Soal ini muncul lagi '
                        'di akhir.',
              gayaArab: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              tandai: giliran.tandai,
              ulang: giliran.ulang,
              teksLanjut: _benar && giliran.terakhir && akhir != null
                  ? akhir
                  : 'Lanjut',
              lanjut: giliran.lanjut,
            ),
    );
  }
}

/// Awalan, akar, dan akhiran, lalu kata yang tersusun dari ketiganya.
class _Mesin extends StatelessWidget {
  const _Mesin({required this.akar, required this.bentuk});

  final String akar;

  /// Kosong kalau belum ada yang dicoba.
  final BentukTashrif? bentuk;

  @override
  Widget build(BuildContext context) {
    // Mengecil di layar yang lebih sempit dari desain.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            decoration: BoxDecoration(
              color: Warna.unguSedang,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                _Bagian(
                  'awalan',
                  bentuk?.awalan ?? '؟',
                  lebar: 84,
                  latar: Warna.fiil,
                ),
                _Bagian('akar', akar, lebar: 136, latar: Warna.latar),
                _Bagian(
                  'akhiran',
                  bentuk?.akhiran ?? '؟',
                  lebar: 90,
                  latar: Warna.pudar,
                ),
              ],
            ),
          ),
          Container(
            // Di desain 104. Tinggi baris di atasnya dibulatkan Flutter, jadi
            // tanpa tambahan ini semuanya turun setengah piksel.
            constraints: const BoxConstraints(minHeight: 105),
            alignment: Alignment.topCenter,
            child: Semantics(
              liveRegion: true,
              child: TeksArab(
                [PotonganArab(bentuk?.teks ?? '')],
                ukuran: 44,
                tinggi: 1.7,
                warna: Warna.latar,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bagian extends StatelessWidget {
  const _Bagian(
    this.nama,
    this.teks, {
    required this.lebar,
    required this.latar,
  });

  final String nama;
  final String teks;
  final double lebar;
  final Color latar;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: SizedBox(
        width: lebar,
        child: Column(
          spacing: 6,
          children: [
            Container(
              height: 88,
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 2),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: latar,
                borderRadius: BorderRadius.circular(14),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TeksArab(
                  [PotonganArab(teks)],
                  ukuran: 32,
                  tinggi: 1,
                  warna: Warna.ungu,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                nama,
                style: Huruf.label.copyWith(
                  fontWeight: FontWeight.w400,
                  color: Warna.terangRedup,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pilihan extends StatelessWidget {
  const _Pilihan(this.teks, {required this.dipilih, required this.ketuk});

  final String teks;
  final bool dipilih;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: ketuk != null,
      selected: dipilih,
      child: Material(
        color: Warna.lembut,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: dipilih
              ? const BorderSide(color: Warna.ungu, width: 3)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ketuk,
          child: Container(
            constraints: const BoxConstraints(minHeight: 86),
            padding: const EdgeInsets.fromLTRB(6, 3, 6, 5),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: TeksArab(
                [PotonganArab(teks)],
                ukuran: 27,
                tinggi: 1,
                tebal: FontWeight.w500,
                warna: Warna.tinta,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

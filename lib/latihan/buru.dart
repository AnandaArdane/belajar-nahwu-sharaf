import 'package:material_ui/material_ui.dart';

import '../data/ayat.dart';
import '../data/pelajaran.dart';
import '../gaya/warna.dart';
import '../komponen/kerangka_panel.dart';
import '../komponen/teks_arab.dart';
import 'latihan.dart';

/// Mencari semua kata yang memenuhi syarat di dalam ayatnya.
class LatihanBuru extends Latihan {
  const LatihanBuru._(this.judul, this._gaya, this._soal);

  factory LatihanBuru.baca(Json json, Materi materi) {
    final jenis = materi.jenisSyarat([...json['syarat']]);
    return LatihanBuru._(
      json['judul'],
      _gayaBuru[jenis] ??
          (throw FormatException('Berburu ${jenis.name} belum ada desainnya')),
      [for (final Json s in json['soal']) _Soal.baca(s, materi)],
    );
  }

  final String judul;
  final _GayaBuru _gaya;
  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  @override
  Widget tampilkan(int soal, Giliran giliran) =>
      _SoalBuru(judul: judul, gaya: _gaya, soal: _soal[soal], giliran: giliran);
}

const _lengkungBiasa = 18.0;
const _bentukBiasa = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(_lengkungBiasa)),
);

/// Tampilan kata menurut jenis yang diburu.
const _gayaBuru = {
  JenisKartu.isim: _GayaBuru(
    kena: Warna.isim,
    tulisanKena: Warna.latar,
    titik: Warna.isimTanda,
    bentuk: _bentukBiasa,
    // Harakat rangkap lebih jelas di Baloo, dan tanwin termasuk yang diburu.
    huruf: HurufArab.balooBhaijaan,
    ukuran: 32,
    tebal: FontWeight.w600,
  ),
  JenisKartu.fiil: _GayaBuru(
    kena: Warna.fiil,
    tulisanKena: Warna.tinta,
    titik: Warna.fiilTanda,
    bentuk: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(44)),
    ),
    huruf: HurufArab.readexPro,
    ukuran: 29,
    tebal: FontWeight.w500,
  ),
  JenisKartu.huruf: _GayaBuru(
    kena: Warna.huruf,
    tulisanKena: Warna.tinta,
    titik: Warna.hurufTanda,
    // Segi enam, dengan ujung di kiri dan kanan.
    bentuk: BeveledRectangleBorder(
      borderRadius: BorderRadius.all(Radius.elliptical(24, 44)),
    ),
    huruf: HurufArab.readexPro,
    ukuran: 29,
    tebal: FontWeight.w500,
    // Supaya kata pendek muat di segi enam. Berlaku untuk semua kata, jadi
    // lebarnya tidak membocorkan jawaban.
    lebarTerkecil: 96,
  ),
};

class _GayaBuru {
  const _GayaBuru({
    required this.kena,
    required this.tulisanKena,
    required this.titik,
    required this.bentuk,
    required this.huruf,
    required this.ukuran,
    required this.tebal,
    this.lebarTerkecil = 0,
  });

  /// Latar kata yang benar, dan isi titik yang sudah ditemukan.
  final Color kena;
  final Color tulisanKena;

  /// Garis titik hitungan di samping judul.
  final Color titik;

  /// Bentuk kata yang benar.
  final OutlinedBorder bentuk;
  final HurufArab huruf;
  final double ukuran;
  final FontWeight tebal;
  final double lebarTerkecil;
}

class _Soal {
  const _Soal({
    required this.id,
    required this.letak,
    required this.kata,
    required this.petunjuk,
    required this.alasan,
    required this.arti,
  });

  factory _Soal.baca(Json json, Materi materi) {
    final ayat = [for (final Json a in json['ayat']) Ayat.baca(a, materi)];
    final jawab = {...json['jawab'] as List};
    final Json umpan = json['umpan'];
    final kata = [
      for (final a in ayat)
        for (final (i, teks) in a.kata.indexed)
          (
            teks: teks,
            sasaran: jawab.remove(a.lokasi(i)),
            umpan:
                umpan[a.lokasi(i)] as String? ??
                (throw FormatException('Umpan ${a.lokasi(i)} belum ada')),
          ),
    ];
    // Tanpa ini, soalnya tidak akan pernah bisa selesai.
    if (jawab.isNotEmpty || !kata.any((k) => k.sasaran)) {
      throw FormatException('Jawaban ${json['id']} tidak ada di ayatnya');
    }
    return _Soal(
      id: json['id'],
      letak: letakAyat(ayat),
      kata: kata,
      petunjuk: json['petunjuk'],
      alasan: json['alasan'],
      arti: switch (json['arti']) {
        {'ayat': final String ayat, 'teks': final String teks} =>
          'Arti ayat ${ayat.split(':').last}: $teks',
        _ => null,
      },
    );
  }

  final String id;
  final String letak;
  final List<({String teks, bool sasaran, String umpan})> kata;

  /// Sebelum ada yang diketuk. Sesudahnya diganti umpan kata yang diketuk.
  final String petunjuk;
  final String alasan;
  final String? arti;

  int get jumlahSasaran => kata.where((k) => k.sasaran).length;
}

class _SoalBuru extends StatefulWidget {
  const _SoalBuru({
    required this.judul,
    required this.gaya,
    required this.soal,
    required this.giliran,
  });

  final String judul;
  final _GayaBuru gaya;
  final _Soal soal;
  final Giliran giliran;

  @override
  State<_SoalBuru> createState() => _SoalBuruState();
}

class _SoalBuruState extends State<_SoalBuru> {
  final _diketuk = <int>{};
  int? _terakhirDiketuk;

  int get _ditemukan =>
      _diketuk.where((i) => widget.soal.kata[i].sasaran).length;

  bool get _beres => _ditemukan == widget.soal.jumlahSasaran;

  bool get _pernahKeliru => _diketuk.length > _ditemukan;

  void _ketuk(int i) {
    setState(() {
      _diketuk.add(i);
      _terakhirDiketuk = i;
    });
    if (_beres) widget.giliran.jawab(benar: !_pernahKeliru);
  }

  @override
  Widget build(BuildContext context) {
    final _SoalBuru(:judul, :gaya, :soal, :giliran) = widget;
    final beres = _beres;
    final akhir = giliran.teksAkhir;
    return KerangkaPanel(
      judul: judul,
      samping: _Hitungan(_ditemukan, dari: soal.jumlahSasaran, gaya: gaya),
      keterangan: soal.letak,
      tinggiPanel: 230,
      isi: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Wrap(
          textDirection: TextDirection.rtl,
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 12,
          children: [
            for (final (i, kata) in soal.kata.indexed)
              _Kata(
                kata.teks,
                gaya: gaya,
                hasil: _diketuk.contains(i) ? kata.sasaran : null,
                ketuk: beres ? null : () => _ketuk(i),
              ),
          ],
        ),
      ),
      panel: !beres
          ? PanelPetunjuk(switch (_terakhirDiketuk) {
              null => soal.petunjuk,
              final i => soal.kata[i].umpan,
            })
          : PanelHasil(
              judul: 'Benar',
              isi: _pernahKeliru
                  ? '${soal.alasan} Tadi ada kata yang keliru, jadi soal ini '
                        'muncul lagi di akhir.'
                  : soal.alasan,
              tambahan: soal.arti,
              tandai: giliran.tandai,
              ulang: giliran.ulang,
              teksLanjut: giliran.terakhir && !_pernahKeliru && akhir != null
                  ? akhir
                  : 'Lanjut',
              lanjut: giliran.lanjut,
            ),
    );
  }
}

/// Satu titik untuk setiap kata yang dicari.
class _Hitungan extends StatelessWidget {
  const _Hitungan(this.ditemukan, {required this.dari, required this.gaya});

  final int ditemukan;
  final int dari;
  final _GayaBuru gaya;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$ditemukan dari $dari ditemukan',
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var i = 0; i < dari; i++)
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < ditemukan ? gaya.kena : null,
                border: Border.all(color: gaya.titik, width: 3),
              ),
            ),
        ],
      ),
    );
  }
}

class _Kata extends StatelessWidget {
  const _Kata(
    this.teks, {
    required this.gaya,
    required this.hasil,
    required this.ketuk,
  });

  final String teks;
  final _GayaBuru gaya;

  /// Kosong kalau belum diketuk.
  final bool? hasil;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) {
    final (latar, tulisan, bentuk) = switch (hasil) {
      null => (Warna.lembut, Warna.tinta, _bentukBiasa),
      true => (gaya.kena, gaya.tulisanKena, gaya.bentuk),
      false => (Warna.latar, Warna.tinta, _bentukBiasa),
    };
    return Semantics(
      button: true,
      enabled: ketuk != null,
      selected: hasil != null,
      child: CustomPaint(
        foregroundPainter: hasil == false ? const _GarisPutus() : null,
        child: Material(
          color: latar,
          shape: bentuk,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: ketuk,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: gaya.lebarTerkecil,
                minHeight: 88,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(17, 3, 17, 5),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  // Mengecil kalau lebih lebar dari layarnya.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TeksArab(
                      [PotonganArab(teks)],
                      ukuran: gaya.ukuran,
                      tinggi: 1,
                      tebal: gaya.tebal,
                      warna: tulisan,
                      huruf: gaya.huruf,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sama dengan `border: 3px dashed` di desain, untuk kata yang keliru.
class _GarisPutus extends CustomPainter {
  const _GarisPutus();

  static const _tebal = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final kuas = Paint()
      ..color = Warna.garisPudar
      ..style = PaintingStyle.stroke
      ..strokeWidth = _tebal;
    final kotak = (Offset.zero & size).deflate(_tebal / 2);
    const jari = Radius.circular(_lengkungBiasa - _tebal / 2);
    // Dimulai dari ujung kiri sisi atas dan searah jarum jam, seperti peramban.
    final tepi = Path()
      ..moveTo(kotak.left + jari.x, kotak.top)
      ..lineTo(kotak.right - jari.x, kotak.top)
      ..arcToPoint(Offset(kotak.right, kotak.top + jari.y), radius: jari)
      ..lineTo(kotak.right, kotak.bottom - jari.y)
      ..arcToPoint(Offset(kotak.right - jari.x, kotak.bottom), radius: jari)
      ..lineTo(kotak.left + jari.x, kotak.bottom)
      ..arcToPoint(Offset(kotak.left, kotak.bottom - jari.y), radius: jari)
      ..lineTo(kotak.left, kotak.top + jari.y)
      ..arcToPoint(Offset(kotak.left + jari.x, kotak.top), radius: jari)
      ..close();
    for (final garis in tepi.computeMetrics()) {
      // Panjang garisnya tetap. Jaraknya disesuaikan supaya ujungnya bertemu.
      const panjang = _tebal * 2;
      final langkah =
          garis.length / (garis.length / (panjang + _tebal)).round();
      for (var awal = 0.0; awal < garis.length - 1; awal += langkah) {
        canvas.drawPath(garis.extractPath(awal, awal + panjang), kuas);
      }
    }
  }

  @override
  bool shouldRepaint(_GarisPutus lama) => false;
}

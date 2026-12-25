import 'package:material_ui/material_ui.dart';

import '../data/cek_paham.dart';
import '../data/pelajaran.dart';
import '../gaya/warna.dart';
import '../komponen/ikon.dart';
import '../komponen/kartu.dart';
import '../komponen/kepala_pelajaran.dart';
import '../komponen/kerangka_soal.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';
import '../komponen/umpan_balik.dart';

/// Jawaban benar berturut-turut yang membuka bagian berikutnya.
const syaratLulus = 2;

/// Soal setelah penjelasan. Jawaban keliru dan "Saya belum yakin" mengulang
/// hitungan dari nol, dan soalnya berputar terus sampai lulus.
class LayarCekPaham extends StatefulWidget {
  const LayarCekPaham(
    this.pelajaran, {
    super.key,
    required this.bagian,
    required this.keluar,
    required this.bacaLagi,
    required this.namaLanjut,
    required this.lanjut,
    this.lulus,
    this.tandai,
  });

  final Pelajaran pelajaran;
  final LetakBagian bagian;
  final VoidCallback keluar;

  /// Kembali ke penjelasan.
  final VoidCallback bacaLagi;

  /// Tulisan tombol setelah lulus, misalnya "Mulai latihan".
  final String namaLanjut;

  /// Membuka bagian berikutnya. Hanya bisa diketuk setelah lulus.
  final VoidCallback lanjut;

  /// Dipanggil begitu lulus, sebelum tombol lanjut diketuk, supaya kemajuannya
  /// tersimpan walaupun aplikasi langsung ditutup.
  final VoidCallback? lulus;

  /// Menandai soal yang meragukan. Kalau kosong, tombolnya tidak ada.
  final void Function(String idSoal)? tandai;

  @override
  State<LayarCekPaham> createState() => _LayarCekPahamState();
}

enum _Jawaban { belum, ragu, keliru, benar }

class _LayarCekPahamState extends State<LayarCekPaham> {
  int _ke = 0;
  int _runtut = 0;
  int? _pilih;
  var _jawaban = _Jawaban.belum;

  CekPaham get _cek => widget.pelajaran.cek;
  bool get _lulus => _runtut >= syaratLulus;
  SoalCek get _soal => _cek.soal[_ke % _cek.soal.length];

  /// [pilih] kosong berarti "Saya belum yakin".
  void _jawab(int? pilih) {
    setState(() {
      _pilih = pilih;
      _jawaban = switch (pilih) {
        null => _Jawaban.ragu,
        _ when pilih == _soal.jawab => _Jawaban.benar,
        _ => _Jawaban.keliru,
      };
      _runtut = _jawaban == _Jawaban.benar ? _runtut + 1 : 0;
    });
    if (_lulus) widget.lulus?.call();
  }

  void _soalLain() => setState(() {
    _ke++;
    _pilih = null;
    _jawaban = _Jawaban.belum;
  });

  @override
  Widget build(BuildContext context) {
    final soal = _soal;
    final kata = soal.kata;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KepalaPelajaran(
              nama: 'Belajar',
              bagian: widget.bagian,
              keluar: widget.keluar,
              pintasan: 'Baca lagi',
              ketukPintasan: widget.bacaLagi,
            ),
            Expanded(
              child: KerangkaSoal(
                // Setiap soal mulai dari atas lagi.
                key: ValueKey(_ke),
                judul: _cek.tanya,
                isi: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Runtut(_runtut),
                    // Di desain 14. Flutter membulatkan tinggi baris 21,75
                    // menjadi 22, jadi kotak di atasnya lebih tinggi 1.
                    const SizedBox(height: 13),
                    if (kata != null) ...[
                      _KartuTanya(kata, jenis: widget.pelajaran.warna),
                      const SizedBox(height: 14),
                    ],
                    _DuaKolom([
                      for (var i = 0; i < soal.pilihan.length; i++)
                        _pilihan(soal, i),
                    ]),
                  ],
                ),
                umpan: _umpan(soal),
                tombol: _tombol(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  UmpanBalik _umpan(SoalCek soal) {
    final tandai = widget.tandai;
    final (judul, isi) = switch (_jawaban) {
      _Jawaban.belum => (
        switch (_cek.jenis) {
          JenisCek.pilihKata => 'Pilih satu kata',
          JenisCek.pilihArti => 'Pilih satu arti',
        },
        'Kalau ragu, jangan menebak. Ketuk tombol di bawah.',
      ),
      _Jawaban.ragu => ('Tidak apa-apa', soal.penjelasan),
      _Jawaban.keliru => ('Belum tepat', soal.pilihan[_pilih!].umpan),
      _Jawaban.benar when _lulus => ('Kamu sudah paham', _cek.lulus),
      _Jawaban.benar => ('Benar', soal.penjelasan),
    };
    return UmpanBalik(
      judul: judul,
      isi: isi,
      tandai: _jawaban == _Jawaban.belum || tandai == null
          ? null
          : () => tandai(soal.id),
    );
  }

  Widget _tombol() => switch (_jawaban) {
    _Jawaban.belum => Tombol(
      'Saya belum yakin',
      gaya: GayaTombol.garis,
      ketuk: () => _jawab(null),
    ),
    _Jawaban.benar when _lulus => Tombol(
      widget.namaLanjut,
      gaya: GayaTombol.maju,
      ketuk: widget.lanjut,
    ),
    _Jawaban.benar => Tombol('Soal lain', ketuk: _soalLain),
    // Lebar kedua tombol di desain memang tidak sama persis: 166 dan 174.
    _ => Row(
      spacing: 10,
      children: [
        Expanded(
          flex: 166,
          child: Tombol(
            'Baca lagi',
            gaya: GayaTombol.garis,
            ketuk: widget.bacaLagi,
          ),
        ),
        Expanded(flex: 174, child: Tombol('Soal lain', ketuk: _soalLain)),
      ],
    ),
  };

  Widget _pilihan(SoalCek soal, int i) {
    final kunci = _jawaban != _Jawaban.belum && i == soal.jawab;
    final keliru = _jawaban == _Jawaban.keliru && i == _pilih;
    final label = kunci
        ? (_jawaban == _Jawaban.benar ? 'Benar' : 'Ini jawabannya')
        : keliru
        ? 'Bukan'
        : null;
    final teks = soal.pilihan[i].teks;
    final ketuk = _jawaban == _Jawaban.belum ? () => _jawab(i) : null;
    final keadaan = kunci
        ? KeadaanPilihan.benar
        : keliru
        ? KeadaanPilihan.keliru
        : KeadaanPilihan.biasa;
    return switch (_cek.jenis) {
      JenisCek.pilihKata => KartuPilihan(
        ketuk: ketuk,
        keadaan: keadaan,
        label: label ?? '',
        tinggi: 118,
        jarak: 3,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: TeksArab(
            [PotonganArab(teks)],
            ukuran: 38,
            tinggi: 1.7,
            huruf: _hurufPilihan,
          ),
        ),
      ),
      JenisCek.pilihArti => KartuPilihan(
        ketuk: ketuk,
        keadaan: keadaan,
        label: label,
        child: Text(teks),
      ),
    };
  }

  /// Satu huruf untuk semua soal, supaya bentuk hurufnya tidak membocorkan
  /// jawaban saat hanya satu pilihan yang bertanwin.
  late final HurufArab _hurufPilihan = HurufArab.untuk(
    [
      for (final s in _cek.soal)
        for (final p in s.pilihan) p.teks,
    ].join(' '),
  );
}

/// Aturan lulus dan hitungannya.
class _Runtut extends StatelessWidget {
  const _Runtut(this.jumlah);

  final int jumlah;

  @override
  Widget build(BuildContext context) {
    return KartuKeterangan(
      child: Row(
        spacing: 12,
        children: [
          const Expanded(
            child: Text(
              'Dua kali benar berturut-turut untuk membuka bagian berikutnya',
            ),
          ),
          Semantics(
            label: '$jumlah dari $syaratLulus benar',
            child: Row(
              spacing: 6,
              children: [
                for (var i = 0; i < syaratLulus; i++) _Bulatan(i < jumlah),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bulatan extends StatelessWidget {
  const _Bulatan(this.isi);

  final bool isi;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isi ? Warna.kuning : Warna.latar,
        shape: BoxShape.circle,
        border: Border.all(
          color: isi ? Warna.kuning : Warna.garisPudar,
          width: 3,
        ),
      ),
      child: isi
          ? const Ikon(
              GambarIkon.centang,
              ukuran: 18,
              tebal: 3.5,
              warna: Warna.ungu,
            )
          : null,
    );
  }
}

/// Kata yang ditanyakan artinya, dengan letak ayatnya.
class _KartuTanya extends StatelessWidget {
  const _KartuTanya(this.kata, {required this.jenis});

  final KataArab kata;
  final JenisKartu jenis;

  @override
  Widget build(BuildContext context) {
    return KartuKata(
      jenis: jenis,
      tinggi: 180,
      jarak: const EdgeInsets.symmetric(horizontal: 18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 180),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: TeksArab(
                [PotonganArab(kata.teks)],
                ukuran: 68,
                tinggi: 1.75,
                warna: jenis.tulisan,
              ),
            ),
            Text(
              '${kata.surah} ayat ${kata.ayat}',
              textAlign: TextAlign.center,
              style: TextStyle(color: jenis.redup),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pilihan dalam dua kolom. Yang sebaris selalu sama tinggi.
class _DuaKolom extends StatelessWidget {
  const _DuaKolom(this.isi);

  final List<Widget> isi;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        for (var i = 0; i < isi.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Expanded(child: isi[i]),
                Expanded(
                  child: i + 1 < isi.length ? isi[i + 1] : const SizedBox(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

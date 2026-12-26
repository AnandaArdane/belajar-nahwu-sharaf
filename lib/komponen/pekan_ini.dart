import 'package:material_ui/material_ui.dart';

import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import 'kotak_tanda.dart';
import 'lembar_libur.dart';
import 'tombol.dart';

const _nama = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Ahad'];
const _singkat = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Ahd'];

/// [hari] mulai dari 1 untuk Senin, sama dengan [DateTime.weekday].
String namaHari(int hari) => _nama[hari - 1];

/// Hari belajar dari Senin sampai Ahad.
class PekanIni extends StatelessWidget {
  const PekanIni({
    super.key,
    required this.hariIni,
    required this.belajar,
    required this.libur,
    required this.gantiLibur,
  });

  final DateTime hariIni;

  /// Apakah pengguna belajar di tanggal itu.
  final bool Function(DateTime hari) belajar;

  /// Hari libur yang berlaku di tanggal itu. Kosong kalau tidak ada.
  final int? Function(DateTime hari) libur;

  /// Dipanggil dengan hari libur yang baru dipilih.
  final ValueChanged<int?> gantiLibur;

  static const _ganti = 'Ganti';

  @override
  Widget build(BuildContext context) {
    final libur = this.libur(hariIni);
    final gaya = Huruf.label.copyWith(
      color: Warna.tintaRedup,
      fontWeight: FontWeight.w400,
    );
    final isi = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (i, nama) in _singkat.indexed)
              Flexible(
                child: _Hari(
                  nama,
                  i + 1,
                  hariIni: hariIni,
                  belajar: belajar,
                  libur: this.libur,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 14,
          children: [
            Expanded(
              child: Text(
                libur == null
                    ? 'Kamu tidak memakai hari libur.'
                    : '${namaHari(libur)} hari liburmu. Runtutan tetap aman.',
                style: gaya,
              ),
            ),
            // Tempat tombolnya, yang lebih tinggi daripada baris ini.
            const Visibility.maintain(
              visible: false,
              child: Text(_ganti, style: Huruf.label),
            ),
          ],
        ),
      ],
    );
    return Stack(
      children: [
        isi,
        Positioned(
          right: 0,
          bottom: 0,
          child: Semantics(
            label: 'Ganti hari libur',
            excludeSemantics: true,
            button: true,
            onTap: () => _buka(context),
            child: TombolTeks(
              _ganti,
              gaya: Huruf.label,
              letak: Alignment.bottomRight,
              ketuk: () => _buka(context),
            ),
          ),
        ),
      ],
    );
  }

  void _buka(BuildContext context) =>
      bukaLembarLibur(context, sekarang: libur(hariIni), simpan: gantiLibur);
}

class _Hari extends StatelessWidget {
  const _Hari(
    this.nama,
    this.nomor, {
    required this.hariIni,
    required this.belajar,
    required this.libur,
  });

  final String nama;

  /// 1 untuk Senin, sama dengan [DateTime.weekday].
  final int nomor;
  final DateTime hariIni;
  final bool Function(DateTime hari) belajar;
  final int? Function(DateTime hari) libur;

  @override
  Widget build(BuildContext context) {
    // Bukan ditambah 24 jam, karena panjang hari bisa berubah di sebagian negara.
    final tanggal = DateTime(
      hariIni.year,
      hariIni.month,
      hariIni.day + nomor - hariIni.weekday,
    );
    final sudah = belajar(tanggal);
    final sekarang = nomor == hariIni.weekday;
    final libur = nomor == this.libur(tanggal);
    return Semantics(
      container: true,
      label: [
        nama,
        if (sekarang) 'hari ini',
        if (sudah) 'sudah belajar' else if (libur) 'libur',
      ].join(', '),
      excludeSemantics: true,
      child: Column(
        spacing: 4,
        children: [
          if (sudah)
            const KotakTanda.selesai(ukuran: 32)
          else if (libur)
            const KotakTanda(ukuran: 32, putus: true)
          else if (sekarang)
            const KotakTanda(
              ukuran: 32,
              tepi: BorderSide(color: Warna.ungu, width: 3),
            )
          else
            const KotakTanda(ukuran: 32, latar: Warna.lembut),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              nama,
              style: Huruf.label.copyWith(
                color: Warna.tintaRedup,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

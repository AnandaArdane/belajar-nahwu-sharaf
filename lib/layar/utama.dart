import 'package:material_ui/material_ui.dart';

import '../data/kemajuan.dart';
import '../data/menyala.dart';
import '../data/pemuat.dart';
import '../data/pilihan_latihan.dart';
import '../data/sesi.dart';
import '../data/tanda.dart';
import '../komponen/menu_utama.dart';
import 'ayat.dart';
import 'beranda.dart';
import 'jalur.dart';
import 'latihan.dart';
import 'pilih_latihan.dart';
import 'sesi.dart';
import 'sumber.dart';
import 'ulang.dart';

/// Halaman dengan menu di bawahnya.
class LayarUtama extends StatefulWidget {
  const LayarUtama(
    this.isi, {
    super.key,
    required this.kemajuan,
    required this.tanda,
    required this.jam,
  });

  final Isi isi;
  final Kemajuan kemajuan;
  final DaftarTanda tanda;
  final DateTime Function() jam;

  @override
  State<LayarUtama> createState() => _LayarUtamaState();
}

class _LayarUtamaState extends State<LayarUtama> {
  // Tanggalnya bisa sudah berganti saat aplikasi dibuka lagi.
  late final _pantau = AppLifecycleListener(onResume: () => setState(() {}));
  HalamanUtama _halaman = HalamanUtama.beranda;

  @override
  void initState() {
    super.initState();
    _pantau;
  }

  @override
  void dispose() {
    _pantau.dispose();
    super.dispose();
  }

  void _pilih(HalamanUtama halaman) => setState(() => _halaman = halaman);

  void _buka(Sesi sesi) {
    final LayarUtama(:isi, :kemajuan) = widget;
    // Ditentukan sebelum sesinya mulai, jadi tidak berganti di tengahnya.
    final ayat = isi.surah.ayatUntuk(
      sesi,
      kemajuan,
      isi.jalur.sesi.indexOf(sesi),
    );
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => LayarSesi(
          sesi,
          surah: isi.surah,
          ulang: isi.ulang,
          ayat: ayat,
          tahapLanjut: switch (sesi) {
            Penutup(:final tahap) => isi.jalur.sesudah(tahap),
            _ => null,
          },
          kemajuan: kemajuan,
          tanda: widget.tanda,
          keluar: () => Navigator.pop(context),
          selesai: () {
            // Tahap berikutnya dibuka dari jalur.
            _pilih(sesi is Penutup ? HalamanUtama.jalur : HalamanUtama.beranda);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _bukaAyat(AyatMenyala ayat) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (context) => LayarAyat(
        ayat,
        kemajuan: widget.kemajuan,
        keluar: () => Navigator.pop(context),
        selesai: () => Navigator.pop(context),
      ),
    ),
  );

  void _bukaUlang() => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (context) => LayarUlang(
        widget.isi.ulang,
        kemajuan: widget.kemajuan,
        tanda: widget.tanda,
        keluar: () => Navigator.pop(context),
        belajar: () {
          _pilih(HalamanUtama.jalur);
          Navigator.pop(context);
        },
      ),
    ),
  );

  void _latih(BahanLatihan bahan) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (context) => LayarLatihan(
        [bahan.latihan],
        tandai: Penanda(widget.tanda, AsalSoal.latihan(bahan.sesi.idLatihan)),
        keluar: () => Navigator.pop(context),
        teksAkhir: 'Selesai',
        selesai: (keliru) {
          widget.kemajuan.catatLatihanBebas(
            bahan.sesi.idLatihan,
            bahan.latihan.idSoal,
            keliru,
          );
          Navigator.pop(context);
        },
      ),
    ),
  );

  void _bukaSumber() => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (context) => LayarSumber(widget.isi.sumber, tanda: widget.tanda),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final LayarUtama(:isi, :kemajuan, :jam) = widget;
    // Halaman baru didaftarkan di sini. Yang belum ada tidak tampil di menu.
    final halaman = <HalamanUtama, Widget Function()>{
      HalamanUtama.beranda: () => LayarBeranda(
        isi,
        kemajuan: kemajuan,
        hariIni: jam(),
        buka: _buka,
        bukaUlang: _bukaUlang,
        bukaAyat: _bukaAyat,
      ),
      HalamanUtama.jalur: () => LayarJalur(
        isi.jalur,
        kemajuan: kemajuan,
        buka: _buka,
        sumber: _bukaSumber,
      ),
      HalamanUtama.latihan: () =>
          LayarPilihLatihan(isi.latihan, kemajuan: kemajuan, buka: _latih),
    };
    return PopScope(
      canPop: _halaman == HalamanUtama.beranda,
      onPopInvokedWithResult: (keluar, _) {
        if (!keluar) _pilih(HalamanUtama.beranda);
      },
      child: Scaffold(
        body: ListenableBuilder(
          listenable: kemajuan,
          builder: (context, _) => halaman[_halaman]!(),
        ),
        bottomNavigationBar: MenuUtama(
          halaman: halaman.keys,
          dipilih: _halaman,
          pilih: _pilih,
        ),
      ),
    );
  }
}

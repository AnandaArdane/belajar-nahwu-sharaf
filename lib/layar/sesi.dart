import 'package:material_ui/material_ui.dart';

import '../data/jadwal_ulang.dart';
import '../data/jalur.dart';
import '../data/kemajuan.dart';
import '../data/menyala.dart';
import '../data/pelajaran.dart';
import '../data/posisi.dart';
import '../data/sesi.dart';
import '../data/tanda.dart';
import '../latihan/ulang.dart';
import 'ayat.dart';
import 'cek_paham.dart';
import 'latihan.dart';
import 'pembuka.dart';
import 'penjelasan.dart';
import 'ringkasan.dart';
import 'selesai.dart';
import 'tahap_selesai.dart';

/// Menjalankan satu sesi: halaman awal, penjelasan, dan cek paham setiap
/// pelajarannya, lalu ringkasan, latihan, ayat, dan hasilnya. Penutup tahap langsung
/// ke latihannya.
class LayarSesi extends StatefulWidget {
  const LayarSesi(
    this.sesi, {
    super.key,
    required this.jalur,
    required this.surah,
    required this.ulang,
    this.ayat,
    required this.kemajuan,
    required this.tanda,
    required this.keluar,
    required this.selesai,
    required this.latihan,
    required this.mulaiUlang,
  });

  final Sesi sesi;

  /// Untuk sesi dan tahap sesudahnya.
  final Jalur jalur;

  /// Surah di Beranda, untuk kata yang dinyalakan sesi ini.
  final List<SurahMenyala> surah;

  /// Untuk yang diulang besok.
  final BahanUlang ulang;

  /// Dibaca setelah latihan. Kosong kalau tidak ada.
  final AyatMenyala? ayat;

  final Kemajuan kemajuan;
  final DaftarTanda tanda;

  /// Dipanggil dari tombol silang, sebelum sesinya selesai.
  final VoidCallback keluar;

  /// Dipanggil setelah bagian terakhir selesai.
  final VoidCallback selesai;

  /// Menutup sesinya, lalu membuka putaran latihan atau ulangan.
  final VoidCallback latihan;
  final VoidCallback mulaiUlang;

  @override
  State<LayarSesi> createState() => _LayarSesiState();
}

sealed class _Bagian {
  const _Bagian();
}

class _Pembuka extends _Bagian {
  const _Pembuka(this.pelajaran, this.posisi);

  final Pelajaran pelajaran;
  final Posisi posisi;
}

class _Penjelasan extends _Bagian {
  const _Penjelasan(this.pelajaran);

  final Pelajaran pelajaran;
}

class _Cek extends _Bagian {
  const _Cek(this.pelajaran);

  final Pelajaran pelajaran;
}

class _Ringkasan extends _Bagian {
  const _Ringkasan(this.isi);

  final Ringkasan isi;
}

class _Latihan extends _Bagian {
  const _Latihan();
}

class _Ayat extends _Bagian {
  const _Ayat(this.isi);

  final AyatMenyala isi;
}

class _Selesai extends _Bagian {
  const _Selesai();
}

class _LayarSesiState extends State<LayarSesi> {
  late final List<_Bagian> _bagian = [
    for (final (i, p) in widget.sesi.pelajaran.indexed) ...[
      _Pembuka(p, widget.sesi.posisi[i]),
      _Penjelasan(p),
      _Cek(p),
    ],
    if (widget.sesi.ringkasan case final isi?) _Ringkasan(isi),
    if (widget.sesi.latihan.isNotEmpty) const _Latihan(),
    if (widget.ayat case final isi?) _Ayat(isi),
    const _Selesai(),
  ];
  late int _ke = _mulai();

  /// Sesi yang diulang tidak menyalakan kata baru.
  late final bool _pertama = !widget.sesi.sudahSelesai(widget.kemajuan);

  /// Bagian pertama yang belum selesai. Sesi yang sudah selesai diulang dari
  /// awal.
  int _mulai() {
    final LayarSesi(:sesi, :kemajuan) = widget;
    if (sesi.sudahSelesai(kemajuan)) return 0;
    final ke = _bagian.indexWhere(
      (b) => switch (b) {
        _Pembuka(:final pelajaran) => !kemajuan.sudahLulus(pelajaran.id),
        _Penjelasan() || _Cek() => false,
        _Ringkasan() || _Latihan() || _Ayat() || _Selesai() => true,
      },
    );
    return ke < 0 ? 0 : ke;
  }

  void _buka(int ke) => setState(() => _ke = ke);

  void _lanjut() => _buka(_ke + 1);

  /// Tulisan tombol yang membuka bagian sesudah ini.
  String get _namaLanjut => switch (_bagian.elementAtOrNull(_ke + 1)) {
    _Pembuka(:final pelajaran) => switch (pelajaran.sebutan) {
      final sebutan? => 'Lanjut ke $sebutan',
      null => 'Lanjut',
    },
    _Ringkasan() => 'Lihat ringkasan',
    _Latihan() => 'Mulai latihan',
    _Selesai() => 'Selesai',
    _Penjelasan() || _Cek() || _Ayat() || null => 'Lanjut',
  };

  @override
  void initState() {
    super.initState();
    // Dibaca sekarang, sebelum sesinya tercatat selesai.
    _pertama;
  }

  @override
  Widget build(BuildContext context) {
    final LayarSesi(:sesi, :kemajuan, :tanda, :keluar) = widget;
    // Halaman awal dan latihan punya hitungannya sendiri, dan hasil bukan
    // bagian belajar.
    bool dihitung(_Bagian b) =>
        b is _Penjelasan || b is _Cek || b is _Ringkasan;
    final letak = (
      ke: _bagian.take(_ke + 1).where(dihitung).length,
      dari: _bagian.where(dihitung).length,
    );
    return KeyedSubtree(
      key: ValueKey(_ke),
      child: switch (_bagian[_ke]) {
        _Pembuka(:final pelajaran, :final posisi) => LayarPembuka(
          pelajaran,
          posisi: posisi,
          kemajuan: kemajuan,
          keluar: keluar,
          mulai: _lanjut,
        ),
        _Penjelasan(:final pelajaran) => LayarPenjelasan(
          pelajaran,
          bagian: letak,
          keluar: keluar,
          cek: _lanjut,
        ),
        _Cek(:final pelajaran) => LayarCekPaham(
          pelajaran,
          bagian: letak,
          keluar: keluar,
          bacaLagi: () => _buka(_ke - 1),
          namaLanjut: _namaLanjut,
          tandai: Penanda(tanda, AsalSoal.cek(pelajaran.id)),
          lulus: () => kemajuan.catatLulus(pelajaran.id),
          lanjut: _lanjut,
        ),
        _Ringkasan(:final isi) => LayarRingkasan(
          isi,
          warna: sesi.pelajaran.last.warna,
          bagian: letak,
          keluar: keluar,
          bacaLagi: () => _buka(_bagian.indexWhere((b) => b is _Penjelasan)),
          namaLanjut: _namaLanjut,
          lanjut: _lanjut,
        ),
        _Latihan() => LayarLatihan(
          sesi.latihan,
          tandai: Penanda(
            tanda,
            sesi is Penutup
                ? AsalSoal(sesi.idLatihan, 'Penutup Tahap ${sesi.tahap}')
                : AsalSoal.latihan(sesi.idLatihan),
          ),
          keluar: keluar,
          teksAkhir: sesi is Penutup ? 'Lihat hasilnya' : null,
          dijawab: (id, {required benar}) =>
              kemajuan.catatMuncul(idUlangSoal(sesi.idLatihan, id)),
          selesai: (keliru) {
            kemajuan.catatLatihan(sesi.idLatihan, keliru);
            _lanjut();
          },
        ),
        _Ayat(:final isi) => LayarAyat(
          isi,
          kemajuan: kemajuan,
          keluar: keluar,
          selesai: _lanjut,
        ),
        _Selesai() when sesi is Penutup => LayarTahapSelesai(
          sesi,
          lanjut: widget.jalur.sesudah(sesi.tahap),
          selesai: widget.selesai,
        ),
        _Selesai() => LayarSelesai.dari(
          widget.surah,
          ulang: widget.ulang,
          sesi: sesi,
          kemajuan: kemajuan,
          pertama: _pertama,
          besok: widget.jalur.besok(kemajuan) != null,
          selesai: widget.selesai,
          latihan: widget.latihan,
          mulaiUlang: widget.mulaiUlang,
        ),
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/jadwal_ulang.dart';
import '../data/jalur.dart';
import '../data/kemajuan.dart';
import '../data/menyala.dart';
import '../data/pelajaran.dart';
import '../data/posisi.dart';
import '../data/sesi.dart';
import '../data/tanda.dart';
import '../data/teori.dart';
import '../komponen/kamus_istilah.dart';
import '../latihan/ulang.dart';
import 'ayat.dart';
import 'cek_paham.dart';
import 'judul_pelajaran.dart';
import 'latihan.dart';
import 'pengantar.dart';
import 'penjelasan.dart';
import 'ringkasan.dart';
import 'selesai.dart';
import 'tahap_selesai.dart';
import 'teori.dart';

/// Menjalankan satu sesi: halaman judul, penjelasan singkat, teori,
/// penjelasan, dan cek paham setiap pelajarannya, lalu ringkasan, latihan,
/// ayat, dan hasilnya. Penutup tahap langsung ke latihannya.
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

class _Judul extends _Bagian {
  const _Judul(this.pelajaran, this.posisi);

  final Pelajaran pelajaran;
  final Posisi posisi;
}

class _Pengantar extends _Bagian {
  const _Pengantar(this.pelajaran, this.posisi);

  final Pelajaran pelajaran;
  final Posisi posisi;
}

class _Teori extends _Bagian {
  const _Teori(this.pelajaran, this.isi);

  final Pelajaran pelajaran;
  final Teori isi;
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
      _Judul(p, widget.sesi.posisi[i]),
      _Pengantar(p, widget.sesi.posisi[i]),
      if (p.teori case final isi?) _Teori(p, isi),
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
  /// awal. Di versi development, begitu juga yang tinggal latihannya, supaya
  /// yang meninjau selalu melihat halaman judulnya.
  int _mulai() {
    final LayarSesi(:sesi, :jalur, :kemajuan) = widget;
    if (sesi.sudahSelesai(kemajuan) ||
        jalur.bebas && sesi.sudahLulus(kemajuan)) {
      return 0;
    }
    final ke = _bagian.indexWhere(
      (b) => switch (b) {
        _Judul(:final pelajaran) => !kemajuan.sudahLulus(pelajaran.id),
        _Pengantar() || _Teori() || _Penjelasan() || _Cek() => false,
        _Ringkasan() || _Latihan() || _Ayat() || _Selesai() => true,
      },
    );
    return ke < 0 ? 0 : ke;
  }

  void _buka(int ke) => setState(() => _ke = ke);

  void _lanjut() => _buka(_ke + 1);

  /// Tulisan tombol yang membuka bagian sesudah ini.
  String get _namaLanjut => switch (_bagian.elementAtOrNull(_ke + 1)) {
    _Judul(:final pelajaran) => switch (pelajaran.sebutan) {
      final sebutan? => 'Lanjut ke $sebutan',
      null => 'Lanjut',
    },
    _Ringkasan() => 'Lihat ringkasan',
    _Latihan() => 'Mulai latihan',
    _Selesai() => 'Selesai',
    _Pengantar() ||
    _Teori() ||
    _Penjelasan() ||
    _Cek() ||
    _Ayat() ||
    null => 'Lanjut',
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
    // Halaman judul, penjelasan singkat, teori, dan latihan punya hitungannya sendiri, dan hasil bukan
    // bagian belajar.
    bool dihitung(_Bagian b) =>
        b is _Penjelasan || b is _Cek || b is _Ringkasan;
    final letak = (
      ke: _bagian.take(_ke + 1).where(dihitung).length,
      dari: _bagian.where(dihitung).length,
    );
    final bagian = _bagian[_ke];
    final pelajaran = switch (bagian) {
      _Judul(:final pelajaran) ||
      _Pengantar(:final pelajaran) ||
      _Teori(:final pelajaran) ||
      _Penjelasan(:final pelajaran) ||
      _Cek(:final pelajaran) => pelajaran,
      _ => sesi.pelajaran.lastOrNull,
    };
    final layar = KeyedSubtree(
      key: ValueKey(_ke),
      child: switch (bagian) {
        _Judul(:final pelajaran, :final posisi) => LayarJudul(
          pelajaran,
          posisi: posisi,
          keluar: keluar,
          masuk: _lanjut,
        ),
        _Pengantar(:final pelajaran, :final posisi) => LayarPengantar(
          pelajaran,
          posisi: posisi,
          kemajuan: kemajuan,
          keluar: keluar,
          mulai: _lanjut,
        ),
        _Teori(:final pelajaran, :final isi) => LayarTeori(
          pelajaran,
          isi,
          keluar: keluar,
          selesai: _lanjut,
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
          materi: sesi.materi,
          warna: sesi.pelajaran.last.warna,
          bagian: letak,
          keluar: keluar,
          bacaLagi: () => _buka(_bagian.indexWhere((b) => b is _Penjelasan)),
          namaLanjut: _namaLanjut,
          lanjut: _lanjut,
        ),
        _Latihan() => LayarLatihan(
          sesi.latihan,
          // Judul penutup sudah ada di layarnya.
          materi: sesi is Penutup ? null : sesi.materi,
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
    return pelajaran == null
        ? layar
        : KamusIstilah.dilihatDari(
            pelajaran.id,
            context: context,
            child: layar,
          );
  }
}

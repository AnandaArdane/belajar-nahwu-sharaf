import 'package:material_ui/material_ui.dart';

import '../data/ketuk_tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../latihan/latihan.dart';
import 'kartu.dart';
import 'kerangka_soal.dart';
import 'teks_arab.dart';
import 'tombol.dart';
import 'umpan_balik.dart';

/// Satu soal `ketuk-tanda`, dari judul sampai tombol di bawah layar. Setelah
/// sempat salah mengetuk atau salah memilih "Tidak ada tanda", soalnya keliru.
class KetukTanda extends StatefulWidget {
  const KetukTanda(this.latihan, this.soal, {super.key, required this.giliran});

  final LatihanKetukTanda latihan;
  final SoalKetukTanda soal;
  final Giliran giliran;

  @override
  State<KetukTanda> createState() => _KetukTandaState();
}

class _KetukTandaState extends State<KetukTanda> {
  final _diketuk = <int>{};
  int? _terakhirDiketuk;

  /// "Tidak ada tanda" adalah pilihan terakhir.
  bool _tidakAda = false;
  bool _keliru = false;

  Map<int, String> get _tanda => widget.soal.tanda;

  bool get _beres =>
      _tanda.isEmpty ? _tidakAda : _tanda.keys.every(_diketuk.contains);

  void _ketuk(int i) => _jawab(() {
    _diketuk.add(i);
    _terakhirDiketuk = i;
    _tidakAda = false;
    _keliru |= !_tanda.containsKey(i);
  });

  void _pilihTidakAda() => _jawab(() {
    _tidakAda = true;
    _keliru |= _tanda.isNotEmpty;
  });

  void _jawab(VoidCallback ubah) {
    setState(ubah);
    if (_beres) widget.giliran.jawab(benar: !_keliru);
  }

  UmpanBalik get _umpan {
    final KetukTanda(:latihan, :soal, :giliran) = widget;
    if (_beres) {
      return UmpanBalik.berIstilah(
        judul: _tanda.isEmpty ? 'Benar, tidak ada' : 'Benar',
        kalimat: [
          ...soal.alasan,
          if (_keliru && giliran.putaran)
            (teks: giliran.kalimatUlang, istilah: null),
        ],
        tandai: giliran.tandai,
      );
    }
    if (_tidakAda) {
      return UmpanBalik(judul: 'Masih ada tandanya', isi: latihan.terlewat);
    }
    return switch (_terakhirDiketuk) {
      null => UmpanBalik(
        judul: 'Di mana tandanya?',
        isi: giliran.petunjuk(latihan.petunjuk),
      ),
      final i when _tanda.containsKey(i) => const UmpanBalik(
        judul: 'Benar, masih ada lagi',
        isi: 'Cari satu tanda lagi di kata ini.',
      ),
      _ => UmpanBalik(judul: 'Bukan di situ', isi: latihan.bukan),
    };
  }

  @override
  Widget build(BuildContext context) {
    final KetukTanda(:latihan, :soal, :giliran) = widget;
    // Kalau keliru, soalnya masih akan diulang.
    final habis = giliran.terakhir && !_keliru;
    final akhir = giliran.teksAkhir;
    return KerangkaSoal(
      judul: latihan.judul,
      isi: _KartuPotongan(
        soal,
        diketuk: _diketuk,
        ketuk: _beres ? null : _ketuk,
      ),
      umpan: _umpan,
      tombol: !_beres
          ? Tombol(
              'Tidak ada tanda',
              gaya: GayaTombol.garis,
              ketuk: _pilihTidakAda,
            )
          : habis && akhir != null
          ? Tombol(akhir, gaya: GayaTombol.maju, ketuk: giliran.lanjut)
          : Tombol(
              habis || giliran.putaran ? 'Lanjut' : 'Kata berikutnya',
              ketuk: giliran.lanjut,
            ),
    );
  }
}

/// Katanya utuh di atas, lalu bagian-bagiannya yang bisa diketuk.
class _KartuPotongan extends StatelessWidget {
  const _KartuPotongan(this.soal, {required this.diketuk, required this.ketuk});

  final SoalKetukTanda soal;
  final Set<int> diketuk;
  final void Function(int)? ketuk;

  @override
  Widget build(BuildContext context) {
    final SoalKetukTanda(:kata, :tanda) = soal;
    // Satu huruf untuk semuanya, supaya potongannya mirip dengan kata utuhnya.
    final huruf = HurufArab.untuk(kata.teks);
    return KartuKata(
      jenis: JenisKartu.isim,
      jarak: const EdgeInsets.all(14),
      child: Column(
        children: [
          _Arab(kata.teks, ukuran: 60, huruf: huruf),
          const SizedBox(height: 4),
          Text('${kata.surah} ayat ${kata.ayat}', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              textDirection: TextDirection.rtl,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final (i, teks) in bagianTerpisah(kata.bagian).indexed)
                  Expanded(
                    child: _Potongan(
                      teks,
                      huruf: huruf,
                      diketuk: diketuk.contains(i),
                      tanda: tanda[i],
                      ketuk: ketuk == null ? null : () => ketuk!(i),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Potongan extends StatelessWidget {
  const _Potongan(
    this.teks, {
    required this.huruf,
    required this.diketuk,
    required this.tanda,
    required this.ketuk,
  });

  final String teks;
  final HurufArab huruf;
  final bool diketuk;

  /// Nama tandanya, atau kosong kalau bagian ini bukan tanda.
  final String? tanda;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) {
    final warna = !diketuk
        ? Warna.latar
        : tanda == null
        ? Warna.isimPudar
        : Warna.kuning;
    return Semantics(
      button: true,
      enabled: ketuk != null,
      child: Material(
        color: warna,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ketuk,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 142),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Arab(teks, ukuran: 48, huruf: huruf, warna: Warna.ungu),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 20),
                    child: Text(
                      !diketuk ? '' : tanda ?? 'Bukan',
                      textAlign: TextAlign.center,
                      style: Huruf.label.copyWith(color: Warna.ungu),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mengecil kalau lebih lebar dari tempatnya, supaya tidak terpotong.
class _Arab extends StatelessWidget {
  const _Arab(
    this.teks, {
    required this.ukuran,
    required this.huruf,
    this.warna,
  });

  final String teks;
  final double ukuran;
  final HurufArab huruf;
  final Color? warna;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: TeksArab(
        [PotonganArab(teks)],
        ukuran: ukuran,
        tinggi: 1.8,
        huruf: huruf,
        warna: warna,
      ),
    );
  }
}

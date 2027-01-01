import 'package:material_ui/material_ui.dart';

import '../data/teori.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/gambar_kitab.dart';
import '../komponen/kalimat.dart';
import '../komponen/kartu.dart';
import 'teori.dart';

/// Halaman terakhir teori: memenuhi permintaan dengan mengetuk, satu per satu.
/// Tidak dinilai, dan boleh dicoba sampai benar.
class LayarCoba extends StatefulWidget {
  const LayarCoba(
    this.coba, {
    super.key,
    required this.jenis,
    required this.mundur,
    required this.selesai,
  });

  final CobaSendiri coba;
  final JenisKartu jenis;
  final VoidCallback mundur;
  final VoidCallback selesai;

  @override
  State<LayarCoba> createState() => _LayarCobaState();
}

class _LayarCobaState extends State<LayarCoba> {
  int _ke = 0;

  /// Yang diketuk di ronde ini.
  int? _pilih;

  /// Yang dipilih di ronde sebelumnya.
  int? _tadi;
  final _hasil = GlobalKey();

  RondeCoba get _ronde => widget.coba.ronde[_ke];
  bool _benar(int i) => _ronde.benar?.contains(i) ?? i == _tadi;
  bool get _selesai => _pilih != null && _benar(_pilih!);

  void _ketuk(int i) {
    setState(() => _pilih = i);
    // Di layar kecil, penjelasannya bisa ada di bawah layar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hasil = _hasil.currentContext;
      if (hasil == null || !hasil.mounted) return;
      Scrollable.ensureVisible(
        hasil,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(hasil)
            ? Duration.zero
            : const Duration(milliseconds: 250),
      );
    });
  }

  void _lanjut() {
    if (_ke == widget.coba.ronde.length - 1) return widget.selesai();
    setState(() {
      _tadi = _pilih;
      _pilih = null;
      _ke++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return IsiTeori(
      judul: widget.coba.judul,
      mundur: widget.mundur,
      lanjut: _selesai ? _lanjut : null,
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KartuKata(
            jenis: widget.jenis,
            jarak: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [_Permintaan(_ronde.minta), _pilihan(context)],
            ),
          ),
          Padding(
            key: _hasil,
            padding: const EdgeInsets.fromLTRB(2, 16, 2, 0),
            child: Semantics(
              liveRegion: true,
              child: _selesai
                  ? _Hasil(_ronde, tanda: widget.jenis.tandaPutih)
                  : _tulisan(_pilih == null ? _ronde.ajak : _ronde.salah!),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pilihan(BuildContext context) {
    final pilihan = _ronde.pilihan;
    final biasa = pilihan.length.isOdd || pilihan.length > 4 ? 3 : 2;
    final kolom = hurufBesar(context) && pilihan.first is Ubin
        ? biasa - 1
        : biasa;
    return Column(
      spacing: 10,
      children: [
        for (var awal = 0; awal < pilihan.length; awal += kolom)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                for (var i = awal; i < awal + kolom; i++)
                  Expanded(
                    child: i < pilihan.length
                        ? _satu(i, pilihan[i])
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _satu(int i, PilihanCoba pilihan) {
    final keliru = i == _pilih && !_selesai;
    final ketuk = _selesai ? null : () => _ketuk(i);
    final redup = _selesai ? i != _pilih : keliru && pilihan is Kitab;
    return Opacity(
      opacity: redup ? 0.4 : 1,
      child: switch (pilihan) {
        Ubin() => _GambarUbin(
          pilihan,
          latar: keliru
              ? Warna.pudar
              : i == _pilih
              ? Warna.kuning
              : Warna.latar,
          ketuk: ketuk,
        ),
        Kitab(:final nomor) => TombolKitab(
          nomor,
          // Pitanya tetap di kitab yang tadi diambil.
          berpita: i == (_ke == 0 ? _pilih : _tadi),
          ketuk: ketuk,
        ),
      },
    );
  }
}

Widget _tulisan(String teks, {bool tautkan = false}) => Kalimat(
  [(teks: teks, istilah: null)],
  gaya: Huruf.penjelasan.copyWith(height: 25 / 17),
  tautkan: tautkan,
);

/// Permintaannya, seperti ucapan seseorang.
class _Permintaan extends StatelessWidget {
  const _Permintaan(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    const besar = Radius.circular(22);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Warna.latar,
        borderRadius: BorderRadius.only(
          topLeft: besar,
          topRight: besar,
          bottomRight: besar,
          bottomLeft: Radius.circular(6),
        ),
      ),
      child: Semantics(
        liveRegion: true,
        child: Kalimat(
          [(teks: teks, istilah: null)],
          gaya: Huruf.pilihan.copyWith(
            fontSize: 18,
            height: 24 / 18,
            color: Warna.tinta,
          ),
        ),
      ),
    );
  }
}

class _GambarUbin extends StatelessWidget {
  const _GambarUbin(this.ubin, {required this.latar, required this.ketuk});

  final Ubin ubin;
  final Color latar;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) {
    final Ubin(:kata, :teks) = ubin;
    return Semantics(
      button: true,
      enabled: ketuk != null,
      child: Material(
        color: latar,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ketuk,
          child: Container(
            constraints: const BoxConstraints(minHeight: 92),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (kata != null) KataPolos(kata, ukuran: 26),
                if (teks != null)
                  _muat(
                    teks,
                    kata == null
                        ? Huruf.pilihan.copyWith(fontSize: 16, height: 20 / 16)
                        : Huruf.kecil.copyWith(height: 18 / 14),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Satu kata panjang dikecilkan, supaya tidak terpotong di tengah kata.
  Widget _muat(String teks, TextStyle gaya) {
    final tulisan = Text(
      teks,
      textAlign: TextAlign.center,
      style: gaya.copyWith(color: Warna.tinta),
    );
    return teks.contains(' ')
        ? tulisan
        : FittedBox(fit: BoxFit.scaleDown, child: tulisan);
  }
}

class _Hasil extends StatelessWidget {
  const _Hasil(this.ronde, {required this.tanda});

  final RondeCoba ronde;

  /// Warna bagian kata yang ditandai.
  final Color tanda;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NamaDanKata(
          nama: Text(
            ronde.nama,
            style: Huruf.judulLayar.copyWith(fontSize: 24, height: 30 / 24),
          ),
          kata: switch (ronde.kata) {
            final kata? => KataPolos(kata, ukuran: 36, tanda: tanda),
            null => null,
          },
        ),
        const SizedBox(height: 2),
        _tulisan(ronde.isi, tautkan: true),
      ],
    );
  }
}

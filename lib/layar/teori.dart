import 'package:material_ui/material_ui.dart';

import '../data/pelajaran.dart';
import '../data/teori.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/garis_putus.dart';
import '../komponen/ikon.dart';
import '../komponen/kalimat.dart';
import '../komponen/kartu.dart';
import '../komponen/kartu_visual.dart';
import '../komponen/label_materi.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';
import 'coba_sendiri.dart';

enum _Halaman {
  arti('Arti'),
  ciri('Ciri-ciri'),
  dalam('Lebih dalam'),
  coba('Coba');

  const _Halaman(this.nama);

  final String nama;
}

/// Teori satu pelajaran sebelum penjelasannya: arti, ciri-ciri, lebih dalam,
/// lalu coba sendiri.
class LayarTeori extends StatefulWidget {
  const LayarTeori(
    this.pelajaran,
    this.teori, {
    super.key,
    required this.keluar,
    required this.selesai,
  });

  final Pelajaran pelajaran;
  final Teori teori;
  final VoidCallback keluar;

  /// Dipanggil setelah coba sendiri.
  final VoidCallback selesai;

  @override
  State<LayarTeori> createState() => _LayarTeoriState();
}

class _LayarTeoriState extends State<LayarTeori> {
  var _halaman = _Halaman.arti;

  void _pindah(int langkah) =>
      setState(() => _halaman = _Halaman.values[_halaman.index + langkah]);

  @override
  Widget build(BuildContext context) {
    final LayarTeori(:teori, :pelajaran) = widget;
    final jenis = pelajaran.warna;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Kepala(pelajaran.pendek, ke: _halaman, keluar: widget.keluar),
            Expanded(
              child: KeyedSubtree(
                // Setiap halaman mulai dari atas lagi.
                key: ValueKey(_halaman),
                child: switch (_halaman) {
                  _Halaman.arti => _susun(
                    judul: 'Apa artinya?',
                    isi: _Arti(teori, jenis: jenis),
                  ),
                  _Halaman.ciri => _susun(
                    judul: 'Apa ciri-cirinya?',
                    isi: _Ciri(teori, jenis: jenis),
                  ),
                  _Halaman.dalam => _susun(
                    judul: teori.dalam.judul,
                    isi: _Dalam(teori),
                    lanjut: 'Coba sendiri',
                  ),
                  _Halaman.coba => LayarCoba(
                    teori.coba,
                    jenis: jenis,
                    mundur: () => _pindah(-1),
                    selesai: widget.selesai,
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _susun({
    required String judul,
    required Widget isi,
    String lanjut = 'Lanjut',
  }) => IsiTeori(
    judul: judul,
    isi: isi,
    mundur: _halaman == _Halaman.arti ? null : () => _pindah(-1),
    namaLanjut: lanjut,
    lanjut: () => _pindah(1),
  );
}

/// Keluar, nama materi, dan keempat halamannya.
class _Kepala extends StatelessWidget {
  const _Kepala(this.materi, {required this.ke, required this.keluar});

  final String materi;
  final _Halaman ke;
  final VoidCallback keluar;

  static final _gaya = Huruf.kecil.copyWith(
    height: 18 / 14,
    color: Warna.tintaRedup,
  );

  @override
  Widget build(BuildContext context) {
    // Baris ini selalu terlihat, jadi pembesaran hurufnya dibatasi.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 18, 20, 6),
        child: Row(
          spacing: 8,
          children: [
            TombolSilang(nama: 'Keluar dari pelajaran', ketuk: keluar),
            Expanded(
              child: LabelMateri(
                materi,
                jarak: 3,
                kemajuan: Semantics(
                  label:
                      'Halaman ${ke.index + 1} dari ${_Halaman.values.length}: ${ke.nama}',
                  excludeSemantics: true,
                  child: Wrap(
                    spacing: 12,
                    children: [
                      for (final h in _Halaman.values)
                        Container(
                          decoration: h == ke
                              ? const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Warna.kuning,
                                      width: 3,
                                    ),
                                  ),
                                )
                              : null,
                          child: Text(
                            h.nama,
                            style: h == ke
                                ? _gaya.copyWith(
                                    color: Warna.ungu,
                                    fontWeight: FontWeight.w600,
                                  )
                                : _gaya,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Judul, isi yang bisa digulir, dan tombol di bawahnya.
class IsiTeori extends StatelessWidget {
  const IsiTeori({
    super.key,
    required this.judul,
    required this.isi,
    this.mundur,
    this.namaLanjut = 'Lanjut',
    required this.lanjut,
  });

  final String judul;
  final Widget isi;

  /// Kosong di halaman pertama.
  final VoidCallback? mundur;
  final String namaLanjut;

  /// Kosong kalau belum boleh lanjut.
  final VoidCallback? lanjut;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(judul, style: Huruf.judulLayar),
                ),
                const SizedBox(height: 14),
                isi,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Row(
            spacing: 10,
            children: [
              if (mundur != null)
                TombolIkon(
                  GambarIkon.panahKiri,
                  nama: 'Halaman sebelumnya',
                  ketuk: mundur,
                ),
              Expanded(child: Tombol(namaLanjut, ketuk: lanjut)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Kata Arab di halaman teori. Semua tanwin memakai huruf yang sama, supaya
/// bentuknya mudah dibandingkan.
class KataTeori extends StatelessWidget {
  const KataTeori(
    this.kata, {
    super.key,
    required this.jenis,
    required this.ukuran,
    this.tinggi = 1.75,
  });

  final KataArab kata;
  final JenisKartu jenis;
  final double ukuran;
  final double tinggi;

  @override
  Widget build(BuildContext context) => KataKartu(
    kata,
    jenis: jenis,
    ukuran: ukuran,
    tinggi: tinggi,
    huruf: HurufArab.bertanwin(kata.teks),
  );
}

/// Kata polos di atas latar putih atau kuning.
class KataPolos extends StatelessWidget {
  const KataPolos(this.kata, {super.key, required this.ukuran, this.tanda});

  final KataArab kata;
  final double ukuran;

  /// Warna bagian yang ditandai. Kosong berarti tidak diwarnai.
  final Color? tanda;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: TeksArab(
      [
        for (final (i, teks) in kata.bagian.indexed)
          PotonganArab(teks, warna: kata.tandai.contains(i) ? tanda : null),
      ],
      ukuran: ukuran,
      tinggi: ukuran == 36 ? 1.75 : 2,
      warna: Warna.tinta,
      huruf: HurufArab.bertanwin(kata.teks),
    ),
  );
}

/// Nama di kiri dan contohnya di kanan. Kalau tidak muat, contohnya turun.
class NamaDanKata extends StatelessWidget {
  const NamaDanKata({super.key, required this.nama, this.kata});

  final Widget nama;
  final Widget? kata;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      children: [nama, ?kata],
    ),
  );
}

/// Huruf yang diperbesar tidak menyisakan tempat untuk dua kolom.
bool hurufBesar(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 13;

class _Arti extends StatelessWidget {
  const _Arti(this.teori, {required this.jenis});

  final Teori teori;
  final JenisKartu jenis;

  @override
  Widget build(BuildContext context) {
    final Teori(:arti, :catatan) = teori;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, kartu) in arti.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _kartu(kartu, kedua: i > 0),
          ),
        const SizedBox(height: 4),
        KotakCatatan('Kenapa perlu tahu?', isi: catatan),
      ],
    );
  }

  Widget _kartu(KartuArti kartu, {required bool kedua}) {
    // Kartu kedua dibedakan warnanya: ungu, atau ungu muda kalau sudah ungu.
    final panel = kedua && jenis == JenisKartu.netral;
    final warna = kedua ? JenisKartu.netral : jenis;
    const jarak = EdgeInsets.fromLTRB(20, 12, 20, 16);
    final isi = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NamaDanKata(
          nama: Text(
            kartu.nama,
            style: Huruf.judulLayar.copyWith(
              height: 32 / 26,
              color: warna.terang ? warna.tulisan : warna.tanda,
            ),
          ),
          kata: KataTeori(
            kartu.kata,
            jenis: warna,
            ukuran: teori.arti.length > 1 || kartu.kata.teks.contains(' ')
                ? 44
                : 64,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          kartu.arti,
          style: Huruf.pilihan.copyWith(
            fontSize: 19,
            height: 25 / 19,
            color: warna.tulisan,
          ),
        ),
        const SizedBox(height: 6),
        Kalimat(
          kartu.isi,
          gaya: Huruf.isi.copyWith(height: 22 / 16, color: warna.tulisan),
        ),
      ],
    );
    return panel
        ? PanelKartu(jenis: warna, lengkung: 28, jarak: jarak, child: isi)
        : KartuKata(jenis: warna, jarak: jarak, child: isi);
  }
}

final _gayaIsi = Huruf.isi.copyWith(height: 24 / 16);

/// Kotak keterangan yang dibuka dengan tulisan tebal.
class KotakCatatan extends StatelessWidget {
  const KotakCatatan(
    this.pembuka, {
    super.key,
    required this.isi,
    this.warna = Warna.lembut,
  });

  final String pembuka;
  final List<PotonganKalimat> isi;
  final Color warna;

  @override
  Widget build(BuildContext context) => KartuKeterangan(
    warna: warna,
    child: Kalimat(
      isi,
      pembuka: pembuka,
      gaya: _gayaIsi.copyWith(color: Warna.tinta),
    ),
  );
}

class _Ciri extends StatelessWidget {
  const _Ciri(this.teori, {required this.jenis});

  final Teori teori;
  final JenisKartu jenis;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final grup in teori.ciri) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 6, 2, 6),
            child: Semantics(
              header: true,
              child: Text(
                grup.judul,
                style: Huruf.tombol.copyWith(height: 25 / 17),
              ),
            ),
          ),
          for (final baris in grup.baris)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _baris(context, baris),
            ),
        ],
        const SizedBox(height: 4),
        KotakCatatan('Awas:', isi: teori.awas, warna: Warna.kuningLembut),
      ],
    );
  }

  Widget _baris(BuildContext context, BarisTeori baris) {
    final tulisan = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Kalimat(
          baris.teks,
          gaya: Huruf.isi.copyWith(
            height: 21 / 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Kalimat(baris.ket, gaya: Huruf.keterangan.copyWith(height: 20 / 15)),
      ],
    );
    final kata = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 112, maxWidth: 164),
      child: KartuKata(
        jenis: jenis,
        lengkung: 14,
        jarak: const EdgeInsets.fromLTRB(12, 2, 12, 8),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: KataTeori(baris.kata!, jenis: jenis, ukuran: 28, tinggi: 2),
        ),
      ),
    );
    return KartuKeterangan(
      lengkung: 20,
      jarak: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: hurufBesar(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                tulisan,
                Align(alignment: Alignment.centerLeft, child: kata),
              ],
            )
          : Row(
              spacing: 12,
              children: [
                Expanded(child: tulisan),
                kata,
              ],
            ),
    );
  }
}

class _Dalam extends StatelessWidget {
  const _Dalam(this.teori);

  final Teori teori;

  @override
  Widget build(BuildContext context) {
    final (judul: _, :isi, :baris, :rujukan) = teori.dalam;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 12),
          child: Kalimat(isi, gaya: _gayaIsi),
        ),
        for (final (i, b) in baris.indexed) _baris(context, b, bergaris: i > 0),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 12, 2, 0),
          child: Text(
            'Rujukan: $rujukan',
            style: Huruf.kecil.copyWith(
              height: 20 / 14,
              color: Warna.tintaRedup,
            ),
          ),
        ),
      ],
    );
  }

  Widget _baris(BuildContext context, BarisTeori b, {required bool bergaris}) {
    final kata = switch (b.kata) {
      final kata? => KataPolos(kata, ukuran: 28),
      null => null,
    };
    final besar = hurufBesar(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      decoration: bergaris
          ? const BoxDecoration(
              border: Border(top: BorderSide(color: Warna.pudar, width: 2)),
            )
          : null,
      child: Row(
        spacing: 12,
        children: [
          b.kata == null ? const _Nanti() : const _Kenal(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Kalimat(b.teks, gaya: Huruf.isi.copyWith(height: 21 / 16)),
                Kalimat(
                  b.ket,
                  gaya: Huruf.kecil.copyWith(
                    height: 19 / 14,
                    color: Warna.tintaRedup,
                  ),
                ),
                if (besar && kata != null)
                  Align(alignment: Alignment.centerLeft, child: kata),
              ],
            ),
          ),
          if (!besar && kata != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: kata,
            ),
        ],
      ),
    );
  }
}

const _lingkaran = 28.0;

/// Sudah dikenal, atau dipelajari hari ini.
class _Kenal extends StatelessWidget {
  const _Kenal();

  @override
  Widget build(BuildContext context) => Container(
    width: _lingkaran,
    height: _lingkaran,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: Warna.kuning,
      shape: BoxShape.circle,
    ),
    child: const Ikon(
      GambarIkon.centang,
      ukuran: 18,
      tebal: 3,
      warna: Warna.ungu,
    ),
  );
}

class _Nanti extends StatelessWidget {
  const _Nanti();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Dipelajari nanti',
    child: const CustomPaint(
      size: Size.square(_lingkaran),
      painter: GarisPutus(tebal: 2, lengkung: _lingkaran / 2),
    ),
  );
}

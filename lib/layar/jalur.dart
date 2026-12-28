import 'package:material_ui/material_ui.dart';

import '../data/jalur.dart';
import '../data/kemajuan.dart';
import '../data/sesi.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/ikon.dart';
import '../komponen/kotak_tanda.dart';
import '../komponen/lembar_besok.dart';

/// Semua tahap berurutan. Tahap yang sedang dikerjakan menampilkan sesinya. Di
/// versi development, semua tahap menampilkannya.
class LayarJalur extends StatelessWidget {
  const LayarJalur(
    this.jalur, {
    super.key,
    required this.kemajuan,
    required this.buka,
    required this.latihan,
    this.sumber,
  });

  final Jalur jalur;
  final Kemajuan kemajuan;
  final ValueChanged<Sesi> buka;

  /// Memulai putaran latihan, dari penjelasan sesi yang terbuka besok.
  final VoidCallback latihan;

  /// Membuka sumber data. Tombolnya tidak tampil kalau kosong.
  final VoidCallback? sumber;

  @override
  Widget build(BuildContext context) {
    final sekarang = jalur.tahapSekarang(kemajuan);
    final letak = jalur.tahap.indexOf(sekarang);
    Widget sesiTahap(TahapJalur t) => _TahapSekarang(
      t,
      keadaan: (s) => jalur.keadaan(s, kemajuan),
      buka: buka,
      latihan: latihan,
    );
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Kepala(sumber: sumber),
            if (jalur.bebas)
              for (final t in jalur.tahap) ...[
                sesiTahap(t),
                const SizedBox(height: 12),
              ]
            else ...[
              for (final (i, t) in jalur.tahap.take(letak).indexed)
                _Tahap(
                  t,
                  selesai: t.sudahSelesai(kemajuan),
                  garis: i < letak - 1,
                ),
              sesiTahap(sekarang),
              const SizedBox(height: 4),
              for (final t in jalur.tahap.skip(letak + 1))
                _Tahap(t, selesai: t.sudahSelesai(kemajuan), garis: true),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Kepala extends StatelessWidget {
  const _Kepala({required this.sumber});

  final VoidCallback? sumber;

  @override
  Widget build(BuildContext context) {
    final sumber = this.sumber;
    return Stack(
      children: [
        Padding(
          // Di desain 26 dan 6. Flutter menggambar hurufnya 1 lebih bawah.
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(right: sumber == null ? 0 : 38),
                child: Semantics(
                  header: true,
                  child: Text(
                    'Jalur belajar',
                    style: Huruf.judulLayar.copyWith(height: 1.15),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Satu sesi baru setiap hari. Yang sudah selesai boleh diulang.',
                style: Huruf.isi.copyWith(color: Warna.tintaRedup),
              ),
            ],
          ),
        ),
        if (sumber != null)
          Positioned(
            top: 16,
            right: 10,
            child: Semantics(
              button: true,
              label: 'Sumber data dan soal yang ditandai',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: sumber,
                child: const SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: Ikon(GambarIkon.keterangan, warna: Warna.ungu),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Nomor extends StatelessWidget {
  const _Nomor(this.nomor, {required this.warna});

  final int nomor;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$nomor',
          style: Huruf.judulLayar.copyWith(
            fontSize: 30,
            height: 1.45,
            color: warna,
          ),
        ),
      ),
    );
  }
}

/// Kata seperti al-Quran tidak dipenggal di tanda hubungnya.
String _utuh(String nama) => nama.replaceAll('-', '-\u2060');

/// Tahap yang tidak sedang dikerjakan.
class _Tahap extends StatelessWidget {
  const _Tahap(this.tahap, {required this.selesai, required this.garis});

  final TahapJalur tahap;
  final bool selesai;

  /// Garis di bawahnya.
  final bool garis;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      value: selesai ? 'Selesai' : 'Belum terbuka',
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        constraints: BoxConstraints(minHeight: garis ? 73 : 72),
        decoration: garis
            ? const BoxDecoration(
                border: Border(bottom: BorderSide(color: Warna.pudar)),
              )
            : null,
        child: Row(
          children: [
            _Nomor(tahap.nomor, warna: Warna.unguSedang),
            const SizedBox(width: 14),
            Expanded(
              // Nama dua baris tidak menempel ke tepi. Bawahnya lebih 2, karena
              // pembulatan tinggi baris menurunkan kedua tulisannya.
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_utuh(tahap.nama), style: Huruf.tombol),
                    Text(
                      tahap.isi,
                      style: Huruf.kecil.copyWith(color: Warna.tintaRedup),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),
            if (selesai)
              const KotakTanda.selesai()
            else
              const Ikon(
                GambarIkon.gembok,
                ukuran: 18,
                warna: Warna.tintaRedup,
              ),
          ],
        ),
      ),
    );
  }
}

class _TahapSekarang extends StatelessWidget {
  const _TahapSekarang(
    this.tahap, {
    required this.keadaan,
    required this.buka,
    required this.latihan,
  });

  final TahapJalur tahap;
  final KeadaanSesi Function(SesiJalur) keadaan;
  final ValueChanged<Sesi> buka;
  final VoidCallback latihan;

  @override
  Widget build(BuildContext context) {
    final jenis = tahap.jenis;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: const BoxDecoration(
        color: Warna.ungu,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 14,
            children: [
              _Nomor(tahap.nomor, warna: Warna.kuning),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    _utuh(tahap.nama),
                    style: Huruf.judulBagian.copyWith(
                      height: 1.45,
                      color: Warna.latar,
                    ),
                  ),
                ),
              ),
              if (jenis != null) _BentukJenis(jenis),
            ],
          ),
          const SizedBox(height: 8),
          for (final s in tahap.sesi)
            _BarisSesi(s, keadaan(s), buka: buka, latihan: latihan),
        ],
      ),
    );
  }
}

/// Bentuk kecil untuk jenis kata: isim kotak, fi'il lingkaran, huruf wajik.
/// Sama dengan pilihan di latihan pilah kata.
class _BentukJenis extends StatelessWidget {
  const _BentukJenis(this.jenis);

  final JenisKartu jenis;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(20),
      painter: _PelukisBentuk(jenis),
    );
  }
}

class _PelukisBentuk extends CustomPainter {
  const _PelukisBentuk(this.jenis);

  final JenisKartu jenis;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 16);
    final kuas = Paint()..color = jenis.latar;
    const tengah = Offset(8, 8);
    void kotak(double sisi) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCircle(center: tengah, radius: sisi / 2),
        const Radius.circular(2),
      ),
      kuas,
    );
    switch (jenis) {
      case JenisKartu.isim || JenisKartu.netral:
        kotak(14);
      case JenisKartu.fiil:
        canvas.drawCircle(tengah, 7, kuas);
      case JenisKartu.huruf:
        canvas
          ..translate(8, 8)
          ..rotate(0.7853981633974483)
          ..translate(-8, -8);
        kotak(11);
    }
  }

  @override
  bool shouldRepaint(_PelukisBentuk lama) => jenis != lama.jenis;
}

class _BarisSesi extends StatelessWidget {
  const _BarisSesi(
    this.baris,
    this.keadaan, {
    required this.buka,
    required this.latihan,
  });

  final SesiJalur baris;
  final KeadaanSesi keadaan;
  final ValueChanged<Sesi> buka;
  final VoidCallback latihan;

  @override
  Widget build(BuildContext context) {
    final ketuk = switch (keadaan) {
      KeadaanSesi.selesai ||
      KeadaanSesi.sekarang ||
      KeadaanSesi.terbuka => () => buka(baris.sesi!),
      KeadaanSesi.besok => () => bukaLembarBesok(context, latihan: latihan),
      KeadaanSesi.terkunci || KeadaanSesi.belumAda => null,
    };
    final keterangan = switch (keadaan) {
      KeadaanSesi.selesai => 'Selesai',
      KeadaanSesi.sekarang => 'Hari ini',
      KeadaanSesi.besok => 'Terbuka besok',
      KeadaanSesi.belumAda => 'Segera',
      KeadaanSesi.terbuka || KeadaanSesi.terkunci => null,
    };
    return Semantics(
      container: true,
      button: ketuk != null,
      value: keadaan == KeadaanSesi.terkunci ? 'Belum terbuka' : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ketuk,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Row(
            spacing: 12,
            children: [
              switch (keadaan) {
                KeadaanSesi.selesai => const KotakTanda.selesai(),
                KeadaanSesi.sekarang || KeadaanSesi.terbuka => const KotakTanda(
                  latar: Warna.latar,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Warna.ungu,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(dimension: 12),
                  ),
                ),
                KeadaanSesi.besok ||
                KeadaanSesi.terkunci ||
                KeadaanSesi.belumAda => const KotakTanda(
                  tepi: BorderSide(color: Warna.garisPudar, width: 2),
                  child: Ikon(
                    GambarIkon.gembok,
                    ukuran: 18,
                    warna: Warna.terangRedup,
                  ),
                ),
              },
              Expanded(
                // Tanpa jarak ini, pembulatan tinggi baris menurunkannya.
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    baris.judul,
                    style: Huruf.isi.copyWith(
                      color: Warna.latar,
                      fontWeight: ketuk == null
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (keterangan != null)
                Text(
                  keterangan,
                  style: Huruf.kecil.copyWith(color: Warna.kuning),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

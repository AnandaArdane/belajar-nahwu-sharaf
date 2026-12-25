import 'package:belajar_nahwu_sharaf/gaya/huruf.dart';
import 'package:belajar_nahwu_sharaf/gaya/warna.dart';
import 'package:belajar_nahwu_sharaf/komponen/ikon.dart';
import 'package:belajar_nahwu_sharaf/komponen/kartu.dart';
import 'package:belajar_nahwu_sharaf/komponen/teks_arab.dart';
import 'package:belajar_nahwu_sharaf/komponen/tombol.dart';
import 'package:material_ui/material_ui.dart';

const _warna = {
  'latar': Warna.latar,
  'tinta': Warna.tinta,
  'tintaRedup': Warna.tintaRedup,
  'ungu': Warna.ungu,
  'unguSedang': Warna.unguSedang,
  'kuning': Warna.kuning,
  'lembut': Warna.lembut,
  'pudar': Warna.pudar,
  'garisPudar': Warna.garisPudar,
  'terangRedup': Warna.terangRedup,
  'isim': Warna.isim,
  'isimPanel': Warna.isimPanel,
  'fiil': Warna.fiil,
  'fiilPanel': Warna.fiilPanel,
  'fiilTanda': Warna.fiilTanda,
  'huruf': Warna.huruf,
  'hurufPanel': Warna.hurufPanel,
  'hurufTanda': Warna.hurufTanda,
};

const _huruf = {
  'judulLayar': Huruf.judulLayar,
  'judulBagian': Huruf.judulBagian,
  'judulKecil': Huruf.judulKecil,
  'penjelasan': Huruf.penjelasan,
  'tombol': Huruf.tombol,
  'pilihan': Huruf.pilihan,
  'isi': Huruf.isi,
  'keterangan': Huruf.keterangan,
  'kecil': Huruf.kecil,
  'label': Huruf.label,
};

/// Semua gaya dasar di satu layar, untuk tes golden dan percobaan di ponsel.
/// Bukan layar aplikasi. Isinya dari `test/data/gaya.json`.
class ContohGaya extends StatelessWidget {
  const ContohGaya(this.data, {super.key});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Warna.latar,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            const Text('Gaya dasar', style: Huruf.judulLayar),
            const Text('Warna', style: Huruf.judulBagian),
            _Kisi([
              for (final MapEntry(:key, :value) in _warna.entries)
                _ContohWarna(key, value),
            ], kolom: 3),
            const Text('Huruf', style: Huruf.judulBagian),
            for (final MapEntry(:key, :value) in _huruf.entries)
              Text(
                '$key ${value.fontSize!.round()}/${value.fontWeight!.value}',
                style: value,
              ),
            const Text('Tombol', style: Huruf.judulBagian),
            Tombol('Mulai sesi', panah: true, ketuk: () {}),
            Row(
              spacing: 10,
              children: [
                TombolIkon(
                  GambarIkon.panahKiri,
                  nama: 'Penjelasan sebelumnya',
                  ketuk: () {},
                ),
                Expanded(
                  child: Tombol(
                    'Saya paham, cek sekarang',
                    gaya: GayaTombol.maju,
                    ketuk: () {},
                  ),
                ),
              ],
            ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Tombol('Batal', gaya: GayaTombol.garis, ketuk: () {}),
                ),
                const Expanded(child: Tombol('Tandai', ketuk: null)),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TombolTeks('Baca lagi', ketuk: () {}),
            ),
            const Text('Kartu', style: Huruf.judulBagian),
            for (final k in data['kartu'] as List) _ContohKartu(k),
            const KartuKeterangan(
              child: Text(
                'Dua kali benar berturut-turut untuk membuka bagian berikutnya',
              ),
            ),
            const Text('Pilihan jawaban', style: Huruf.judulBagian),
            _Kisi([
              for (final p in data['pilihan'] as List)
                KartuPilihan(
                  keadaan: KeadaanPilihan.values.byName(p['keadaan']),
                  label: p['label'],
                  ketuk: () {},
                  child: Text(p['teks']),
                ),
            ], kolom: 2),
          ],
        ),
      ),
    );
  }
}

class _ContohKartu extends StatelessWidget {
  const _ContohKartu(this.data);

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final jenis = JenisKartu.values.byName(data['warna']);
    final tandai = data['tandai'] as List;
    return KartuKata(
      jenis: jenis,
      jarak: const EdgeInsets.all(18),
      child: PanelKartu(
        jenis: jenis,
        // Di layar sempit katanya turun ke bawah atau mengecil, tidak terpotong.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(data['sumber']),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: TeksArab(
                [
                  for (final (i, teks) in (data['bagian'] as List).indexed)
                    PotonganArab(
                      teks,
                      warna: tandai.contains(i) ? jenis.tanda : null,
                    ),
                ],
                ukuran: 44,
                tinggi: 1.75,
                warna: jenis.tulisan,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContohWarna extends StatelessWidget {
  const _ContohWarna(this.nama, this.warna);

  final String nama;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 40,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Warna.pudar),
          ),
        ),
        Text(nama, style: Huruf.label),
      ],
    );
  }
}

class _Kisi extends StatelessWidget {
  const _Kisi(this.isi, {required this.kolom});

  final List<Widget> isi;
  final int kolom;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        for (var i = 0; i < isi.length; i += kolom)
          Row(
            spacing: 10,
            children: [
              for (final w in isi.skip(i).take(kolom)) Expanded(child: w),
            ],
          ),
      ],
    );
  }
}

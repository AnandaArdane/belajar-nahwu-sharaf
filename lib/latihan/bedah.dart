import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/ayat.dart';
import '../data/pelajaran.dart';
import '../data/tanda.dart';
import '../gaya/huruf.dart';
import '../gaya/warna.dart';
import '../komponen/garis_putus.dart';
import '../komponen/ikon.dart';
import '../komponen/kalimat.dart';
import '../komponen/kerangka_ungu.dart';
import '../komponen/teks_arab.dart';
import '../komponen/tombol.dart';
import '../komponen/umpan_balik.dart';
import 'latihan.dart';

/// Membedah satu ayat: memilih kedudukan beberapa katanya, dengan bantuan yang
/// dibuka satu per satu. Satu soal adalah satu ayat.
class LatihanBedah extends Latihan {
  const LatihanBedah._(this.judul, this._soal);

  factory LatihanBedah.baca(Json json, Materi materi) =>
      LatihanBedah._(json['judul'], [
        for (final Json s in json['soal'])
          _Soal.baca(
            s,
            materi,
            pilihan: [for (final p in json['pilihan']) p['teks']],
          ),
      ]);

  final String judul;
  final List<_Soal> _soal;

  @override
  List<String> get idSoal => [for (final s in _soal) s.id];

  /// Kata pertama yang ditanyakan.
  @override
  String kataSoal(int soal) {
    final _Soal(:ayat, :kata) = _soal[soal];
    return ayat.kata[kata.first.letak];
  }

  @override
  String namaSoal(int soal) => judul;

  @override
  ({String nama, int jumlah}) hitungan(int soal) =>
      (nama: 'Kata selesai:', jumlah: _soal[soal].kata.length);

  @override
  bool get kepalaUngu => true;

  @override
  Widget tampilkan(int soal, Giliran giliran) =>
      _SoalBedah(judul: judul, soal: _soal[soal], giliran: giliran);
}

/// Keterangan dan kata Arab di sebelahnya.
typedef _Uraian = ({String teks, String? arab});

/// Satu kata yang ditanyakan.
class _Kata {
  const _Kata({
    required this.letak,
    required this.kunci,
    required this.irab,
    required this.tanda,
    required this.amil,
    required this.bantuan,
    required this.keliru,
    required this.alasan,
  });

  /// Nomor katanya di ayat, mulai dari 0.
  final int letak;

  /// Nomor pilihan yang benar, mulai dari 0.
  final int kunci;

  /// Misalnya "jar".
  final String irab;

  /// Misalnya "kasrah".
  final String tanda;
  final _Uraian amil;
  final List<_Uraian> bantuan;

  /// Penjelasan pilihan yang keliru, menurut nomornya. Kosong untuk [kunci].
  final List<String> keliru;
  final String alasan;
}

class _Soal {
  const _Soal({
    required this.id,
    required this.ayat,
    required this.arti,
    required this.pilihan,
    required this.kata,
    required this.lain,
  });

  factory _Soal.baca(
    Json json,
    Materi materi, {
    required List<String> pilihan,
  }) {
    final ayat = Ayat.baca(json['ayat'], materi);
    final lokasi = [for (var i = 0; i < ayat.kata.length; i++) ayat.lokasi(i)];
    final kata = [
      for (final Json k in json['kata'])
        _bacaKata(k, materi, lokasi: lokasi, pilihan: pilihan.length),
    ];
    final ditanya = {for (final k in kata) k.letak};
    final Json lain = json['lain'];
    final nama = [for (final l in lokasi) lain[l] as String?];
    // Setiap kata ditanyakan sekali, atau disebut kedudukannya di hasil.
    if (kata.isEmpty ||
        ditanya.length != kata.length ||
        lokasi.indexed.any(
          (l) => ditanya.contains(l.$1) != (nama[l.$1] == null),
        )) {
      throw FormatException('Kata di ${json['id']} tidak lengkap');
    }
    return _Soal(
      id: json['id'],
      ayat: ayat,
      arti: json['arti']['teks'],
      pilihan: pilihan,
      kata: kata,
      lain: nama,
    );
  }

  static _Kata _bacaKata(
    Json json,
    Materi materi, {
    required List<String> lokasi,
    required int pilihan,
  }) {
    final letak = lokasi.indexOf(json['lokasi']);
    final int kunci = json['jawab'];
    final Json keliru = json['keliru'];
    if (letak < 0 ||
        kunci >= pilihan ||
        keliru.length != pilihan - 1 ||
        keliru.containsKey('$kunci')) {
      throw FormatException('Jawaban ${json['lokasi']} salah');
    }
    // Kalau sebagian katanya ditandai, hanya bagian itu yang ditampilkan,
    // misalnya huruf jar di kata yang diawali wawu.
    String? arab(Json? json) {
      if (json == null) return null;
      final KataArab(:teks, :bagian, :tandai) = KataArab.baca(json, materi);
      return tandai.isEmpty ? teks : tandai.map((i) => bagian[i]).join();
    }

    final Json amil = json['amil'];
    final Json mirip = json['mirip'];
    final arabAmil = arab(amil['kata']);
    return _Kata(
      letak: letak,
      kunci: kunci,
      irab: json['irab'],
      tanda: json['tanda'],
      amil: (teks: amil['nama'], arab: arabAmil),
      bantuan: [
        (teks: json['jenis'], arab: null),
        (teks: amil['teks'], arab: arabAmil),
        (teks: mirip['teks'], arab: arab(mirip['kata'])),
      ],
      keliru: [for (var i = 0; i < pilihan; i++) keliru['$i'] ?? ''],
      alasan: json['alasan'],
    );
  }

  final String id;
  final Ayat ayat;
  final String arti;

  /// Misalnya "Majrur".
  final List<String> pilihan;
  final List<_Kata> kata;

  /// Nama kata yang tidak ditanyakan, menurut nomornya. Kosong kalau
  /// ditanyakan.
  final List<String?> lain;
}

/// Pertanyaan setiap bantuan, sama dengan "Lebih dalam" di 11.5.
const _tanya = [
  '1. Apa jenis katanya?',
  "2. Apa 'amilnya?",
  '3. Contoh yang mirip',
];

class _SoalBedah extends StatefulWidget {
  const _SoalBedah({
    required this.judul,
    required this.soal,
    required this.giliran,
  });

  final String judul;
  final _Soal soal;
  final Giliran giliran;

  @override
  State<_SoalBedah> createState() => _SoalBedahState();
}

class _SoalBedahState extends State<_SoalBedah> {
  final _bagianBawah = GlobalKey();

  /// Nomor kata yang belum selesai. Yang pertama sedang ditanyakan.
  late final _antre = [for (var i = 0; i < _soal.kata.length; i++) i];

  /// Kata yang pernah keliru atau belum yakin, jadi ditanyakan lagi.
  final _diulang = <int>{};

  /// Bantuan terbanyak yang pernah dibuka untuk setiap kata.
  late final _dipakai = [for (final _ in _soal.kata) 0];

  /// Bantuan yang terbuka sekarang.
  int _terbuka = 0;

  /// Pilihan keliru untuk kata yang sekarang, menurut urutan dipilihnya.
  final _keliru = <int>[];

  /// Kata yang sekarang sudah dijawab benar, atau dijawab belum yakin.
  _Jawaban? _jawaban;
  bool _selesai = false;

  _Soal get _soal => widget.soal;
  _Kata get _kata => _soal.kata[_antre.first];
  bool get _perluDiulang => _jawaban == _Jawaban.ragu || _keliru.isNotEmpty;

  /// Di layar kecil, yang baru muncul bisa berada di bawah batas layar.
  void _gulir(ScrollPositionAlignmentPolicy cara) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final letak = _bagianBawah.currentContext;
        if (letak == null) return;
        Scrollable.ensureVisible(
          letak,
          alignmentPolicy: cara,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      });

  void _pilih(int i) {
    setState(() {
      if (i == _kata.kunci) {
        _jawaban = _Jawaban.benar;
      } else {
        _keliru.add(i);
      }
    });
    _gulir(ScrollPositionAlignmentPolicy.explicit);
  }

  void _bukaBantuan() {
    setState(() => _terbuka++);
    _gulir(ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
  }

  void _ragu() {
    setState(() => _jawaban = _Jawaban.ragu);
    _gulir(ScrollPositionAlignmentPolicy.explicit);
  }

  void _berikutnya() {
    setState(() {
      final ulangi = _perluDiulang;
      final kata = _antre.removeAt(0);
      _dipakai[kata] = max(_dipakai[kata], _terbuka);
      if (ulangi) {
        _antre.add(kata);
        _diulang.add(kata);
      }
      _terbuka = 0;
      _keliru.clear();
      _jawaban = null;
      _selesai = _antre.isEmpty;
    });
    widget.giliran.maju(_soal.kata.length - _antre.length);
    // Yang keliru sudah diulang di sini, jadi ayatnya tidak diulang dari awal.
    if (_selesai) widget.giliran.jawab(benar: _diulang.isEmpty, tuntas: true);
  }

  @override
  Widget build(BuildContext context) => _selesai ? _layarHasil() : _layarSoal();

  Widget _layarSoal() {
    final jawaban = _jawaban;
    final sudah = jawaban != null;
    final kata = _kata;
    return _Kerangka(
      // Kata berikutnya dimulai dari atas lagi.
      key: ValueKey((_antre.length, _antre.first, _diulang.length)),
      kepala: _Kepala(
        judul: widget.judul,
        letak: [
          letakAyat([_soal.ayat]),
          'kata ${_antre.first + 1} dari ${_soal.kata.length}',
          if (_diulang.contains(_antre.first)) 'diulang',
        ].join(', '),
        ayat: _ayat(),
      ),
      atas: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            for (final (i, teks) in _soal.pilihan.indexed)
              _Pilihan(
                teks,
                keadaan: sudah && i == kata.kunci
                    ? (jawaban == _Jawaban.benar
                          ? _Keadaan.benar
                          : _Keadaan.jawabannya)
                    : _keliru.contains(i)
                    ? _Keadaan.bukan
                    : _Keadaan.biasa,
                ketuk: sudah || _keliru.contains(i) ? null : () => _pilih(i),
              ),
          ],
        ),
      ),
      bawah: KeyedSubtree(
        key: _bagianBawah,
        child: sudah
            ? _Penjelasan(
                kata,
                benar: jawaban == _Jawaban.benar,
                kedudukan: _soal.pilihan[kata.kunci],
                tulisan: _soal.ayat.kata[kata.letak],
                diulang: _perluDiulang,
                tandai: widget.giliran.tandai,
              )
            : _Bantuan(
                kata.bantuan.take(_terbuka).toList(),
                jumlah: kata.bantuan.length,
                keliru: _keliru.isEmpty ? null : kata.keliru[_keliru.last],
              ),
      ),
      warnaBawah: switch (jawaban) {
        null => Warna.latar,
        _Jawaban.benar => Warna.kuning,
        _Jawaban.ragu => Warna.pudar,
      },
      tombol: sudah
          ? Tombol(
              _antre.length == 1 && !_perluDiulang
                  ? 'Lihat hasilnya'
                  : 'Kata berikutnya',
              ketuk: _berikutnya,
            )
          : _terbuka < kata.bantuan.length
          ? Tombol(
              _terbuka == 0
                  ? 'Buka bantuan pertama'
                  : 'Buka bantuan berikutnya',
              gaya: GayaTombol.garis,
              ketuk: _bukaBantuan,
            )
          : Tombol('Saya belum yakin', gaya: GayaTombol.garis, ketuk: _ragu),
    );
  }

  /// Ayatnya per kata. Kedudukannya tampil di bawah kata yang sudah selesai.
  List<({String teks, bool menyala, String kedudukan})> _ayat() {
    final nomor = {for (final (i, k) in _soal.kata.indexed) k.letak: i};
    return [
      for (final (letak, teks) in _soal.ayat.kata.indexed)
        (
          teks: teks,
          menyala: letak == _kata.letak,
          kedudukan: switch (nomor[letak]) {
            final i?
                when i == _antre.first
                    ? _jawaban != null
                    : !_antre.contains(i) =>
              _soal.pilihan[_soal.kata[i].kunci].toLowerCase(),
            _ => '',
          },
        ),
    ];
  }

  Widget _layarHasil() {
    final _Soal(:ayat, :arti, :pilihan, :kata, :lain) = _soal;
    final Giliran(:terakhir, :teksAkhir, :ulang, :lanjut) = widget.giliran;
    final jumlah = _dipakai.reduce((a, b) => a + b);
    return _Kerangka(
      kepala: _KepalaHasil(ayat, arti),
      atas: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: Column(
          children: [
            for (final (letak, teks) in ayat.kata.indexed)
              switch (kata.indexWhere((k) => k.letak == letak)) {
                -1 => _BarisHasil(lain[letak]!, 'Tidak ditanyakan', teks),
                final i => _BarisHasil(
                  '${pilihan[kata[i].kunci]}, ${kata[i].irab}',
                  [
                    _dipakai[i] == 0
                        ? 'Tanpa bantuan'
                        : '${_dipakai[i]} bantuan',
                    if (_diulang.contains(i)) 'diulang',
                  ].join(', '),
                  teks,
                ),
              },
          ],
        ),
      ),
      bawah: Align(
        alignment: Alignment.topCenter,
        child: _KotakBantuan(jumlah),
      ),
      warnaBawah: Warna.latar,
      tombol: Row(
        spacing: 10,
        children: [
          TombolIkon(
            GambarIkon.ulang,
            nama: 'Bedah ayat ini lagi',
            tebal: 2,
            latar: Colors.transparent,
            ketuk: ulang,
          ),
          Expanded(
            child: Tombol(
              terakhir && teksAkhir != null ? teksAkhir : 'Lanjut',
              ketuk: lanjut,
            ),
          ),
        ],
      ),
    );
  }
}

enum _Jawaban { benar, ragu }

/// Bagian ungu, isinya, lalu [tombol] yang selalu terlihat di bawah. Yang lain
/// bergulir kalau tidak muat.
class _Kerangka extends StatelessWidget {
  const _Kerangka({
    super.key,
    required this.kepala,
    required this.atas,
    required this.bawah,
    required this.warnaBawah,
    required this.tombol,
  });

  final Widget kepala;
  final Widget atas;

  /// Mengisi sisa layar di atas [tombol].
  final Widget bawah;

  /// Latar [tombol], supaya menyambung dengan [bawah].
  final Color warnaBawah;
  final Widget tombol;

  static const _lengkung = Radius.circular(28);

  @override
  Widget build(BuildContext context) => DiAtasPutih(
    mulai: _lengkung.y,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: DiAtasPutih(
                  mulai: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DecoratedBox(
                        decoration: const BoxDecoration(
                          color: Warna.ungu,
                          borderRadius: BorderRadius.vertical(
                            bottom: _lengkung,
                          ),
                        ),
                        child: kepala,
                      ),
                      atas,
                    ],
                  ),
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                // Tanpa ini, ungunya tampak saat bagian ini digulir ke atas.
                child: ColoredBox(color: Warna.latar, child: bawah),
              ),
            ],
          ),
        ),
        ColoredBox(
          color: warnaBawah,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              20 + MediaQuery.paddingOf(context).bottom,
            ),
            child: tombol,
          ),
        ),
      ],
    ),
  );
}

class _Kepala extends StatelessWidget {
  const _Kepala({required this.judul, required this.letak, required this.ayat});

  final String judul;
  final String letak;
  final List<({String teks, bool menyala, String kedudukan})> ayat;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        // Di desain 4, lalu 2 di bawahnya. Flutter membulatkan tinggi barisnya.
        padding: const EdgeInsets.fromLTRB(20, 3, 20, 0),
        child: Semantics(
          header: true,
          child: Text(
            judul,
            style: Huruf.judulBagian.copyWith(fontSize: 22, color: Warna.latar),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 3, 20, 0),
        child: Text(
          letak,
          style: Huruf.kecil.copyWith(color: Warna.terangRedup),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Wrap(
          textDirection: TextDirection.rtl,
          alignment: WrapAlignment.center,
          spacing: 2,
          runSpacing: 4,
          children: [
            for (final (:teks, :menyala, :kedudukan) in ayat)
              MergeSemantics(
                child: Semantics(
                  selected: menyala,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        decoration: BoxDecoration(
                          color: menyala ? Warna.kuning : null,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TeksArab(
                          [PotonganArab(teks)],
                          ukuran: 25,
                          tinggi: 52 / 25,
                          warna: menyala ? Warna.tinta : Warna.latar,
                        ),
                      ),
                      Text(
                        kedudukan,
                        style: Huruf.label.copyWith(
                          height: 20 / 13,
                          fontWeight: FontWeight.w400,
                          color: Warna.latar,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

enum _Keadaan {
  biasa(Warna.lembut, Warna.lembut, null),
  bukan(Warna.latar, null, 'Bukan'),
  benar(Warna.kuning, Warna.ungu, 'Benar'),
  jawabannya(Warna.kuning, Warna.ungu, 'Ini jawabannya');

  const _Keadaan(this.latar, this.tepi, this.nama);

  final Color latar;

  /// Kosong kalau tepinya garis putus.
  final Color? tepi;
  final String? nama;
}

class _Pilihan extends StatelessWidget {
  const _Pilihan(this.teks, {required this.keadaan, required this.ketuk});

  final String teks;
  final _Keadaan keadaan;
  final VoidCallback? ketuk;

  static const _tebal = 3.0;
  static const _lengkung = 16.0;

  @override
  Widget build(BuildContext context) {
    final _Keadaan(:latar, :tepi, :nama) = keadaan;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: ketuk != null,
        child: CustomPaint(
          foregroundPainter: tepi == null
              ? const GarisPutus(tebal: _tebal, lengkung: _lengkung)
              : null,
          child: Material(
            color: latar,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_lengkung),
              side: tepi == null
                  ? BorderSide.none
                  : BorderSide(color: tepi, width: _tebal),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: ketuk,
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16 + _tebal,
                  vertical: 6,
                ),
                alignment: Alignment.centerLeft,
                child: _KiriKanan(
                  kiri: Padding(
                    // Tanpa ini, hurufnya turun 1 sampai 2 px dari desain.
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(teks, style: Huruf.tombol),
                  ),
                  kanan: nama == null
                      ? null
                      : Text(
                          nama,
                          style: Huruf.kecil.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dua tulisan di kedua ujung baris. [kanan] turun kalau tidak muat.
class _KiriKanan extends StatelessWidget {
  const _KiriKanan({required this.kiri, this.kanan});

  final Widget kiri;
  final Widget? kanan;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [kiri, ?kanan],
    ),
  );
}

/// Bantuan yang sudah [terbuka], dan alasan pilihan terakhir yang [keliru].
class _Bantuan extends StatelessWidget {
  const _Bantuan(this.terbuka, {required this.jumlah, required this.keliru});

  final List<_Uraian> terbuka;

  /// Semua bantuan untuk kata ini.
  final int jumlah;
  final String? keliru;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
    child: Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (keliru case final alasan?)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Warna.pudar,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Kalimat(
                [(teks: alasan, istilah: null)],
                pembuka: 'Belum tepat.',
                gaya: _isi,
              ),
            ),
          _KiriKanan(
            kiri: Semantics(
              header: true,
              child: Text(
                'Bantuan',
                style: Huruf.judulKecil.copyWith(fontSize: 19, height: 26 / 19),
              ),
            ),
            kanan: Padding(
              // Duduk di garis dasar yang sama dengan judulnya.
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                terbuka.isEmpty
                    ? 'Belum dipakai'
                    : '${terbuka.length} dari $jumlah dibuka',
                style: Huruf.kecil.copyWith(color: Warna.tintaRedup),
              ),
            ),
          ),
          if (terbuka.isEmpty && keliru == null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                'Coba dulu sendiri. Bantuan dihitung, tetapi tidak membuatmu '
                'gagal.',
                style: _isi.copyWith(color: Warna.tintaRedup),
              ),
            ),
          const SizedBox(height: 4),
          for (final (i, (:teks, :arab)) in terbuka.indexed)
            _Baris(
              tinggi: 64,
              kiri: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _tanya[i],
                    style: Huruf.kecil.copyWith(
                      height: 19 / 14,
                      color: Warna.tintaRedup,
                    ),
                  ),
                  Kalimat(
                    [(teks: teks, istilah: null)],
                    gaya: Huruf.isi.copyWith(
                      height: 22 / 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              arab: arab,
              ukuranArab: 24,
              tinggiArab: 50,
            ),
        ],
      ),
    ),
  );
}

final _isi = Huruf.keterangan.copyWith(height: 21 / 15);

/// Baris bergaris bawah dengan kata Arab di ujung kanan.
class _Baris extends StatelessWidget {
  const _Baris({
    required this.tinggi,
    required this.kiri,
    required this.arab,
    required this.ukuranArab,
    required this.tinggiArab,
    this.jarak = 0,
  });

  final double tinggi;
  final Widget kiri;
  final String? arab;
  final double ukuranArab;

  /// Tinggi barisnya dalam piksel.
  final double tinggiArab;

  /// Di kiri dan kanan isinya.
  final double jarak;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: tinggi),
    padding: EdgeInsets.fromLTRB(jarak, 3, jarak, 5),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Warna.pudar, width: 2)),
    ),
    alignment: Alignment.centerLeft,
    child: _KiriKanan(
      kiri: kiri,
      kanan: switch (arab) {
        final teks? => TeksArab(
          [PotonganArab(teks)],
          ukuran: ukuranArab,
          tinggi: tinggiArab / ukuranArab,
        ),
        _ => null,
      },
    ),
  );
}

/// Penjelasan satu kata setelah dijawab: jenis, 'amil, kedudukan, dan tandanya.
class _Penjelasan extends StatelessWidget {
  const _Penjelasan(
    this.kata, {
    required this.benar,
    required this.kedudukan,
    required this.tulisan,
    required this.diulang,
    required this.tandai,
  });

  final _Kata kata;
  final bool benar;
  final String kedudukan;

  /// Katanya di ayat.
  final String tulisan;
  final bool diulang;

  /// Untuk tombol "Tandai", lihat [Giliran.tandai].
  final SoalDitandai? tandai;

  @override
  Widget build(BuildContext context) {
    final _Kata(:irab, :tanda, :amil, :alasan) = kata;
    final baris = <(String, String, String?)>[
      // Yang ditanyakan selalu isim, diperiksa di alat/pelajaran.
      ('Jenis', 'Isim', null),
      ("'Amil", amil.teks, amil.arab),
      ('Kedudukan', kedudukan, null),
      (
        'Tanda',
        '${irab[0].toUpperCase()}${irab.substring(1)}, $tanda',
        tulisan,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: benar ? Warna.kuning : Warna.pudar,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Semantics(
                container: true,
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: tandai == null ? 0 : 106),
                      child: Text(
                        benar ? 'Benar' : 'Tidak apa-apa',
                        style: Huruf.judulBagian.copyWith(height: 1.45),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Kalimat([
                      (
                        teks: diulang
                            ? '$alasan Kata ini muncul lagi di akhir.'
                            : alasan,
                        istilah: null,
                      ),
                    ], gaya: _isi),
                    const SizedBox(height: 8),
                    for (final (nama, isi, arab) in baris)
                      Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: benar
                                  ? Warna.garisKuning
                                  : Warna.garisPudar,
                              width: 2,
                            ),
                          ),
                        ),
                        alignment: Alignment.centerLeft,
                        child: _KiriKanan(
                          kiri: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            children: [
                              SizedBox(
                                width: MediaQuery.textScalerOf(context)
                                    .scale(104),
                                child: Text(nama, style: Huruf.keterangan),
                              ),
                              Text(
                                isi,
                                style: Huruf.isi.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          kanan: arab == null
                              ? null
                              : TeksArab(
                                  [PotonganArab(arab)],
                                  ukuran: 22,
                                  tinggi: 42 / 22,
                                ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (tandai case final soal?)
              Positioned(
                top: 9,
                right: 0,
                child: TombolTandai(soal, jarakKanan: 20),
              ),
          ],
        ),
      ),
    );
  }
}

class _KepalaHasil extends StatelessWidget {
  const _KepalaHasil(this.ayat, this.arti);

  final Ayat ayat;
  final String arti;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 4, 0, 21),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Semantics(
            header: true,
            child: Text(
              'Ayat ${ayat.nomor} selesai dibedah',
              style: Huruf.judulLayar.copyWith(color: Warna.latar),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 12, 0),
          child: DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            child: TeksArab(
              [PotonganArab(ayat.kata.join(' '))],
              ukuran: 28,
              tinggi: 2,
              warna: Warna.latar,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
          child: Text(
            arti,
            textAlign: TextAlign.center,
            style: Huruf.keterangan.copyWith(
              height: 22 / 15,
              color: Warna.latar,
            ),
          ),
        ),
      ],
    ),
  );
}

class _BarisHasil extends StatelessWidget {
  const _BarisHasil(this.kedudukan, this.bantuan, this.tulisan);

  final String kedudukan;
  final String bantuan;
  final String tulisan;

  @override
  Widget build(BuildContext context) => _Baris(
    tinggi: 62,
    jarak: 2,
    kiri: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          kedudukan,
          style: Huruf.isi.copyWith(
            height: 21 / 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          bantuan,
          style: Huruf.kecil.copyWith(height: 19 / 14, color: Warna.tintaRedup),
        ),
      ],
    ),
    arab: tulisan,
    ukuranArab: 26,
    tinggiArab: 52,
  );
}

/// Banyaknya bantuan yang dipakai di seluruh ayat.
class _KotakBantuan extends StatelessWidget {
  const _KotakBantuan(this.jumlah);

  final int jumlah;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: jumlah == 0 ? Warna.kuning : Warna.lembut,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          jumlah == 0 ? 'Tanpa bantuan sama sekali' : '$jumlah bantuan dipakai',
          style: Huruf.tombol.copyWith(
            height: 24 / 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          jumlah == 0
              ? 'Kamu membedah ayat ini sendiri dari awal sampai akhir.'
              : 'Tidak apa-apa, ayatnya tetap selesai. Lain kali, coba dengan '
                    'lebih sedikit.',
          style: _isi,
        ),
      ],
    ),
  );
}

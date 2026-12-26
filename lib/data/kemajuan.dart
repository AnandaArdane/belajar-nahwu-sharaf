import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'jadwal_ulang.dart';
import 'pelajaran.dart' show Json;

/// Versi format kemajuan yang tersimpan di ponsel.
const formatKemajuan = 1;

/// Hasil satu pelajaran.
class KemajuanPelajaran {
  const KemajuanPelajaran._(this._json);

  final Json _json;

  /// Saat pertama kali lulus cek paham. Kosong kalau belum lulus.
  DateTime? get lulus => _waktu(_json['lulus']);

  /// Saat terakhir kali menyelesaikan latihan. Kosong kalau belum selesai.
  DateTime? get latihan => _waktu(_json['latihan']?['waktu']);

  /// Saat pertama kali menyelesaikan latihan. Kosong juga kalau selesainya di
  /// versi yang belum mencatatnya.
  DateTime? get latihanPertama => _waktu(_json['latihan']?['pertama']);

  /// Id soal yang pernah keliru di latihan terakhir.
  Set<String> get keliru => {...?_json['latihan']?['keliru']};

  /// Saat terakhir setiap latihan dikerjakan di luar sesinya, menurut id soal
  /// pertamanya.
  Map<String, DateTime> get bebas => {
    for (final MapEntry(:key, :value) in _bebas.entries)
      key: DateTime.parse(value),
  };

  Json get _bebas => _json['bebas'] ?? const {};

  static DateTime? _waktu(String? teks) =>
      teks == null ? null : DateTime.parse(teks);
}

/// Kemajuan pengguna, disimpan di ponsel menurut id pelajaran.
///
/// Setiap perubahan langsung ditulis. Penerima `Future`-nya boleh menunggu
/// sampai benar-benar tersimpan.
class Kemajuan extends ChangeNotifier {
  Kemajuan._(this._simpanan, this._jam, [Json isi = const {}])
    : _pelajaran = _peta(isi['pelajaran']),
      _hari = _bacaHari(isi),
      _ulang = _peta(isi['ulang']),
      _libur = _bacaLibur(isi),
      _muncul = _bacaMuncul(isi),
      _harian = _bacaHarian(isi);

  static const _kunci = 'kemajuan';

  /// Simpanan yang tidak bisa dibaca dipindah ke sini, tidak dihapus.
  static const _kunciRusak = 'kemajuan-rusak';

  final SharedPreferencesAsync _simpanan;
  final DateTime Function() _jam;

  /// Disimpan apa adanya, termasuk pelajaran yang berkasnya sedang tidak ada.
  final Map<String, Json> _pelajaran;

  /// Tanggal belajar menurut jam ponsel, misalnya "2026-12-25".
  final Set<String> _hari;

  /// Jadwal ulang menurut id bahannya, juga disimpan apa adanya.
  final Map<String, Json> _ulang;

  /// Hari libur sejak tanggalnya, berurutan. 1 sampai 7 seperti
  /// [DateTime.weekday], atau 0 kalau tanpa hari libur.
  final List<({String mulai, int hari})> _libur;

  /// Saat terakhir setiap soal latihan dijawab, dalam detik sejak 1970, menurut
  /// id-nya di [idUlangSoal].
  final Map<String, int> _muncul;

  /// Yang dikerjakan di tanggal [hari] sesudah sesinya. Diganti di hari
  /// berikutnya.
  ({String hari, int putaran, bool ulangan}) _harian;

  /// [jam] hanya diganti di tes.
  static Future<Kemajuan> buka([
    SharedPreferencesAsync? simpanan,
    DateTime Function() jam = DateTime.now,
  ]) async {
    simpanan ??= SharedPreferencesAsync();
    final teks = await simpanan.getString(_kunci);
    if (teks == null) return Kemajuan._(simpanan, jam);
    try {
      return Kemajuan._(simpanan, jam, _baca(teks));
    } on Object catch (galat) {
      debugPrint('Kemajuan tidak terbaca: $galat');
      await simpanan.setString(_kunciRusak, teks);
      return Kemajuan._(simpanan, jam);
    }
  }

  static Json _baca(String teks) {
    final Json json = jsonDecode(teks);
    if (json['format'] != formatKemajuan) {
      throw FormatException('format ${json['format']} tidak dikenal');
    }
    // Dibaca sekarang, supaya isi yang rusak ketahuan di sini.
    for (final p in (json['pelajaran'] as Json).values) {
      final k = KemajuanPelajaran._(p);
      (k.lulus, k.latihan, k.latihanPertama, k.keliru, k.bebas);
    }
    _bacaHari(json);
    _bacaLibur(json);
    _bacaMuncul(json);
    _bacaHarian(json);
    _peta(json['ulang']).values.forEach(_bacaUlangan);
    return json;
  }

  static Map<String, Json> _peta(Json? json) => {
    ...?json?.cast<String, Json>(),
  };

  /// Simpanan dari versi 0.2.0 belum punya bidang ini.
  static Set<String> _bacaHari(Json json) => {...?json['hari']};

  /// Kosong selama hari liburnya belum pernah diganti.
  static List<({String mulai, int hari})> _bacaLibur(Json json) => [
    for (final l in json['libur'] ?? const [])
      (mulai: l['mulai'], hari: l['hari']),
  ];

  static Map<String, int> _bacaMuncul(Json json) => {...?json['muncul']};

  static ({String hari, int putaran, bool ulangan}) _bacaHarian(Json json) =>
      switch (json['harian']) {
        final Json h => (
          hari: h['hari'],
          putaran: h['putaran'],
          ulangan: h['ulangan'],
        ),
        _ => (hari: '', putaran: 0, ulangan: false),
      };

  static Ulangan _bacaUlangan(Json json) =>
      Ulangan(json['tingkat'], DateTime.parse('${json['tempo']}T00:00:00Z'));

  KemajuanPelajaran pelajaran(String id) =>
      KemajuanPelajaran._(_pelajaran[id] ?? const {});

  bool sudahLulus(String id) => pelajaran(id).lulus != null;

  /// Ada cek paham yang lulus, atau latihan atau ulangan yang selesai, di
  /// tanggal [hari].
  bool belajarPada(DateTime hari) => _hari.contains(_teks(tanggal(hari)));

  /// Hari libur yang berlaku di tanggal [hari], seperti [DateTime.weekday].
  /// Kosong kalau tanpa hari libur.
  int? liburPada(DateTime hari) {
    final teks = _teks(tanggal(hari));
    final berlaku = _libur.lastWhere(
      (l) => l.mulai.compareTo(teks) <= 0,
      orElse: () => (mulai: '', hari: DateTime.friday),
    );
    return berlaku.hari == 0 ? null : berlaku.hari;
  }

  /// Mengganti hari libur mulai hari ini. Hari yang sudah lewat tetap memakai
  /// hari libur yang lama.
  Future<void> gantiLibur(int? hari) {
    final mulai = _teks(hariIni);
    _libur
      ..removeWhere((l) => l.mulai.compareTo(mulai) >= 0)
      ..add((mulai: mulai, hari: hari ?? 0));
    return _simpan();
  }

  /// Hari ini sudah ada cek paham yang lulus atau penutup tahap yang selesai
  /// untuk pertama kali. Mengulang yang lama tidak dihitung.
  bool get adaMateriBaru => _pelajaran.keys.any((id) {
    final KemajuanPelajaran(:lulus, :latihanPertama) = pelajaran(id);
    // Penutup tidak punya cek paham. Latihan yang menyusul di hari lain tidak
    // memuat materi baru.
    final waktu = id.startsWith('tahap-') ? latihanPertama : lulus;
    return waktu != null && tanggal(waktu) == hariIni;
  });

  /// Banyaknya putaran latihan yang selesai hari ini.
  int get putaranHariIni => _harianKini.putaran;

  /// Ada ulangan yang selesai hari ini.
  bool get ulanganHariIni => _harianKini.ulangan;

  ({String hari, int putaran, bool ulangan}) get _harianKini {
    final hari = _teks(hariIni);
    return _harian.hari == hari
        ? _harian
        : (hari: hari, putaran: 0, ulangan: false);
  }

  /// Mencatat lulus cek paham. Mengulang pelajaran tidak mengganti waktunya.
  Future<void> catatLulus(String id) async {
    if (sudahLulus(id)) return;
    await _catat(id, {'lulus': _sekarang()});
  }

  /// Mencatat latihan yang selesai, dengan id soal yang pernah [keliru]. Soal
  /// yang keliru masuk ulangan besok.
  Future<void> catatLatihan(String id, Set<String> keliru) {
    _jadwalkanKeliru(id, keliru);
    final Json? lama = _pelajaran[id]?['latihan'];
    final waktu = _sekarang();
    final pertama = lama == null ? waktu : lama['pertama'];
    return _catat(id, {
      'latihan': {
        'waktu': waktu,
        'pertama': ?pertama,
        'keliru': keliru.toList(),
      },
    });
  }

  /// Mencatat satu latihan yang selesai di luar sesinya, dikenali dari
  /// [idSoal]-nya. Sesinya tidak ikut tercatat selesai, karena latihannya bisa
  /// lebih dari satu.
  Future<void> catatLatihanBebas(
    String id,
    List<String> idSoal,
    Set<String> keliru,
  ) {
    _jadwalkanKeliru(id, keliru);
    return _catat(id, {
      'bebas': <String, dynamic>{
        ...?_pelajaran[id]?['bebas'],
        idSoal.first: _sekarang(),
      },
    });
  }

  /// Saat terakhir latihan [idSoal] dikerjakan, di dalam atau di luar sesinya.
  DateTime? terakhirDilatih(String id, List<String> idSoal) {
    final KemajuanPelajaran(:latihan, :bebas) = pelajaran(id);
    final sendiri = bebas[idSoal.first];
    if (latihan == null || sendiri == null) return latihan ?? sendiri;
    return latihan.isAfter(sendiri) ? latihan : sendiri;
  }

  void _jadwalkanKeliru(String id, Set<String> keliru) {
    for (final soal in keliru) {
      _jadwalkan(idUlangSoal(id, soal), Ulangan.besok(hariIni));
    }
  }

  /// Jadwal ulang hari ini.
  ///
  /// [kosakata] memasangkan id kosakata dengan pelajaran yang mengajarkannya.
  /// Katanya masuk jadwal sehari setelah pelajaran itu lulus, juga kalau
  /// katanya baru ditambahkan ke data sesudahnya.
  JadwalUlang jadwalUlang(Map<String, String> kosakata) =>
      JadwalUlang(hariIni, {
        for (final MapEntry(key: kata, value: id) in kosakata.entries)
          if (pelajaran(id).lulus case final lulus?)
            idUlangKata(kata): Ulangan.besok(tanggal(lulus)),
        // Yang sudah pernah dijawab memakai jadwalnya sendiri.
        for (final MapEntry(:key, :value) in _ulang.entries)
          key: _bacaUlangan(value),
      });

  /// Mencatat jawaban untuk [id] di [jadwal] dari [jadwalUlang]. Dipanggil
  /// setiap soal dijawab, jadi ulangan yang berhenti di tengah tetap tercatat.
  Future<void> catatUlang(
    JadwalUlang jadwal,
    String id, {
    required bool benar,
  }) {
    _jadwalkan(id, _jawab(jadwal, id, benar: benar));
    if (!id.startsWith(idUlangKata(''))) _tandaiMuncul(id);
    return _simpan();
  }

  /// Sisa hari sampai [id] muncul lagi kalau dijawab benar sekarang. Hasilnya
  /// sama sebelum dan sesudah jawaban benarnya dicatat.
  int jedaKalauBenar(JadwalUlang jadwal, String id) =>
      _jawab(jadwal, id, benar: true).sisa(hariIni);

  Ulangan _jawab(JadwalUlang jadwal, String id, {required bool benar}) {
    // Dibaca dari simpanan dulu, karena [jadwal] tidak ikut berubah.
    final lama = switch (_ulang[id]) {
      final json? => _bacaUlangan(json),
      null => jadwal.bahan[id]!,
    };
    return lama.jawab(benar: benar, hari: hariIni);
  }

  /// Mencatat hari ini sebagai hari belajar, setelah ulangannya selesai.
  Future<void> catatUlanganSelesai() {
    final (:hari, :putaran, ulangan: _) = _harianKini;
    _harian = (hari: hari, putaran: putaran, ulangan: true);
    _hari.add(hari);
    return _simpan();
  }

  /// Saat terakhir soal [id] dijawab, dalam detik sejak 1970. Kosong kalau belum
  /// pernah muncul.
  int? terakhirMuncul(String id) => _muncul[id];

  /// Soal atau kata [id] pernah keliru, jadi ada di jadwal ulang.
  bool pernahKeliru(String id) => _ulang.containsKey(id);

  /// Mencatat soal latihan [id] baru saja dijawab.
  Future<void> catatMuncul(String id) {
    _tandaiMuncul(id);
    return _simpan();
  }

  void _tandaiMuncul(String id) =>
      _muncul[id] = _jam().millisecondsSinceEpoch ~/ 1000;

  /// Mencatat jawaban soal [id] di putaran latihan. Yang keliru masuk ulangan
  /// besok, dan yang benar tidak menunda ulangannya.
  Future<void> catatJawabanPutaran(String id, {required bool benar}) {
    _tandaiMuncul(id);
    if (!benar) _jadwalkan(id, Ulangan.besok(hariIni));
    return _simpan();
  }

  /// Mencatat kata [id] yang keliru di dalam satu soal putaran latihan.
  Future<void> catatKataKeliru(String id) {
    _jadwalkan(id, Ulangan.besok(hariIni));
    return _simpan();
  }

  /// Mencatat satu putaran latihan yang selesai.
  Future<void> catatPutaranSelesai() {
    final (:hari, :putaran, :ulangan) = _harianKini;
    _harian = (hari: hari, putaran: putaran + 1, ulangan: ulangan);
    _hari.add(hari);
    return _simpan();
  }

  void _jadwalkan(String id, Ulangan ulangan) => _ulang[id] = {
    ...?_ulang[id],
    'tingkat': ulangan.tingkat,
    'tempo': _teks(ulangan.tempo),
  };

  Future<void> _catat(String id, Json baru) {
    _pelajaran[id] = {...?_pelajaran[id], ...baru};
    _hari.add(_teks(hariIni));
    return _simpan();
  }

  Future<void> _simpan() {
    notifyListeners();
    return _simpanan.setString(
      _kunci,
      jsonEncode({
        'format': formatKemajuan,
        'pelajaran': _pelajaran,
        'hari': _hari.toList(),
        if (_ulang.isNotEmpty) 'ulang': _ulang,
        if (_libur.isNotEmpty)
          'libur': [
            for (final (:mulai, :hari) in _libur)
              {'mulai': mulai, 'hari': hari},
          ],
        if (_muncul.isNotEmpty) 'muncul': _muncul,
        if (_harian.hari.isNotEmpty)
          'harian': {
            'hari': _harian.hari,
            'putaran': _harian.putaran,
            'ulangan': _harian.ulangan,
          },
      }),
    );
  }

  /// "2026-12-25" dari hasil [tanggal].
  static String _teks(DateTime hari) => hari.toIso8601String().substring(0, 10);

  /// Tanggal hari ini menurut jam ponsel.
  DateTime get hariIni => tanggal(_jam());

  String _sekarang() => _jam().toUtc().toIso8601String();
}

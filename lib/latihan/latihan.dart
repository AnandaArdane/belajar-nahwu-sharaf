import 'package:flutter/widgets.dart';

import '../data/pelajaran.dart';
import '../data/tanda.dart';

/// Satu latihan dari berkas data. Setiap jenis latihan adalah satu turunan yang
/// didaftarkan di `daftar.dart`.
///
/// Jenis latihan hanya mengurus satu soal. Urutan soal, kemajuan, dan
/// pengulangan soal yang keliru diurus `LayarLatihan`.
abstract class Latihan {
  const Latihan();

  /// Id semua soalnya, menurut urutan di berkas.
  List<String> get idSoal;

  /// Kata Arab soal nomor [soal], supaya soalnya dikenali di daftar tanda.
  String kataSoal(int soal);

  /// Yang dilatih soal nomor [soal], misalnya "Tanda ال". Tampil di daftar
  /// yang diulang besok.
  String namaSoal(int soal) => 'Soal latihan';

  /// Materi soal nomor [soal], kalau soalnya berasal dari beberapa pelajaran.
  String? materiSoal(int soal) => null;

  /// Bagian di dalam soal nomor [soal] yang dihitung di garis kemajuan, misalnya
  /// lima kata yang dipasangkan. Hanya dipakai kalau itu satu-satunya soal.
  ({String nama, int jumlah})? hitungan(int soal) => null;

  /// Baris kemajuannya ungu, menyambung dengan `KerangkaUngu`.
  bool get kepalaUngu => false;

  /// Sama dengan [kepalaUngu], kecuali soalnya berasal dari beberapa latihan.
  bool kepalaUnguSoal(int soal) => kepalaUngu;

  /// Tampilan soal nomor [soal] di bawah baris atas, biasanya `KerangkaSoal`.
  Widget tampilkan(int soal, Giliran giliran);
}

/// [pelajaran] adalah id pelajaran yang sedang dibuka, untuk ringkasan istilah.
typedef BacaLatihan = Latihan Function(
  Json json,
  Materi materi,
  String pelajaran,
);

/// Hubungan satu soal dengan latihannya selama soal itu tampil. Soal yang
/// diulang mendapat giliran baru dan mulai dari awal lagi.
class Giliran {
  const Giliran({
    required this.terakhir,
    required this.teksAkhir,
    required this.jawab,
    required this.lanjut,
    required this.ulang,
    required this.maju,
    required this.catatKata,
    this.diajarkan,
    this.tandai,
    this.putaran = false,
    this.diulang = false,
  });

  /// Tinggal soal ini di antrean, jadi latihan selesai kalau dijawab benar.
  final bool terakhir;

  /// Tulisan tombol yang mengakhiri semua latihan, misalnya "Lihat hasilnya".
  /// Kosong kalau sesudahnya masih ada latihan atau bagian lain.
  final String? teksAkhir;

  /// Dipanggil sekali, begitu jawabannya diketahui. Kemajuan bertambah kalau
  /// benar, dan soal yang keliru diulang di akhir.
  ///
  /// [tuntas] diisi kalau bagian yang keliru sudah diulang di dalam soalnya.
  /// Soalnya tetap dicatat pernah keliru, tetapi tidak diulang lagi.
  final void Function({required bool benar, bool tuntas}) jawab;

  /// Membuka soal berikutnya, setelah [jawab].
  final VoidCallback lanjut;

  /// Mengerjakan soal ini lagi dari awal. Hasil yang dipakai adalah yang
  /// terakhir, tetapi soal yang pernah keliru tetap dicatat.
  final VoidCallback ulang;

  /// Banyaknya bagian soal ini yang sudah selesai, lihat [Latihan.hitungan].
  final ValueChanged<int> maju;

  /// Mencatat id kosakata yang keliru di dalam soal ini, tanpa mengulang
  /// soalnya.
  final ValueChanged<String> catatKata;

  /// Apakah pelajaran dengan id ini sudah lulus. Kosong kalau tidak diketahui.
  final bool Function(String pelajaran)? diajarkan;

  /// Untuk tombol "Tandai". Kosong kalau tidak ada tempat menyimpannya.
  final SoalDitandai? tandai;

  /// Bagian dari putaran latihan, yang soalnya campuran dari banyak pelajaran.
  final bool putaran;

  /// Muncul lagi karena tadi keliru.
  final bool diulang;

  /// [teks] sebelum soalnya dijawab.
  String petunjuk(String teks) =>
      putaran && diulang ? 'Tadi soal ini belum tepat. $teks' : teks;

  /// Ditambahkan sesudah penjelasan soal yang keliru. Hanya diisi di putaran
  /// latihan.
  String get kalimatUlang => putaran ? ' Soal ini muncul lagi di akhir.' : '';
}

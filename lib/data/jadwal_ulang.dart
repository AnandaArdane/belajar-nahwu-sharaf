/// Jeda dalam hari sebelum sebuah bahan muncul lagi. Setiap kali diingat,
/// jedanya naik satu tingkat. Jeda terakhir dipakai seterusnya.
const jedaUlang = [1, 3, 7, 14, 30, 60];

/// Id bahan ulangan untuk satu kosakata.
String idUlangKata(String kosakata) => 'kata:$kosakata';

/// Id bahan ulangan untuk satu soal latihan di [pelajaran]. Kata yang keliru di
/// latihan sudah berbentuk [idUlangKata], jadi dipakai apa adanya.
String idUlangSoal(String pelajaran, String soal) =>
    soal.startsWith(idUlangKata('')) ? soal : 'soal:$pelajaran/$soal';

/// Tanggal [waktu] di ponsel. Memakai UTC supaya selisihnya selalu hari utuh,
/// juga di tempat yang mengubah jam musim panas.
DateTime tanggal(DateTime waktu) {
  final DateTime(:year, :month, :day) = waktu.toLocal();
  return DateTime.utc(year, month, day);
}

/// Kapan satu bahan muncul lagi. Semua `hari` berasal dari [tanggal].
class Ulangan {
  Ulangan(int tingkat, this.tempo)
    // Tetap terbaca kalau daftar jedanya kelak dipendekkan.
    : tingkat = tingkat.clamp(0, jedaUlang.length - 1);

  /// Baru dipelajari atau baru keliru pada [hari], jadi muncul lagi besok.
  Ulangan.besok(DateTime hari) : this._setelah(0, hari);

  Ulangan._setelah(int tingkat, DateTime hari)
    : this(
        tingkat,
        hari.add(
          Duration(days: jedaUlang[tingkat.clamp(0, jedaUlang.length - 1)]),
        ),
      );

  /// Nomor jeda yang sedang berjalan di [jedaUlang].
  final int tingkat;

  /// Tanggal muncul lagi.
  final DateTime tempo;

  /// Sisa hari sampai muncul lagi. Nol atau kurang berarti sudah waktunya.
  int sisa(DateTime hari) {
    final sisa = tempo.difference(hari).inDays;
    // Sisa yang melebihi jedanya hanya terjadi kalau tanggal ponsel pernah
    // terlalu maju. Lebih baik diulang sekarang daripada hilang lama. Selisih
    // satu hari wajar saat pindah zona waktu.
    return sisa > jedaUlang[tingkat] + 1 ? 0 : sisa;
  }

  /// Jadwal setelah dijawab pada [hari].
  ///
  /// Yang keliru kembali ke jeda pertama. Jawaban benar sebelum waktunya tidak
  /// menaikkan jeda, jadi soal keliru yang dibetulkan di ulangan yang sama
  /// tetap muncul besok.
  Ulangan jawab({required bool benar, required DateTime hari}) {
    if (!benar) return Ulangan.besok(hari);
    return sisa(hari) > 0 ? this : Ulangan._setelah(tingkat + 1, hari);
  }
}

/// Semua bahan ulangan pada satu [hari], menurut id-nya.
class JadwalUlang {
  const JadwalUlang(this.hari, this.bahan);

  final DateTime hari;
  final Map<String, Ulangan> bahan;

  /// Yang diulang hari ini, dari yang paling mudah terlupa: jeda terpendek,
  /// lalu yang paling lama terlewat.
  List<String> get jatuhTempo => _urut(
    (u) => u.sisa(hari) <= 0,
    (a, b) => a.tingkat != b.tingkat
        ? a.tingkat - b.tingkat
        : a.tempo.compareTo(b.tempo),
  );

  /// Yang belum waktunya, dikelompokkan menurut sisa harinya. Kunci 1 berarti
  /// besok, dan kuncinya berurutan.
  Map<int, List<String>> get berikutnya {
    final hasil = <int, List<String>>{};
    for (final id in _urut(
      (u) => u.sisa(hari) > 0,
      (a, b) => a.sisa(hari) - b.sisa(hari),
    )) {
      (hasil[bahan[id]!.sisa(hari)] ??= []).add(id);
    }
    return hasil;
  }

  /// Yang seri diurutkan menurut id, supaya hasilnya selalu sama.
  List<String> _urut(
    bool Function(Ulangan) saring,
    int Function(Ulangan, Ulangan) banding,
  ) =>
      [
        for (final MapEntry(:key, :value) in bahan.entries)
          if (saring(value)) key,
      ]..sort((a, b) {
        final beda = banding(bahan[a]!, bahan[b]!);
        return beda != 0 ? beda : a.compareTo(b);
      });
}

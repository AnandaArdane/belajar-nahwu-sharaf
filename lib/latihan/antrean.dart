/// Urutan soal di satu latihan. Soal yang keliru pindah ke akhir, jadi latihan
/// baru habis setelah semua soalnya pernah dijawab benar.
class Antrean {
  Antrean(this.jumlah) : _antre = [for (var i = 0; i < jumlah; i++) i];

  final int jumlah;
  final List<int> _antre;

  /// Soal yang pernah keliru, walaupun kemudian benar.
  final Set<int> keliru = {};

  bool get habis => _antre.isEmpty;

  /// Soal yang sedang dikerjakan.
  int get sekarang => _antre.first;

  /// Tinggal soal yang sekarang.
  bool get terakhir => _antre.length == 1;

  /// Banyaknya soal yang sudah dijawab benar.
  int get selesai => jumlah - _antre.length;

  void lanjut({required bool benar}) {
    final soal = _antre.removeAt(0);
    if (benar) return;
    _antre.add(soal);
    keliru.add(soal);
  }
}

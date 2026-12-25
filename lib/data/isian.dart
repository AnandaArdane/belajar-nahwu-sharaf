final _isian = RegExp(r'\{(\w+)\}');

/// Mengisi `{kunci}`, `{pilihan}`, dan isian lain di kalimat dari berkas data.
/// Huruf pertamanya dibesarkan.
String isiKalimat(String pola, Map<String, String> nilai) {
  final kalimat = pola.replaceAllMapped(
    _isian,
    (m) =>
        nilai[m[1]] ??
        (throw FormatException('Isian ${m[0]} tidak dikenal: $pola')),
  );
  return kalimat.isEmpty
      ? kalimat
      : kalimat[0].toUpperCase() + kalimat.substring(1);
}

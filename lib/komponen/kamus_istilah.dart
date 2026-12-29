import 'package:flutter/widgets.dart';

import '../data/pelajaran.dart';

/// Ringkasan istilah untuk semua layar di bawahnya. Kalimat yang datanya tidak
/// menautkan istilah, misalnya penjelasan jawaban, mencarinya di sini.
class KamusIstilah extends InheritedWidget {
  const KamusIstilah(
    this.materi, {
    super.key,
    required this.pelajaran,
    required super.child,
  });

  final Materi materi;

  /// Pelajaran yang sedang dibuka, atau yang terakhir lulus di luar pelajaran.
  /// Menentukan apakah istilahnya sudah diajarkan.
  final String pelajaran;

  static KamusIstilah? _dari(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KamusIstilah>();

  /// Kamus yang sama, dilihat dari [pelajaran].
  static Widget dilihatDari(
    String pelajaran, {
    required BuildContext context,
    required Widget child,
  }) => switch (_dari(context)) {
    KamusIstilah(:final materi) => KamusIstilah(
      materi,
      pelajaran: pelajaran,
      child: child,
    ),
    null => child,
  };

  /// Lihat [Materi.tautkan]. Tanpa kamus, kalimatnya tetap.
  static List<PotonganKalimat> tautkan(
    BuildContext context,
    List<PotonganKalimat> kalimat,
  ) => switch (_dari(context)) {
    KamusIstilah(:final materi, :final pelajaran) => materi.tautkan(
      kalimat,
      pelajaran: pelajaran,
    ),
    null => kalimat,
  };

  @override
  bool updateShouldNotify(KamusIstilah lama) =>
      materi != lama.materi || pelajaran != lama.pelajaran;
}

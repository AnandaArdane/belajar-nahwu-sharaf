import 'package:material_ui/material_ui.dart';

import '../gaya/huruf.dart';
import 'umpan_balik.dart';

/// Susunan layar soal di bawah baris atas: judul, soal, penjelasan, dan tombol.
class KerangkaSoal extends StatefulWidget {
  const KerangkaSoal({
    super.key,
    required this.judul,
    required this.isi,
    required this.umpan,
    required this.tombol,
    this.gulirKeUmpan = true,
  });

  final String judul;
  final Widget isi;
  final UmpanBalik umpan;
  final Widget tombol;

  /// Di layar kecil, bergulir ke [umpan] setiap kali isinya berubah.
  final bool gulirKeUmpan;

  @override
  State<KerangkaSoal> createState() => _KerangkaSoalState();
}

class _KerangkaSoalState extends State<KerangkaSoal> {
  final _umpan = GlobalKey();

  @override
  void didUpdateWidget(KerangkaSoal lama) {
    super.didUpdateWidget(lama);
    final umpan = widget.umpan;
    if (!widget.gulirKeUmpan) return;
    if (umpan.judul == lama.umpan.judul && umpan.isi == lama.umpan.isi) return;
    // Di layar kecil, penjelasannya bisa berada di bawah batas layar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final letak = _umpan.currentContext;
      if (letak == null) return;
      Scrollable.ensureVisible(
        letak,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: Semantics(
                    header: true,
                    child: Text(widget.judul, style: Huruf.judulLayar),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: widget.isi,
                ),
                KeyedSubtree(key: _umpan, child: widget.umpan),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: widget.tombol,
          ),
        ),
      ],
    );
  }
}

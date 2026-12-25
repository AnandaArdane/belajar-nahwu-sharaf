import 'package:flutter/widgets.dart';

/// Isi dalam dua kolom. Yang sebaris selalu sama tinggi.
class DuaKolom extends StatelessWidget {
  const DuaKolom(this.isi, {super.key});

  final List<Widget> isi;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        for (var i = 0; i < isi.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Expanded(child: isi[i]),
                Expanded(
                  child: i + 1 < isi.length ? isi[i + 1] : const SizedBox(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

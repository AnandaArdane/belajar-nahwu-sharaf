import 'package:belajar_nahwu_sharaf/data/pelajaran.dart';
import 'package:belajar_nahwu_sharaf/data/pemuat.dart';
import 'package:belajar_nahwu_sharaf/gaya/tema.dart';
import 'package:belajar_nahwu_sharaf/layar/penjelasan.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Membuka layar penjelasan semua pelajaran di `data/`, satu per satu. Tombol ke
/// cek paham membuka pelajaran berikutnya, dan silang kembali ke yang pertama.
void main() => runApp(const _Uji());

class _Uji extends StatefulWidget {
  const _Uji();

  @override
  State<_Uji> createState() => _UjiState();
}

class _UjiState extends State<_Uji> {
  final _semua = _muat();
  int _ke = 0;

  static Future<List<Pelajaran>> _muat() async {
    WidgetsFlutterBinding.ensureInitialized();
    final pemuat = Pemuat(rootBundle);
    return [
      for (final id in await pemuat.daftarPelajaran())
        await pemuat.pelajaran(id),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: temaAplikasi,
      home: FutureBuilder(
        future: _semua,
        builder: (context, muatan) {
          if (muatan.hasError) {
            return Scaffold(body: Center(child: Text('${muatan.error}')));
          }
          final semua = muatan.data;
          if (semua == null) return const Scaffold();
          return LayarPenjelasan(
            semua[_ke],
            key: ValueKey(_ke),
            bagian: (ke: _ke + 1, dari: semua.length),
            keluar: () => setState(() => _ke = 0),
            cek: () => setState(() => _ke = (_ke + 1) % semua.length),
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'gaya/tema.dart';

void main() {
  runApp(const BelajarApp());
}

class BelajarApp extends StatelessWidget {
  const BelajarApp({super.key});

  static const nama = 'Belajar Nahwu Sharaf';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: nama,
      theme: temaAplikasi,
      home: const Scaffold(body: Center(child: Text(nama))),
    );
  }
}

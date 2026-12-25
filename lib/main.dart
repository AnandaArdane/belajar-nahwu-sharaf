import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const BelajarApp());
}

class BelajarApp extends StatelessWidget {
  const BelajarApp({super.key});

  static const nama = 'Belajar Nahwu Sharaf';

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: nama,
      home: Scaffold(body: Center(child: Text(nama))),
    );
  }
}

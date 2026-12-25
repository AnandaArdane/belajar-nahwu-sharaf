import 'package:belajar_nahwu_sharaf/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('aplikasi terbuka dan menampilkan namanya', (tester) async {
    await tester.pumpWidget(const BelajarApp());

    expect(find.text(BelajarApp.nama), findsOneWidget);
  });
}

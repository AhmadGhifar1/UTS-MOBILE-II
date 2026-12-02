import 'package:flutter_test/flutter_test.dart';
import 'package:outdoorrent/main.dart';

void main() {
  testWidgets('OutdoorRent menampilkan halaman login', (tester) async {
    await tester.pumpWidget(const OutdoorRentApp());
    expect(find.text('OutdoorRent'), findsOneWidget);
    expect(find.text('MASUK'), findsOneWidget);
  });
}


import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('SICANTIK menampilkan dashboard utama', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SICANTIKApp());

    await tester.pumpAndSettle();

    expect(find.text('SI CANTIK'), findsOneWidget);
    expect(find.text('Layanan SICANTIK'), findsOneWidget);
    expect(find.text('Pengaduan'), findsOneWidget);
    expect(find.text('Bantuan'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
  });
}

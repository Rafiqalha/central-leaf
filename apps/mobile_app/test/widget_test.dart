import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/main.dart';

void main() {
  testWidgets('CentralMelonApp renders ScannerScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const CentralMelonApp());

    // Verify the app bar title is present
    expect(find.text('Central Melon Scanner'), findsOneWidget);

    // Verify the action buttons are present
    expect(find.text('Galeri'), findsOneWidget);
    expect(find.text('Kamera'), findsOneWidget);

    // Verify default state text
    expect(find.text('Belum ada daun yang dipindai.'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_aristides_bastidas/main.dart';

void main() {
  testWidgets('Smoke test - Verify HomeScreen renders', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const KamisMapApp());

    // Verify that the App Bar contains the title of the app.
    expect(find.text('Ruta Arístides Bastidas'), findsOneWidget);
  });
}

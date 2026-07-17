import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lingua/app.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: LinguaBridgeApp(),
      ),
    );
    // Verify the splash screen renders
    expect(find.text('LinguaBridge'), findsOneWidget);
  });
}

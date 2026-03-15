import 'package:flutter_test/flutter_test.dart';
import 'package:tux_escape/main.dart';

void main() {
  testWidgets('TuxEscape smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TuxEscape());

    // Verify that the title exists.
    expect(find.text('TuxEscape'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:tennis_game_client/main.dart';

void main() {
  testWidgets('App launch smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TennisApp());

    // Verify current main menu content is present.
    expect(find.text('PIXEL TENNIS'), findsOneWidget);
    expect(find.text('FIND MATCH'), findsOneWidget);
  });
}

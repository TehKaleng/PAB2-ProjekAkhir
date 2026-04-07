import 'package:flutter_test/flutter_test.dart';
import 'package:riview_game/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FilmReviewApp());

    // Verify that our app shows a title
    expect(find.text('Film Review'), findsOneWidget);
  });
}


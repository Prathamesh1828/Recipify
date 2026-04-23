import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_recipes/main.dart';

void main() {
  testWidgets('App launches without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Recipe Finder'), findsOneWidget);
  });
}

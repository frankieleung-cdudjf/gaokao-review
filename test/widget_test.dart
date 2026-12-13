import 'package:flutter_test/flutter_test.dart';
import 'package:melody/main.dart';

void main() {
  testWidgets('smoke', (WidgetTester tester) async {
    await tester.pumpWidget(const MelodyApp());
    expect(find.text('推荐'), findsOneWidget);
  });
}

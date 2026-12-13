import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gaokao_review/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GaokaoApp());
    expect(find.text('高中理科核心提分复习系统'), findsOneWidget);
    expect(find.text('今日学习'), findsOneWidget);
  });
}

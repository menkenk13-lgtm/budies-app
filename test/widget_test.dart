import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:budgies_app/main.dart';

void main() {
  testWidgets('App smoke test — onboarding renders', (WidgetTester tester) async {
    await tester.pumpWidget(const BudgiesApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

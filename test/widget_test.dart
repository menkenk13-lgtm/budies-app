import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:budgies_app/main.dart';
import 'package:budgies_app/main_navigation_shell.dart';
import 'package:budgies_app/models.dart';
import 'package:budgies_app/engine/budget_engine.dart';

void main() {
  Future<void> settleSheet(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
  }

  test('BudgetEngine reserves unpaid bills and adjusts daily safe limit', () {
    final now = DateTime(2026, 4, 20);
    final groups = [
      ChecklistGroup(id: 'bills', name: 'Bills', items: [
        ChecklistItem(id: '1', title: 'Rent', targetAmount: 5000, isCompleted: false),
      ]),
    ];
    final snap = BudgetEngine.computeDailySnapshot(
      currentSpendable: 15000,
      expenses: [],
      checklistGroups: groups,
      reserveUnpaidBills: true,
      paydayDay: 30,
      now: now,
    );
    expect(snap.daysUntilPayday, 10);
    expect(snap.dailySafeLimit, 1000);
    expect(snap.remainingToday, 1000);
    expect(BudgetEngine.simulateDailyLimitWithPlannedSpend(snapshot: snap, plannedSpendTotal: 2000), 800);
  });

  test('MoodState and suggestedDailySpend work as expected', () {
    final now = DateTime(2026, 4, 20);
    expect(BudgetEngine.computeMoodState(DateTime(2026, 4, 17), now), MoodState.awake);
    expect(BudgetEngine.computeMoodState(DateTime(2026, 4, 15), now), MoodState.mopey);
    expect(BudgetEngine.suggestedDailySpend(expenses: [], monthlyIncome: 25000, monthlyBills: 10000, now: now), 500);
  });

  testWidgets('Onboarding smoke test renders Taylor cleanly', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const BudgiesApp());
    await tester.pump();
    await settleSheet(tester);
    expect(find.text("Hi! I'm Taylor."), findsOneWidget);
  });

  testWidgets('Simulated user journey works end-to-end', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final initialState = AppStateData(
      hasCompletedOnboarding: true,
      userName: 'Alex',
      budgyName: 'Classic Ember Budgy (Kiwi)',
      hatchedAsset: 'assets/base-common.png',
      isRareBudgy: false,
      budgyRarity: 'COMMON',
      budgyRarityColorValue: 0xFF4A6B53,
      currentBalance: 10000,
      monthlyIncome: 25000,
      fixedExpensesFallback: 5000,
      paydayDay: 30,
      buckets: [MoneyBucket(id: 'b1', name: 'Travel', targetAmount: 3000, currentAmount: 0, isActiveGoal: true)],
      checklistGroups: [ChecklistGroup(id: 'bills', name: 'Bills', items: [])],
    );

    await tester.pumpWidget(MaterialApp(home: BudgiesMainNavigationShell(initialState: initialState)));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.add_rounded));
    await settleSheet(tester);
    await tester.tap(find.text('2').last);
    await tester.tap(find.text('0').last);
    await tester.tap(find.text('0').last);
    await tester.tap(find.text('Lunch'));
    await tester.pump();
    await tester.tap(find.text('Log It'));
    await settleSheet(tester);
    expect(find.text('₱9800'), findsWidgets);

    await tester.tap(find.byIcon(Icons.calendar_month_rounded));
    await settleSheet(tester);
    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await settleSheet(tester);
    expect(find.text('₱10000'), findsWidgets);

    await tester.tap(find.text('No-Spend Check-In (₱0 today)'));
    await settleSheet(tester);
    expect(find.text('1'), findsWidgets);

    await tester.tap(find.text('Buckets'));
    await tester.pump();
    await tester.tap(find.text('Transfer'));
    await settleSheet(tester);
    await tester.enterText(find.byType(TextField).last, '1000');
    await tester.tap(find.text('Confirm Transfer'));
    await settleSheet(tester);
    expect(find.text('₱9000'), findsWidgets);

    await tester.tap(find.text('Budgy'));
    await tester.pump();
    await tester.ensureVisible(find.text('Wardrobe'));
    await tester.tap(find.text('Wardrobe'));
    await settleSheet(tester);
    await tester.tap(find.text('Sprout Leaf'));
    await tester.pump();
    expect(find.text('Equipped'), findsOneWidget);
  });
}

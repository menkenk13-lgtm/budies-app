import 'dart:math';
import 'package:flutter/material.dart';
import '../models.dart';

class DailyBudgetSnapshot {
  final int dailySafeLimit;
  final int spentTodaySpendable;
  final int remainingToday;
  final int daysUntilPayday;
  final DateTime nextPayday;
  final double unpaidBillsTotal;
  final double availablePoolStartOfToday;
  final double billsShortfall;

  const DailyBudgetSnapshot({
    required this.dailySafeLimit,
    required this.spentTodaySpendable,
    required this.remainingToday,
    required this.daysUntilPayday,
    required this.nextPayday,
    required this.unpaidBillsTotal,
    required this.availablePoolStartOfToday,
    required this.billsShortfall,
  });
}

class BudgetEngine {
  static final Random _random = Random();

  static const List<CosmeticItem> allCosmetics = [
    CosmeticItem(id: 'hat_leaf', name: 'Sprout Leaf', slotType: SlotType.hat, unlockHint: 'Starter gift', icon: Icons.eco_rounded, accentColor: Color(0xFF5B9B6B)),
    CosmeticItem(id: 'acc_scarf', name: 'Cozy Scarf', slotType: SlotType.accessory, unlockHint: 'Reach a 7-day logging streak', icon: Icons.checkroom_rounded, accentColor: Color(0xFFE29D47)),
    CosmeticItem(id: 'hat_tophat', name: 'Scholar Cap', slotType: SlotType.hat, unlockHint: 'Reach Growing stage', icon: Icons.school_rounded, accentColor: Color(0xFF6B5B95)),
    CosmeticItem(id: 'theme_amber', name: 'Amber Glow', slotType: SlotType.colorTheme, unlockHint: 'Reach Thriving stage', icon: Icons.auto_awesome_rounded, accentColor: Color(0xFFFFB300)),
    CosmeticItem(id: 'acc_badge', name: 'Steady Crest', slotType: SlotType.accessory, unlockHint: 'Complete any Money Bucket goal', icon: Icons.workspace_premium_rounded, accentColor: Color(0xFF42A5F5)),
  ];

  static int _clampedDay(int year, int month, int desiredDay) => desiredDay.clamp(1, DateTime(year, month + 1, 0).day);

  static DateTime nextPaydayDate(DateTime now, int paydayDay) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final int thisMonthDay = _clampedDay(today.year, today.month, paydayDay);
    if (today.day < thisMonthDay) return DateTime(today.year, today.month, thisMonthDay);
    final DateTime nextMonth = DateTime(today.year, today.month + 1, 1);
    return DateTime(nextMonth.year, nextMonth.month, _clampedDay(nextMonth.year, nextMonth.month, paydayDay));
  }

  static int daysUntilPayday(DateTime now, int paydayDay) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    return max(1, nextPaydayDate(today, paydayDay).difference(today).inDays);
  }

  static bool isPaydayToday(DateTime now, int paydayDay) => now.day == _clampedDay(now.year, now.month, paydayDay);

  static double sumSpendableForDate(List<LoggedExpense> expenses, DateTime date) => expenses
      .where((e) => e.sourceAccount == 'Spendable' && e.date.year == date.year && e.date.month == date.month && e.date.day == date.day)
      .fold(0.0, (sum, e) => sum + e.amount);

  static double sumAllAccountsForDate(List<LoggedExpense> expenses, DateTime date) => expenses
      .where((e) => e.date.year == date.year && e.date.month == date.month && e.date.day == date.day)
      .fold(0.0, (sum, e) => sum + e.amount);

  static double sumUnpaidBills(List<ChecklistGroup> groups) =>
      groups.expand((g) => g.items).where((i) => !i.isCompleted).fold(0.0, (s, i) => s + i.targetAmount);

  static bool hasLoggedForDate(List<LoggedExpense> expenses, DateTime date) => expenses
      .any((e) => e.date.year == date.year && e.date.month == date.month && e.date.day == date.day);

  static int suggestedDailySpend({
    required List<LoggedExpense> expenses,
    required double monthlyIncome,
    required double monthlyBills,
    required DateTime now,
  }) {
    final DateTime cutoff = now.subtract(const Duration(days: 14));
    final recent = expenses.where((e) => e.sourceAccount == 'Spendable' && e.amount > 0 && e.date.isAfter(cutoff)).toList();
    if (recent.length >= 2) {
      final total = recent.fold(0.0, (s, e) => s + e.amount);
      final oldest = recent.map((e) => e.date).reduce((a, b) => a.isBefore(b) ? a : b);
      final days = max(1, now.difference(oldest).inDays + 1);
      return (total / days).round();
    }
    return max(0.0, (monthlyIncome - monthlyBills) / 30.0).round();
  }

  static double sumAllBills(List<ChecklistGroup> groups) =>
      groups.expand((g) => g.items).fold(0.0, (s, i) => s + i.targetAmount);

  static DailyBudgetSnapshot computeDailySnapshot({
    required double currentSpendable,
    required List<LoggedExpense> expenses,
    required List<ChecklistGroup> checklistGroups,
    required bool reserveUnpaidBills,
    required int paydayDay,
    required DateTime now,
  }) {
    final DateTime nextPay = nextPaydayDate(now, paydayDay);
    final int daysLeft = daysUntilPayday(now, paydayDay);
    final double spentToday = sumSpendableForDate(expenses, now);
    final double unpaidBills = reserveUnpaidBills ? sumUnpaidBills(checklistGroups) : 0.0;
    final double balanceStartOfToday = currentSpendable + spentToday;
    final double rawPool = balanceStartOfToday - unpaidBills;
    final double shortfall = rawPool < 0 ? rawPool.abs() : 0.0;
    final double availablePool = max(0.0, rawPool);
    final int limit = (availablePool / daysLeft).floor();
    final int spentInt = spentToday.round();
    return DailyBudgetSnapshot(
      dailySafeLimit: limit,
      spentTodaySpendable: spentInt,
      remainingToday: limit - spentInt,
      daysUntilPayday: daysLeft,
      nextPayday: nextPay,
      unpaidBillsTotal: unpaidBills,
      availablePoolStartOfToday: availablePool,
      billsShortfall: shortfall,
    );
  }

  static int simulateDailyLimitWithPlannedSpend({
    required DailyBudgetSnapshot snapshot,
    required double plannedSpendTotal,
  }) {
    final double adjustedPool = max(0.0, snapshot.availablePoolStartOfToday - plannedSpendTotal);
    return (adjustedPool / snapshot.daysUntilPayday).floor();
  }

  static double forecastBalance({
    required double currentSpendable,
    required double monthlyIncome,
    required double monthlyBills,
    required int assumedDailySpend,
    required int monthsAhead,
    required List<SimulatedSpendItem> simulations,
  }) {
    final double netMonthly = monthlyIncome - monthlyBills - (assumedDailySpend * 30.0);
    double projected = currentSpendable + (netMonthly * monthsAhead);
    for (final s in simulations) {
      if (s.monthOffset < monthsAhead) projected -= s.amount;
    }
    return max(0.0, projected);
  }

  static GrowthStage computeGrowthStage({required int streakDays, required double goalProgressPercent, required int daysActive}) {
    if (daysActive >= 180 || goalProgressPercent >= 1.0) return GrowthStage.evolved;
    if (streakDays >= 30 || goalProgressPercent >= 0.75) return GrowthStage.thriving;
    if (streakDays >= 7 || goalProgressPercent >= 0.25) return GrowthStage.growing;
    return GrowthStage.hatchling;
  }

  static MoodState computeMoodState(DateTime? lastLoggedDate, DateTime now) {
    if (lastLoggedDate == null) return MoodState.awake;
    final int daysSince = DateTime(now.year, now.month, now.day)
        .difference(DateTime(lastLoggedDate.year, lastLoggedDate.month, lastLoggedDate.day))
        .inDays;
    return daysSince > 3 ? MoodState.mopey : MoodState.awake;
  }

  static String budgyAssetPath({required bool isRare, required GrowthStage stage}) {
    switch (stage) {
      case GrowthStage.hatchling: return isRare ? 'assets/rare-base.png' : 'assets/base-common.png';
      case GrowthStage.growing: return isRare ? 'assets/rare-growing.png' : 'assets/base-growing.png';
      case GrowthStage.thriving: return isRare ? 'assets/rare-thriving.png' : 'assets/base-thriving.png';
      case GrowthStage.evolved: return isRare ? 'assets/rare-evolved.png' : 'assets/base-evolve.png';
    }
  }

  static String growthStageLabel(GrowthStage stage) {
    switch (stage) {
      case GrowthStage.hatchling: return 'Hatchling';
      case GrowthStage.growing: return 'Growing';
      case GrowthStage.thriving: return 'Thriving';
      case GrowthStage.evolved: return 'Evolved';
    }
  }

  static BudgySpecies rollRandomBudgySpecies() {
    final int roll = _random.nextInt(100);
    if (roll < 60) return const BudgySpecies(name: 'Classic Ember Budgy', rarity: 'COMMON', isRare: false, assetPath: 'assets/base-common.png', rarityColor: Color(0xFF4A6B53));
    if (roll < 85) return const BudgySpecies(name: 'Amber Aura Budgy', rarity: 'UNCOMMON', isRare: false, assetPath: 'assets/base-common.png', rarityColor: Color(0xFFE29D47));
    if (roll < 95) return const BudgySpecies(name: 'Frost Feather Budgy', rarity: 'RARE', isRare: true, assetPath: 'assets/rare-base.png', rarityColor: Color(0xFF42A5F5));
    if (roll < 99) return const BudgySpecies(name: 'Celestial Starlight Budgy', rarity: 'EPIC', isRare: true, assetPath: 'assets/rare-base.png', rarityColor: Color(0xFF9C27B0));
    return const BudgySpecies(name: 'Golden Phoenix Budgy', rarity: 'LEGENDARY', isRare: true, assetPath: 'assets/rare-base.png', rarityColor: Color(0xFFFFB300));
  }

  static List<String> evaluateCosmeticUnlocks({
    required List<String> currentUnlocked,
    required int streakDays,
    required GrowthStage stage,
    required bool anyBucketCompleted,
  }) {
    final Set<String> unlocked = Set<String>.from(currentUnlocked)..add('hat_leaf');
    if (streakDays >= 7) unlocked.add('acc_scarf');
    if (stage.index >= GrowthStage.growing.index) unlocked.add('hat_tophat');
    if (stage.index >= GrowthStage.thriving.index) unlocked.add('theme_amber');
    if (anyBucketCompleted) unlocked.add('acc_badge');
    return unlocked.toList();
  }
}

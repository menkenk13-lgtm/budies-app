import 'dart:math';
import 'package:flutter/material.dart';

class ExpenseRowItem {
  final TextEditingController labelController;
  final TextEditingController amountController;
  ExpenseRowItem({String label = '', String amount = ''})
      : labelController = TextEditingController(text: label),
        amountController = TextEditingController(text: amount);
  void dispose() {
    labelController.dispose();
    amountController.dispose();
  }
}

class LoggedExpense {
  final String id;
  String title;
  double amount;
  DateTime date;
  String sourceAccount;
  LoggedExpense({required this.id, required this.title, required this.amount, required this.date, this.sourceAccount = 'Spendable'});
}

class DailyLogEntry {
  final DateTime date;
  final int spent;
  final int limit;
  DailyLogEntry({required this.date, required this.spent, required this.limit});
  int get diff => limit - spent;
  bool get isSaved => diff >= 0;
}

class SimulatedSpendItem {
  final int dayOfMonth;
  final int monthOffset;
  final double amount;
  final String note;
  SimulatedSpendItem({required this.dayOfMonth, this.monthOffset = 0, required this.amount, this.note = 'Planned Spend'});
}

class ChecklistItem {
  String id;
  String title;
  double targetAmount;
  bool isCompleted;
  ChecklistItem({required this.id, required this.title, this.targetAmount = 0.0, this.isCompleted = false});
}

class ChecklistGroup {
  String id;
  String name;
  List<ChecklistItem> items;
  ChecklistGroup({required this.id, required this.name, required this.items});
}

enum BucketType { general, emergencyBuffer }
enum EmergencyTargetBasis { salaryDelay, fullReserve }
enum GrowthStage { hatchling, growing, thriving, evolved }

class MoneyBucket {
  String id;
  String name;
  double targetAmount;
  double currentAmount;
  bool isActiveGoal;
  BucketType bucketType;
  int delayDays;
  EmergencyTargetBasis emergencyBasis;
  int emergencyMultiplier;

  MoneyBucket({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    this.isActiveGoal = false,
    this.bucketType = BucketType.general,
    this.delayDays = 7,
    this.emergencyBasis = EmergencyTargetBasis.salaryDelay,
    this.emergencyMultiplier = 3,
  });

  bool get isCompleted => targetAmount > 0 && currentAmount >= targetAmount;
  double get progressPercent => targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
}

GrowthStage computeGrowthStage({required int streakDays, required double goalProgressPercent}) {
  if (streakDays >= 180 || goalProgressPercent >= 1.0) return GrowthStage.evolved;
  if (streakDays >= 30 || goalProgressPercent >= 0.75) return GrowthStage.thriving;
  if (streakDays >= 7 || goalProgressPercent >= 0.25) return GrowthStage.growing;
  return GrowthStage.hatchling;
}

String budgyAssetPath({required bool isRare, required GrowthStage stage}) {
  switch (stage) {
    case GrowthStage.hatchling:
      return isRare ? 'assets/rare-base.png' : 'assets/base-common.png';
    case GrowthStage.growing:
      return isRare ? 'assets/rare-growing.png' : 'assets/base-growing.png';
    case GrowthStage.thriving:
      return isRare ? 'assets/rare-thriving.png' : 'assets/base-thriving.png';
    case GrowthStage.evolved:
      return isRare ? 'assets/rare-evolved.png' : 'assets/base-evolve.png';
  }
}

String growthStageLabel(GrowthStage stage) {
  switch (stage) {
    case GrowthStage.hatchling: return 'Hatchling';
    case GrowthStage.growing: return 'Growing';
    case GrowthStage.thriving: return 'Thriving';
    case GrowthStage.evolved: return 'Evolved';
  }
}

class BudgySpecies {
  final String name;
  final String rarity;
  final bool isRare;
  final String assetPath;
  final Color rarityColor;

  BudgySpecies({
    required this.name,
    required this.rarity,
    this.isRare = false,
    required this.assetPath,
    required this.rarityColor,
  });
}

BudgySpecies rollRandomBudgySpecies() {
  int roll = Random().nextInt(100);
  if (roll < 50) {
    return BudgySpecies(name: 'Classic Ember Budgy', rarity: 'COMMON', isRare: false, assetPath: 'assets/base-common.png', rarityColor: const Color(0xFF4A6B53));
  } else if (roll < 75) {
    return BudgySpecies(name: 'Amber Aura Budgy', rarity: 'UNCOMMON', isRare: false, assetPath: 'assets/base-common.png', rarityColor: const Color(0xFFE29D47));
  } else if (roll < 90) {
    return BudgySpecies(name: 'Frost Feather Budgy', rarity: 'RARE', isRare: true, assetPath: 'assets/rare-base.png', rarityColor: const Color(0xFF42A5F5));
  } else if (roll < 98) {
    return BudgySpecies(name: 'Celestial Starlight Budgy', rarity: 'EPIC', isRare: true, assetPath: 'assets/rare-base.png', rarityColor: const Color(0xFF9C27B0));
  } else {
    return BudgySpecies(name: 'Golden Phoenix Budgy', rarity: 'LEGENDARY', isRare: true, assetPath: 'assets/rare-base.png', rarityColor: const Color(0xFFFFB300));
  }
}

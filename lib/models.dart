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

  LoggedExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    this.sourceAccount = 'Spendable',
  });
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
  SimulatedSpendItem({
    required this.dayOfMonth,
    this.monthOffset = 0,
    required this.amount,
    this.note = 'Planned Spend',
  });
}

class ChecklistItem {
  String id;
  String title;
  double targetAmount;
  bool isCompleted;

  ChecklistItem({
    required this.id,
    required this.title,
    this.targetAmount = 0.0,
    this.isCompleted = false,
  });
}

class ChecklistGroup {
  String id;
  String name;
  List<ChecklistItem> items;

  ChecklistGroup({
    required this.id,
    required this.name,
    required this.items,
  });
}

enum BucketType { general, emergencyBuffer }
enum EmergencyTargetBasis { salaryDelay, fullReserve }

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

class BudgySpecies {
  final String name;
  final String rarity;
  final String assetPath;
  final Color rarityColor;

  BudgySpecies({
    required this.name,
    required this.rarity,
    required this.assetPath,
    required this.rarityColor,
  });
}

BudgySpecies rollRandomBudgySpecies() {
  int roll = Random().nextInt(100);
  if (roll < 50) {
    return BudgySpecies(
      name: 'Classic Ember Budgy',
      rarity: 'COMMON 🟢',
      assetPath: 'assets/hatched budgy.png',
      rarityColor: const Color(0xFF4A6B53),
    );
  } else if (roll < 75) {
    return BudgySpecies(
      name: 'Amber Aura Budgy',
      rarity: 'UNCOMMON 🟠',
      assetPath: 'assets/hatched budgy.png',
      rarityColor: const Color(0xFFE29D47),
    );
  } else if (roll < 90) {
    return BudgySpecies(
      name: 'Frost Feather Budgy',
      rarity: 'RARE 🔵',
      assetPath: 'assets/hatched budgy.png',
      rarityColor: Colors.blue,
    );
  } else if (roll < 98) {
    return BudgySpecies(
      name: 'Celestial Starlight Budgy',
      rarity: 'EPIC 🟣',
      assetPath: 'assets/hatched budgy.png',
      rarityColor: Colors.purple,
    );
  } else {
    return BudgySpecies(
      name: 'Golden Phoenix Budgy',
      rarity: 'LEGENDARY 🌟',
      assetPath: 'assets/hatched budgy.png',
      rarityColor: Colors.amber,
    );
  }
}

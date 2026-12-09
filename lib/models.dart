import 'package:flutter/material.dart';

enum BucketType { general, emergencyBuffer }
enum EmergencyTargetBasis { salaryDelay, fullReserve }
enum GrowthStage { hatchling, growing, thriving, evolved }
enum MoodState { awake, mopey }
enum SlotType { hat, accessory, colorTheme }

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
  final String title;
  final double amount;
  final DateTime date;
  final String sourceAccount;
  LoggedExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    this.sourceAccount = 'Spendable',
  });
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'date': date.toIso8601String(),
        'sourceAccount': sourceAccount,
      };
  factory LoggedExpense.fromJson(Map<String, dynamic> j) => LoggedExpense(
        id: j['id'] as String,
        title: j['title'] as String,
        amount: (j['amount'] as num).toDouble(),
        date: DateTime.parse(j['date'] as String),
        sourceAccount: (j['sourceAccount'] as String?) ?? 'Spendable',
      );
}

class SimulatedSpendItem {
  final String id;
  final int dayOfMonth;
  final int monthOffset;
  final double amount;
  final String note;
  SimulatedSpendItem({
    required this.id,
    required this.dayOfMonth,
    this.monthOffset = 0,
    required this.amount,
    this.note = 'Planned Spend',
  });
  Map<String, dynamic> toJson() => {
        'id': id,
        'dayOfMonth': dayOfMonth,
        'monthOffset': monthOffset,
        'amount': amount,
        'note': note,
      };
  factory SimulatedSpendItem.fromJson(Map<String, dynamic> j) => SimulatedSpendItem(
        id: (j['id'] as String?) ?? DateTime.now().millisecondsSinceEpoch.toString(),
        dayOfMonth: j['dayOfMonth'] as int,
        monthOffset: (j['monthOffset'] as int?) ?? 0,
        amount: (j['amount'] as num).toDouble(),
        note: (j['note'] as String?) ?? 'Planned Spend',
      );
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
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'targetAmount': targetAmount,
        'isCompleted': isCompleted,
      };
  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(
        id: j['id'] as String,
        title: j['title'] as String,
        targetAmount: (j['targetAmount'] as num).toDouble(),
        isCompleted: (j['isCompleted'] as bool?) ?? false,
      );
}

class ChecklistGroup {
  String id;
  String name;
  List<ChecklistItem> items;
  ChecklistGroup({required this.id, required this.name, required this.items});
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'items': items.map((e) => e.toJson()).toList(),
      };
  factory ChecklistGroup.fromJson(Map<String, dynamic> j) => ChecklistGroup(
        id: j['id'] as String,
        name: j['name'] as String,
        items: (j['items'] as List<dynamic>)
            .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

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
  double get progressPercent =>
      targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        'isActiveGoal': isActiveGoal,
        'bucketType': bucketType.name,
        'delayDays': delayDays,
        'emergencyBasis': emergencyBasis.name,
        'emergencyMultiplier': emergencyMultiplier,
      };
  factory MoneyBucket.fromJson(Map<String, dynamic> j) => MoneyBucket(
        id: j['id'] as String,
        name: j['name'] as String,
        targetAmount: (j['targetAmount'] as num).toDouble(),
        currentAmount: (j['currentAmount'] as num).toDouble(),
        isActiveGoal: (j['isActiveGoal'] as bool?) ?? false,
        bucketType: BucketType.values.firstWhere(
            (e) => e.name == j['bucketType'],
            orElse: () => BucketType.general),
        delayDays: (j['delayDays'] as int?) ?? 7,
        emergencyBasis: EmergencyTargetBasis.values.firstWhere(
            (e) => e.name == j['emergencyBasis'],
            orElse: () => EmergencyTargetBasis.salaryDelay),
        emergencyMultiplier: (j['emergencyMultiplier'] as int?) ?? 3,
      );
}

class CosmeticItem {
  final String id;
  final String name;
  final SlotType slotType;
  final String unlockHint;
  final IconData icon;
  final Color accentColor;
  const CosmeticItem({
    required this.id,
    required this.name,
    required this.slotType,
    required this.unlockHint,
    required this.icon,
    required this.accentColor,
  });
}

class BudgySpecies {
  final String name;
  final String rarity;
  final bool isRare;
  final String assetPath;
  final Color rarityColor;
  const BudgySpecies({
    required this.name,
    required this.rarity,
    this.isRare = false,
    required this.assetPath,
    required this.rarityColor,
  });
}

class AppStateData {
  bool hasCompletedOnboarding;
  String userName;
  String budgyName;
  String hatchedAsset;
  bool isRareBudgy;
  String budgyRarity;
  int budgyRarityColorValue;
  double currentBalance;
  double monthlyIncome;
  double fixedExpensesFallback;
  int paydayDay;
  bool reserveUnpaidBills;
  int streakDays;
  DateTime? lastLoggedDate;
  DateTime? lastPaydayRefillDate;
  DateTime firstActiveDate;
  List<String> unlockedCosmeticIds;
  Map<String, String?> equippedCosmetics;
  List<MoneyBucket> buckets;
  List<ChecklistGroup> checklistGroups;
  List<LoggedExpense> loggedExpenses;
  List<SimulatedSpendItem> simulations;

  AppStateData({
    required this.hasCompletedOnboarding,
    required this.userName,
    required this.budgyName,
    required this.hatchedAsset,
    required this.isRareBudgy,
    required this.budgyRarity,
    required this.budgyRarityColorValue,
    required this.currentBalance,
    required this.monthlyIncome,
    required this.fixedExpensesFallback,
    this.paydayDay = 30,
    this.reserveUnpaidBills = true,
    this.streakDays = 0,
    this.lastLoggedDate,
    this.lastPaydayRefillDate,
    DateTime? firstActiveDate,
    List<String>? unlockedCosmeticIds,
    Map<String, String?>? equippedCosmetics,
    List<MoneyBucket>? buckets,
    List<ChecklistGroup>? checklistGroups,
    List<LoggedExpense>? loggedExpenses,
    List<SimulatedSpendItem>? simulations,
  })  : firstActiveDate = firstActiveDate ?? DateTime.now(),
        unlockedCosmeticIds = unlockedCosmeticIds ?? ['hat_leaf'],
        equippedCosmetics = equippedCosmetics ?? {'hat': null, 'accessory': null, 'colorTheme': null},
        buckets = buckets ?? [],
        checklistGroups = checklistGroups ?? [],
        loggedExpenses = loggedExpenses ?? [],
        simulations = simulations ?? [];

  Map<String, dynamic> toJson() => {
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'userName': userName,
        'budgyName': budgyName,
        'hatchedAsset': hatchedAsset,
        'isRareBudgy': isRareBudgy,
        'budgyRarity': budgyRarity,
        'budgyRarityColorValue': budgyRarityColorValue,
        'currentBalance': currentBalance,
        'monthlyIncome': monthlyIncome,
        'fixedExpensesFallback': fixedExpensesFallback,
        'paydayDay': paydayDay,
        'reserveUnpaidBills': reserveUnpaidBills,
        'streakDays': streakDays,
        'lastLoggedDate': lastLoggedDate?.toIso8601String(),
        'lastPaydayRefillDate': lastPaydayRefillDate?.toIso8601String(),
        'firstActiveDate': firstActiveDate.toIso8601String(),
        'unlockedCosmeticIds': unlockedCosmeticIds,
        'equippedCosmetics': equippedCosmetics,
        'buckets': buckets.map((b) => b.toJson()).toList(),
        'checklistGroups': checklistGroups.map((g) => g.toJson()).toList(),
        'loggedExpenses': loggedExpenses.map((e) => e.toJson()).toList(),
        'simulations': simulations.map((s) => s.toJson()).toList(),
      };

  factory AppStateData.fromJson(Map<String, dynamic> j) => AppStateData(
        hasCompletedOnboarding: (j['hasCompletedOnboarding'] as bool?) ?? false,
        userName: (j['userName'] as String?) ?? 'Alex',
        budgyName: (j['budgyName'] as String?) ?? 'Budgy',
        hatchedAsset: (j['hatchedAsset'] as String?) ?? 'assets/base-common.png',
        isRareBudgy: (j['isRareBudgy'] as bool?) ?? false,
        budgyRarity: (j['budgyRarity'] as String?) ?? 'COMMON',
        budgyRarityColorValue: (j['budgyRarityColorValue'] as int?) ?? 0xFF4A6B53,
        currentBalance: (j['currentBalance'] as num?)?.toDouble() ?? 0.0,
        monthlyIncome: (j['monthlyIncome'] as num?)?.toDouble() ?? 0.0,
        fixedExpensesFallback: (j['fixedExpensesFallback'] as num?)?.toDouble() ?? 0.0,
        paydayDay: (j['paydayDay'] as int?) ?? 30,
        reserveUnpaidBills: (j['reserveUnpaidBills'] as bool?) ?? true,
        streakDays: (j['streakDays'] as int?) ?? 0,
        lastLoggedDate: j['lastLoggedDate'] != null ? DateTime.parse(j['lastLoggedDate'] as String) : null,
        lastPaydayRefillDate: j['lastPaydayRefillDate'] != null ? DateTime.parse(j['lastPaydayRefillDate'] as String) : null,
        firstActiveDate: j['firstActiveDate'] != null ? DateTime.parse(j['firstActiveDate'] as String) : DateTime.now(),
        unlockedCosmeticIds: (j['unlockedCosmeticIds'] as List<dynamic>?)?.map((e) => e as String).toList() ?? ['hat_leaf'],
        equippedCosmetics: (j['equippedCosmetics'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v as String?)) ?? {'hat': null, 'accessory': null, 'colorTheme': null},
        buckets: (j['buckets'] as List<dynamic>?)?.map((e) => MoneyBucket.fromJson(e as Map<String, dynamic>)).toList() ?? [],
        checklistGroups: (j['checklistGroups'] as List<dynamic>?)?.map((e) => ChecklistGroup.fromJson(e as Map<String, dynamic>)).toList() ?? [],
        loggedExpenses: (j['loggedExpenses'] as List<dynamic>?)?.map((e) => LoggedExpense.fromJson(e as Map<String, dynamic>)).toList() ?? [],
        simulations: (j['simulations'] as List<dynamic>?)?.map((e) => SimulatedSpendItem.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      );
}

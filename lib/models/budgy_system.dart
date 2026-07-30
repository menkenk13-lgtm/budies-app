import 'dart:math';

// ==========================================
// 1. ENUMS & CONSTANTS
// ==========================================

enum ToleranceModel { gentle, balanced, sprint }

enum RarityTier { common, uncommon, rare, epic, legendary }

enum GrowthStage { hatchling, growing, thriving, evolved }

enum MoodState { awake, mopey }

enum SlotType { hat, accessory, colorTheme }

enum UnlockMethod { starter, milestoneReward, questRewardPool }

// ==========================================
// 2. DATA MODELS
// ==========================================

class User {
  final String id;
  String name;
  double income;
  double fixedBills;
  double monthlyGoalAmount;
  ToleranceModel toleranceModel;
  int consecutiveLogStreak;
  DateTime lastLoggedDate;

  User({
    required this.id,
    required this.name,
    required this.income,
    required this.fixedBills,
    required this.monthlyGoalAmount,
    required this.toleranceModel,
    this.consecutiveLogStreak = 0,
    required this.lastLoggedDate,
  });

  // Calculated Field: Flex Cash Pool divided by 30 days
  double get dailySafeToSpend {
    double flexCash = income - fixedBills - monthlyGoalAmount;
    if (flexCash <= 0) return 100.0; // Minimum default safe floor
    return flexCash / 30.0;
  }
}

class Budgy {
  final String id;
  final String ownerUserId;
  final String speciesId;
  final RarityTier rarityTier;
  GrowthStage growthStage;
  MoodState moodState;
  Map<SlotType, String?> equippedCosmetics; // SlotType -> CosmeticItem.id

  Budgy({
    required this.id,
    required this.ownerUserId,
    required this.speciesId,
    required this.rarityTier,
    this.growthStage = GrowthStage.hatchling,
    this.moodState = MoodState.awake,
    Map<SlotType, String?>? equippedCosmetics,
  }) : equippedCosmetics = equippedCosmetics ??
            {
              SlotType.hat: null,
              SlotType.accessory: null,
              SlotType.colorTheme: null,
            };
}

class CosmeticItem {
  final String id;
  final String name;
  final SlotType slotType;
  final UnlockMethod unlockMethod;
  final String? sourceReference;
  final RarityTier rarityDisplay; // Purely visual flavor, no stat boost

  CosmeticItem({
    required this.id,
    required this.name,
    required this.slotType,
    required this.unlockMethod,
    this.sourceReference,
    required this.rarityDisplay,
  });
}

class SavingsGoal {
  final String id;
  final String ownerUserId;
  final double targetAmount;
  double currentAmount;
  final String? linkedCosmeticRewardId; // Guaranteed unlock upon completion

  SavingsGoal({
    required this.id,
    required this.ownerUserId,
    required this.targetAmount,
    this.currentAmount = 0.0,
    this.linkedCosmeticRewardId,
  });

  bool get isCompleted => currentAmount >= targetAmount;
}

class DailyQuest {
  final String id;
  final String questType; // e.g., "logged_at_least_one_expense_today"
  final List<String> rewardPool; // Only low-stakes common-tier cosmetic IDs

  DailyQuest({
    required this.id,
    required this.questType,
    required this.rewardPool,
  });
}

// ==========================================
// 3. CORE MECHANICS LOGIC ENGINE
// ==========================================

class BudgyMechanicsEngine {
  static final Random _random = Random();

  // --- 1. Hatch Reveal (One-time roll) ---
  // Weights: Common 60%, Uncommon 25%, Rare 10%, Epic 4%, Legendary 1%
  static Map<String, dynamic> rollHatchSpecies() {
    int roll = _random.nextInt(100); // 0 to 99

    if (roll < 60) {
      return {'speciesId': 'budgy_common_01', 'rarity': RarityTier.common};
    } else if (roll < 85) {
      return {'speciesId': 'budgy_uncommon_01', 'rarity': RarityTier.uncommon};
    } else if (roll < 95) {
      return {'speciesId': 'budgy_rare_01', 'rarity': RarityTier.rare};
    } else if (roll < 99) {
      return {'speciesId': 'budgy_epic_01', 'rarity': RarityTier.epic};
    } else {
      return {
        'speciesId': 'budgy_legendary_01',
        'rarity': RarityTier.legendary
      };
    }
  }

  // --- 2. Growth Stage Progression (Equal formula for all rarities) ---
  static GrowthStage calculateGrowthStage({
    required int streakDays,
    required bool hasCompletedMajorGoal,
    required int monthsActive,
  }) {
    if (monthsActive >= 6) {
      return GrowthStage.evolved;
    }
    if (streakDays >= 30 || hasCompletedMajorGoal) {
      return GrowthStage.thriving;
    }
    if (streakDays >= 7) {
      return GrowthStage.growing;
    }
    return GrowthStage.hatchling;
  }

  // --- 3. Mopey State Calculation ---
  static MoodState calculateMoodState(DateTime lastLoggedDate) {
    DateTime now = DateTime.now();
    Duration difference = now.difference(lastLoggedDate);

    // If last logged > 3 days ago -> Mopey
    if (difference.inDays > 3) {
      return MoodState.mopey;
    }
    return MoodState.awake;
  }

  // --- 4. Daily Quest Reward Selection ---
  // Draws ONLY from small pre-approved common pool
  static String? drawDailyQuestReward({
    required DailyQuest quest,
    required List<String> ownedCosmeticIds,
  }) {
    // Filter out already owned items
    List<String> unownedPool =
        quest.rewardPool.where((id) => !ownedCosmeticIds.contains(id)).toList();

    if (unownedPool.isEmpty) {
      return null; // Signals to award a non-cosmetic acknowledgment instead
    }

    // Select random item from remaining pool
    int index = _random.nextInt(unownedPool.length);
    return unownedPool[index];
  }
}

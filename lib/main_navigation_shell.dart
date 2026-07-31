import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models.dart';
import 'screens/home_screen.dart';
import 'screens/journey_screen.dart';
import 'screens/budgy_screen.dart';
import 'screens/money_buckets_screen.dart';

class BudgiesMainNavigationShell extends StatefulWidget {
  final String budgyName;
  final String hatchedAsset;
  final String userName;
  final double currentBalance;
  final double piggyBankAmount;
  final double monthlyIncome;
  final double fixedExpenses;
  final String goalName;
  final double monthlyGoalContribution;
  final List<MoneyBucket> initialBuckets;
  final bool isRareBudgy;
  final String budgyRarity;
  final Color budgyRarityColor;

  const BudgiesMainNavigationShell({
    super.key,
    required this.budgyName,
    required this.hatchedAsset,
    required this.userName,
    required this.currentBalance,
    required this.piggyBankAmount,
    required this.monthlyIncome,
    required this.fixedExpenses,
    required this.goalName,
    required this.monthlyGoalContribution,
    this.initialBuckets = const [],
    this.isRareBudgy = false,
    this.budgyRarity = 'COMMON',
    this.budgyRarityColor = const Color(0xFF4A6B53),
  });

  @override
  State<BudgiesMainNavigationShell> createState() =>
      _BudgiesMainNavigationShellState();
}

class _BudgiesMainNavigationShellState
    extends State<BudgiesMainNavigationShell> {
  int _currentTab = 0;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  late double _currentBalance;
  late double _monthlyIncome;
  late List<MoneyBucket> _moneyBuckets;

  final List<ChecklistGroup> _checklistGroups = [
    ChecklistGroup(id: '1', name: 'Bills', items: [
      ChecklistItem(id: '101', title: 'Rent', targetAmount: 8500),
      ChecklistItem(id: '102', title: 'Internet Bill', targetAmount: 1500),
    ]),
    ChecklistGroup(id: '2', name: 'Payment Tracking', items: [
      ChecklistItem(
          id: '201', title: 'Monthly Savings Reserve', targetAmount: 3000),
    ]),
  ];

  final List<LoggedExpense> _loggedExpensesList = [];
  final Map<String, DailyLogEntry> _dailyLogs = {};
  final List<SimulatedSpendItem> _activeSimulations = [];

  // Streak tracking
  int _streakDays = 0;
  DateTime? _lastLoggedDate;

  // Numpad state (kept in shell so it resets on close)
  String _numpadValue = '0';

  @override
  void initState() {
    super.initState();
    _currentBalance = widget.currentBalance;
    _monthlyIncome = widget.monthlyIncome;
    if (widget.initialBuckets.isNotEmpty) {
      _moneyBuckets = List.from(widget.initialBuckets);
    } else {
      _moneyBuckets = [
        MoneyBucket(
          id: '1',
          name: widget.goalName.isEmpty ? 'Travel Goal' : widget.goalName,
          targetAmount:
              widget.monthlyGoalContribution > 0
                  ? widget.monthlyGoalContribution
                  : 3000.0,
          currentAmount: 0.0,
          isActiveGoal: true,
          bucketType: BucketType.general,
        ),
      ];
    }
    _startClock();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _startClock() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      DateTime current = DateTime.now();
      if (current.day != _now.day) {
        _finalizeDayAndReset(previousDate: _now);
      }
      if (mounted) setState(() => _now = current);
    });
  }

  void _finalizeDayAndReset({required DateTime previousDate}) {
    String key =
        "${previousDate.year}-${previousDate.month}-${previousDate.day}";
    _dailyLogs[key] = DailyLogEntry(
      date: previousDate,
      spent: _calculateSpentForDate(previousDate),
      limit: _calculatedDailyLimit,
    );
  }

  int _calculateSpentForDate(DateTime date) {
    double total = 0.0;
    for (var exp in _loggedExpensesList) {
      if (exp.date.year == date.year &&
          exp.date.month == date.month &&
          exp.date.day == date.day) {
        total += exp.amount;
      }
    }
    return total.toInt();
  }

  int get _spentToday => _calculateSpentForDate(_now);

  int get _calculatedDailyLimit {
    double activeGoalContrib = 0.0;
    for (var b in _moneyBuckets) {
      if (b.isActiveGoal) {
        activeGoalContrib = b.targetAmount;
        break;
      }
    }
    double flex = _monthlyIncome - widget.fixedExpenses - activeGoalContrib;
    if (flex < 0) flex = 0;
    return (flex / 30.0).clamp(1.0, double.infinity).toInt();
  }

  MoneyBucket? get _activeGoalBucket {
    for (var b in _moneyBuckets) {
      if (b.isActiveGoal) return b;
    }
    return null;
  }

  double get _totalSavings =>
      _moneyBuckets.fold(0.0, (sum, b) => sum + b.currentAmount);

  GrowthStage get _growthStage {
    double goalProgress = _activeGoalBucket?.progressPercent ?? 0.0;
    return computeGrowthStage(
        streakDays: _streakDays, goalProgressPercent: goalProgress);
  }

  String get _currentBudgyAsset =>
      budgyAssetPath(isRare: widget.isRareBudgy, stage: _growthStage);

  void _updateStreak() {
    DateTime today = DateTime.now();
    if (_lastLoggedDate == null) {
      _streakDays = 1;
    } else {
      int daysDiff = DateTime(today.year, today.month, today.day)
          .difference(DateTime(
              _lastLoggedDate!.year,
              _lastLoggedDate!.month,
              _lastLoggedDate!.day))
          .inDays;
      if (daysDiff == 0) {
        // Same day — streak unchanged
      } else if (daysDiff == 1) {
        _streakDays++;
      } else {
        _streakDays = 1; // Gap — reset
      }
    }
    _lastLoggedDate = today;
  }

  void _logSpend(String title, double amount, String sourceAccount) {
    setState(() {
      _loggedExpensesList.insert(
        0,
        LoggedExpense(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title.isEmpty ? 'Quick Spend' : title,
          amount: amount,
          date: DateTime.now(),
          sourceAccount: sourceAccount,
        ),
      );
      _currentBalance -= amount;
      if (_currentBalance < 0) _currentBalance = 0;
      _updateStreak();
    });
  }

  // ─────────────────────────────────────────────────────────────── Modals ───

  void _showLogSpendSheet(BuildContext context) {
    _numpadValue = '0';
    final titleCtrl = TextEditingController();
    String selectedAccount = 'Spendable';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) {
          void numTap(String v) {
            setSheet(() {
              if (v == '⌫') {
                _numpadValue = _numpadValue.length > 1
                    ? _numpadValue.substring(0, _numpadValue.length - 1)
                    : '0';
              } else if (v == '.') {
                if (!_numpadValue.contains('.')) _numpadValue += '.';
              } else {
                if (_numpadValue == '0') {
                  _numpadValue = v;
                } else if (_numpadValue.contains('.') &&
                    _numpadValue.split('.')[1].length >= 2) {
                  // max 2 decimal places
                } else {
                  _numpadValue += v;
                }
              }
            });
          }

          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Log Spend',
                                style: GoogleFonts.outfit(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  color: Colors.white38),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ]),
                      // Amount display
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          '₱$_numpadValue',
                          style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 44,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      // Numpad rows
                      ...['1 2 3', '4 5 6', '7 8 9', '. 0 ⌫'].map((row) {
                        return Row(
                          children: row.split(' ').map((k) {
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => numTap(k),
                                child: Container(
                                  margin: const EdgeInsets.all(4),
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: k == '⌫'
                                        ? Colors.white.withOpacity(0.05)
                                        : Colors.white.withOpacity(0.09),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Center(
                                    child: k == '⌫'
                                        ? const Icon(
                                            Icons.backspace_outlined,
                                            color: Colors.white54,
                                            size: 20)
                                        : Text(k,
                                            style: GoogleFonts.outfit(
                                                color: Colors.white,
                                                fontSize: 20,
                                                fontWeight:
                                                    FontWeight.w600)),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      }),
                      const SizedBox(height: 10),
                      // Description
                      TextField(
                        controller: titleCtrl,
                        style: GoogleFonts.outfit(
                            color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'What was it? (e.g. Lunch)',
                          hintStyle:
                              GoogleFonts.outfit(color: Colors.white30),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.08),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Account selector
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedAccount,
                            dropdownColor: const Color(0xFF1E1F28),
                            style: GoogleFonts.outfit(
                                color: Colors.white, fontSize: 14),
                            isExpanded: true,
                            items: [
                              'Spendable',
                              ..._moneyBuckets.map((b) => b.name)
                            ]
                                .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s,
                                        style: GoogleFonts.outfit(
                                            color: Colors.white,
                                            fontSize: 14))))
                                .toList(),
                            onChanged: (v) =>
                                setSheet(() => selectedAccount = v!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A6B53),
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: () {
                            double amount =
                                double.tryParse(_numpadValue) ?? 0;
                            if (amount > 0) {
                              _logSpend(
                                  titleCtrl.text, amount, selectedAccount);
                              Navigator.pop(context);
                            }
                          },
                          child: Text('Log It',
                              style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showPaydayPrompt() {
    final ctrl =
        TextEditingController(text: _monthlyIncome.toInt().toString());
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1F28),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Salary Refill',
            style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enter amount received:',
                style:
                    GoogleFonts.outfit(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              style:
                  GoogleFonts.outfit(fontSize: 16, color: Colors.white),
              decoration: InputDecoration(
                prefixText: '₱ ',
                prefixStyle:
                    GoogleFonts.outfit(color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Not now',
                  style:
                      GoogleFonts.outfit(color: Colors.white38))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A6B53)),
            onPressed: () {
              double val =
                  double.tryParse(ctrl.text) ?? _monthlyIncome;
              setState(() => _currentBalance += val);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                backgroundColor: const Color(0xFF4A6B53),
                content: Text(
                    '₱${val.toInt()} added to your balance!',
                    style: GoogleFonts.outfit(color: Colors.white)),
              ));
            },
            child: Text('Confirm',
                style: GoogleFonts.outfit(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showStatsCalendarModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Spend History',
                  style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white54),
                  onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 10),
            Expanded(
              child: _loggedExpensesList.isEmpty
                  ? Center(
                      child: Text('No expenses logged yet',
                          style: GoogleFonts.outfit(color: Colors.white38)))
                  : ListView.builder(
                      itemCount: _loggedExpensesList.length,
                      itemBuilder: (context, i) {
                        var e = _loggedExpensesList[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(children: [
                            Expanded(
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(e.title,
                                        style: GoogleFonts.outfit(
                                            color: Colors.white70,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold)),
                                    Text(e.sourceAccount,
                                        style: GoogleFonts.outfit(
                                            color: Colors.white38,
                                            fontSize: 11)),
                                  ]),
                            ),
                            Text('-₱${e.amount.toInt()}',
                                style: GoogleFonts.outfit(
                                    color: const Color(0xFFD96B43),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13)),
                          ]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChecklistBoardModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Container(
          height: MediaQuery.of(context).size.height * 0.75,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Payment Checklist',
                        style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    IconButton(
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.white54),
                        onPressed: () => Navigator.pop(context)),
                  ]),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: _checklistGroups.length,
                  itemBuilder: (context, gIdx) {
                    var group = _checklistGroups[gIdx];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.08)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(group.name,
                              style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: const Color(0xFFB85328))),
                          ...group.items.map((item) => Row(children: [
                                Checkbox(
                                  value: item.isCompleted,
                                  activeColor:
                                      const Color(0xFF4A6B53),
                                  checkColor: Colors.white,
                                  side: const BorderSide(
                                      color: Colors.white38),
                                  onChanged: (val) => setSheet(() =>
                                      item.isCompleted = val ?? false),
                                ),
                                Expanded(
                                  child: Text(
                                      '${item.title}  ·  ₱${item.targetAmount.toInt()}',
                                      style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          color: Colors.white60,
                                          fontWeight:
                                              FontWeight.w600)),
                                ),
                              ])),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────── Build ─

  @override
  Widget build(BuildContext context) {
    int dailyLimit = _calculatedDailyLimit;
    int remaining = dailyLimit - _spentToday;
    MoneyBucket? activeGoal = _activeGoalBucket;
    GrowthStage growthStage = _growthStage;
    String budgyAsset = _currentBudgyAsset;

    final List<Widget> tabs = [
      // 0 — Home
      HomeScreenView(
        budgyName: widget.budgyName,
        userName: widget.userName,
        budgyAsset: budgyAsset,
        currentBalance: _currentBalance,
        monthlyIncome: _monthlyIncome,
        fixedExpenses: widget.fixedExpenses,
        activeGoalBucket: activeGoal,
        totalSavings: _totalSavings,
        spentToday: _spentToday,
        loggedExpenses: _loggedExpensesList,
        now: _now,
        dailyLimit: dailyLimit,
        remaining: remaining,
        streakDays: _streakDays,
        onShowPaydayCheck: _showPaydayPrompt,
        onShowStatsCalendar: _showStatsCalendarModal,
        onShowChecklistBoard: _showChecklistBoardModal,
        onUpdateBalance: (v) => setState(() => _currentBalance = v),
        onUpdateIncome: (v) => setState(() => _monthlyIncome = v),
      ),

      // 1 — Journey
      JourneyScreenView(
        currentBalance: _currentBalance,
        monthlyIncome: _monthlyIncome,
        dailyLimit: dailyLimit,
        now: _now,
        activeSimulations: _activeSimulations,
        onSavePlan: (newBalance) {
          setState(() {
            _currentBalance = newBalance;
            _activeSimulations.clear();
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: const Color(0xFF4A6B53),
            content: Text('Plan saved & applied to Spendable Balance!',
                style: GoogleFonts.outfit(color: Colors.white)),
          ));
        },
        onClearSimulations: () => setState(() => _activeSimulations.clear()),
        onAddSimulation: (day, offset, amount, note) => setState(() =>
            _activeSimulations.add(SimulatedSpendItem(
                dayOfMonth: day,
                monthOffset: offset,
                amount: amount,
                note: note))),
      ),

      // 2 — Buckets
      MoneyBucketsScreenView(
        buckets: _moneyBuckets,
        dailySafeLimit: dailyLimit,
        fixedExpenses: widget.fixedExpenses,
        onUpdateBucket:
            (id, newName, newCurrent, newTarget, isHomeGoal, type, delayDays,
                eBasis, eMultiplier) {
          setState(() {
            int idx = _moneyBuckets.indexWhere((b) => b.id == id);
            if (idx != -1) {
              if (isHomeGoal) {
                for (var b in _moneyBuckets) {
                  b.isActiveGoal = false;
                }
              }
              _moneyBuckets[idx].name = newName;
              _moneyBuckets[idx].currentAmount = newCurrent;
              _moneyBuckets[idx].targetAmount = newTarget;
              _moneyBuckets[idx].isActiveGoal = isHomeGoal;
              _moneyBuckets[idx].bucketType = type;
              _moneyBuckets[idx].delayDays = delayDays;
              _moneyBuckets[idx].emergencyBasis = eBasis;
              _moneyBuckets[idx].emergencyMultiplier = eMultiplier;
            }
          });
        },
        onAddBucket: (name, current, target, type, eBasis, eMultiplier) {
          setState(() => _moneyBuckets.add(MoneyBucket(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name,
                currentAmount: current,
                targetAmount: target,
                bucketType: type,
                emergencyBasis: eBasis,
                emergencyMultiplier: eMultiplier,
              )));
        },
        onDeleteBucket: (id) =>
            setState(() => _moneyBuckets.removeWhere((b) => b.id == id)),
      ),

      // 3 — Budgy
      BudgyScreenView(
        budgyName: widget.budgyName,
        budgyAsset: budgyAsset,
        streakDays: _streakDays,
        growthStage: growthStage,
        budgyRarity: widget.budgyRarity,
        budgyRarityColor: widget.budgyRarityColor,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF14151C),
      body: IndexedStack(index: _currentTab, children: tabs),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showLogSpendSheet(context),
        backgroundColor: const Color(0xFF4A6B53),
        elevation: 6,
        child:
            const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: const Color(0xFF0D0E14),
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded, 'Home'),
              _navItem(1, Icons.map_outlined, 'Journey'),
              const SizedBox(width: 56), // notch gap
              _navItem(2, Icons.account_balance_wallet_outlined, 'Buckets'),
              _navItem(3, Icons.pets_rounded, 'Budgy'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    bool active = _currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = index),
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: active
                    ? const Color(0xFF5B9B6B)
                    : Colors.white38,
                size: 22),
            const SizedBox(height: 2),
            Text(label,
                style: GoogleFonts.outfit(
                    color: active
                        ? const Color(0xFF5B9B6B)
                        : Colors.white38,
                    fontSize: 10,
                    fontWeight: active
                        ? FontWeight.bold
                        : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

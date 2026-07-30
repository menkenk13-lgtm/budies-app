import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models.dart';
import 'helpers.dart';
import 'screens/home_screen.dart';
import 'screens/simulate_screen.dart';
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
      ChecklistItem(id: '201', title: 'Monthly Savings Reserve', targetAmount: 3000),
    ]),
  ];

  final List<LoggedExpense> _loggedExpensesList = [];
  final Map<String, DailyLogEntry> _dailyLogs = {};
  final List<SimulatedSpendItem> _activeSimulations = [];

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
          targetAmount: widget.monthlyGoalContribution > 0 ? widget.monthlyGoalContribution : 3000.0,
          currentAmount: 0.0,
          isActiveGoal: true,
          bucketType: BucketType.general,
        ),
      ];
    }

    _startSilentBackgroundClock();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _startSilentBackgroundClock() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      DateTime current = DateTime.now();
      if (current.day != _now.day) {
        _finalizeDayAndReset(previousDate: _now);
      }
      _now = current;
    });
  }

  void _finalizeDayAndReset({required DateTime previousDate}) {
    String key = "${previousDate.year}-${previousDate.month}-${previousDate.day}";
    int limit = _calculatedDailyLimit;
    int spent = _calculateSpentForDate(previousDate);
    _dailyLogs[key] = DailyLogEntry(
      date: previousDate,
      spent: spent,
      limit: limit,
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

  int get _spentToday {
    return _calculateSpentForDate(_now);
  }

  int get _calculatedDailyLimit {
    double activeGoalContribution = 0.0;
    for (var b in _moneyBuckets) {
      if (b.isActiveGoal) {
        activeGoalContribution = b.targetAmount;
        break;
      }
    }
    double flex = _monthlyIncome - widget.fixedExpenses - activeGoalContribution;
    if (flex < 0) flex = 0;
    double daily = flex / 30.0;
    return daily.clamp(1.0, double.infinity).toInt();
  }

  void _showPaydayPrompt() {
    final TextEditingController customRefillCtrl = TextEditingController(text: _monthlyIncome.toInt().toString());

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFFDF7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Salary Refill: Payday Check',
                style: GoogleFonts.outfit(color: const Color(0xFFB85328), fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF3E2723)),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Enter exact amount received today:', style: GoogleFonts.outfit(color: const Color(0xFF3E2723), fontSize: 13)),
              const SizedBox(height: 10),
              TextField(
                controller: customRefillCtrl,
                keyboardType: TextInputType.number,
                style: GoogleFonts.outfit(fontSize: 16),
                decoration: InputDecoration(
                  prefixText: '₱ ',
                  filled: true,
                  fillColor: const Color(0xFFFAF5EB),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Not now, ask me later', style: GoogleFonts.outfit(color: const Color(0xFF8D6E63))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A6B53),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                double refilledVal = double.tryParse(customRefillCtrl.text) ?? _monthlyIncome;
                setState(() {
                  _currentBalance += refilledVal;
                });
                Navigator.pop(context);
                _showPaydaySplitSuggestionModal(refilledVal);
              },
              child: Text('Confirm Refill', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showPaydaySplitSuggestionModal(double refillAmount) {
    double neededBills = widget.fixedExpenses > _currentBalance ? (widget.fixedExpenses - _currentBalance) : 0.0;
    if (neededBills > refillAmount) neededBills = refillAmount;

    double remainingRefill = refillAmount - neededBills;

    double emergencyAlloc = 0.0;
    for (var b in _moneyBuckets) {
      if (b.bucketType == BucketType.emergencyBuffer) {
        double gap = b.targetAmount - b.currentAmount;
        if (gap > 0) {
          emergencyAlloc = remainingRefill < gap ? remainingRefill : gap;
          break;
        }
      }
    }

    remainingRefill -= emergencyAlloc;

    List<MoneyBucket> otherBucketsWithGap = _moneyBuckets.where((b) => b.bucketType != BucketType.emergencyBuffer && b.currentAmount < b.targetAmount).toList();
    double otherAlloc = remainingRefill;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFFDF7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('Taylor\'s Refill Split Suggestion', style: GoogleFonts.outfit(color: const Color(0xFFB85328), fontWeight: FontWeight.bold, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Want Taylor to suggest how to split this ₱${refillAmount.toInt()} refill into your buckets?', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF3E2723))),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFFAF5EB), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE8DFD0))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ₱${neededBills.toInt()} to Fixed Bills Reserve', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
                    const SizedBox(height: 4),
                    Text('• ₱${emergencyAlloc.toInt()} to Emergency Buffer', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
                    const SizedBox(height: 4),
                    Text('• ₱${otherAlloc.toInt()} split across other goals', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('No thanks, keep full refill in Spendable', style: GoogleFonts.outfit(color: const Color(0xFF8D6E63))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
              onPressed: () {
                setState(() {
                  double totalMoved = emergencyAlloc + otherAlloc;
                  for (var b in _moneyBuckets) {
                    if (b.bucketType == BucketType.emergencyBuffer && emergencyAlloc > 0) {
                      b.currentAmount += emergencyAlloc;
                    } else if (b.bucketType != BucketType.emergencyBuffer && otherBucketsWithGap.contains(b) && otherAlloc > 0) {
                      b.currentAmount += (otherAlloc / otherBucketsWithGap.length);
                    }
                  }
                  _currentBalance -= totalMoved;
                  if (_currentBalance < 0) _currentBalance = 0;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF4A6B53),
                    content: Text('Applied Taylor\'s split to your Money Buckets!', style: GoogleFonts.outfit(color: Colors.white)),
                  ),
                );
              },
              child: Text('Apply This Split', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showStatsCalendarModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFFDF7),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Spend Log History', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF3E2723)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, crossAxisSpacing: 6, mainAxisSpacing: 6),
                  itemCount: 30,
                  itemBuilder: (context, index) {
                    int day = index + 1;
                    return Container(
                      decoration: BoxDecoration(color: const Color(0xFFFAF5EB), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE8DFD0))),
                      child: Center(child: Text('$day', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11))),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showChecklistBoardModal() {
    final TextEditingController groupNameCtrl = TextEditingController();
    final TextEditingController itemTitleCtrl = TextEditingController();
    final TextEditingController itemAmountCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFFDF7),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setChecklistState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Payment Checklist Tracking', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF3E2723)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: ListView.builder(
                      itemCount: _checklistGroups.length,
                      itemBuilder: (context, gIdx) {
                        var group = _checklistGroups[gIdx];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF5EB),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE8DFD0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(group.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFFB85328))),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF4A6B53)),
                                        onPressed: () {
                                          groupNameCtrl.text = group.name;
                                          showDialog(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text('Rename Group'),
                                              content: TextField(controller: groupNameCtrl),
                                              actions: [
                                                ElevatedButton(
                                                  onPressed: () {
                                                    setChecklistState(() {
                                                      group.name = groupNameCtrl.text;
                                                    });
                                                    Navigator.pop(context);
                                                  },
                                                  child: const Text('Save'),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFD96B43)),
                                        onPressed: () {
                                          setChecklistState(() {
                                            _checklistGroups.removeAt(gIdx);
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              ...group.items.map((item) {
                                return Row(
                                  children: [
                                    Checkbox(
                                      value: item.isCompleted,
                                      activeColor: const Color(0xFF4A6B53),
                                      onChanged: (val) {
                                        setChecklistState(() {
                                          item.isCompleted = val ?? false;
                                        });
                                      },
                                    ),
                                    Expanded(
                                      child: Text('${item.title} (₱${item.targetAmount.toInt()})', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold)),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 14, color: Color(0xFF4A6B53)),
                                      onPressed: () {
                                        itemTitleCtrl.text = item.title;
                                        itemAmountCtrl.text = item.targetAmount.toInt().toString();
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Edit Item'),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                TextField(controller: itemTitleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                                                TextField(controller: itemAmountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
                                              ],
                                            ),
                                            actions: [
                                              ElevatedButton(
                                                onPressed: () {
                                                  setChecklistState(() {
                                                    item.title = itemTitleCtrl.text;
                                                    item.targetAmount = double.tryParse(itemAmountCtrl.text) ?? item.targetAmount;
                                                  });
                                                  Navigator.pop(context);
                                                },
                                                child: const Text('Save'),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close_rounded, size: 14, color: Color(0xFFD96B43)),
                                      onPressed: () {
                                        setChecklistState(() {
                                          group.items.removeWhere((i) => i.id == item.id);
                                        });
                                      },
                                    ),
                                  ],
                                );
                              }).toList(),

                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () {
                                    itemTitleCtrl.clear();
                                    itemAmountCtrl.clear();
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: Text('Add Item to ${group.name}'),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            TextField(controller: itemTitleCtrl, decoration: const InputDecoration(hintText: 'Item Name')),
                                            TextField(controller: itemAmountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Target Amount (Optional)')),
                                          ],
                                        ),
                                        actions: [
                                          ElevatedButton(
                                            onPressed: () {
                                              if (itemTitleCtrl.text.isNotEmpty) {
                                                setChecklistState(() {
                                                  group.items.add(ChecklistItem(
                                                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                                                    title: itemTitleCtrl.text,
                                                    targetAmount: double.tryParse(itemAmountCtrl.text) ?? 0.0,
                                                  ));
                                                });
                                              }
                                              Navigator.pop(context);
                                            },
                                            child: const Text('Add Item'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.add_circle_outline_rounded, size: 16, color: Color(0xFF4A6B53)),
                                  label: Text('+ Add Item', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
                    onPressed: () {
                      groupNameCtrl.clear();
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Create New Group'),
                          content: TextField(controller: groupNameCtrl, decoration: const InputDecoration(hintText: 'Group Name')),
                          actions: [
                            ElevatedButton(
                              onPressed: () {
                                if (groupNameCtrl.text.isNotEmpty) {
                                  setChecklistState(() {
                                    _checklistGroups.add(ChecklistGroup(
                                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                                      name: groupNameCtrl.text,
                                      items: [],
                                    ));
                                  });
                                }
                                Navigator.pop(context);
                              },
                              child: const Text('Create Group'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_rounded, color: Colors.white),
                    label: Text('+ New Group', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openBucketsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MoneyBucketsScreenView(
          buckets: _moneyBuckets,
          dailySafeLimit: _calculatedDailyLimit,
          fixedExpenses: widget.fixedExpenses,
          onUpdateBucket: (id, newName, newCurrent, newTarget, isHomeGoal, type, delayDays, eBasis, eMultiplier) {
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
            setState(() {
              _moneyBuckets.add(MoneyBucket(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name,
                currentAmount: current,
                targetAmount: target,
                bucketType: type,
                emergencyBasis: eBasis,
                emergencyMultiplier: eMultiplier,
              ));
            });
          },
          onDeleteBucket: (id) {
            setState(() {
              _moneyBuckets.removeWhere((b) => b.id == id);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int dailyLimit = _calculatedDailyLimit;
    int remaining = dailyLimit - _spentToday;

    MoneyBucket? activeGoalBucket;
    for (var b in _moneyBuckets) {
      if (b.isActiveGoal) {
        activeGoalBucket = b;
        break;
      }
    }

    double totalSavings = _moneyBuckets.fold(0.0, (sum, item) => sum + item.currentAmount);

    final List<Widget> tabs = [
      HomeScreenView(
        budgyName: widget.budgyName,
        userName: widget.userName,
        currentBalance: _currentBalance,
        monthlyIncome: _monthlyIncome,
        fixedExpenses: widget.fixedExpenses,
        activeGoalBucket: activeGoalBucket,
        totalSavings: totalSavings,
        spentToday: _spentToday,
        loggedExpenses: _loggedExpensesList,
        now: _now,
        dailyLimit: dailyLimit,
        remaining: remaining,
        onUpdateBalance: (v) => setState(() => _currentBalance = v),
        onUpdateIncome: (v) => setState(() => _monthlyIncome = v),
        onShowPaydayCheck: _showPaydayPrompt,
        onShowDaysAhead: () {},
        onShowStatsCalendar: _showStatsCalendarModal,
        onShowChecklistBoard: _showChecklistBoardModal,
        onOpenBucketsScreen: _openBucketsScreen,
        onLogSpend: (title, amount, sourceAccount, logDate) {
          setState(() {
            _loggedExpensesList.insert(
              0,
              LoggedExpense(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: title.isEmpty ? 'Quick Spend' : title,
                amount: amount,
                date: logDate ?? DateTime.now(),
                sourceAccount: sourceAccount,
              ),
            );
            _currentBalance -= amount;
            if (_currentBalance < 0) _currentBalance = 0;
          });
        },
        onAddExtraIncome: (amount) => setState(() => _currentBalance += amount),
      ),

      SimulateForecastScreenView(
        currentBalance: _currentBalance,
        now: _now,
        activeSimulations: _activeSimulations,
        onSavePlan: (newBalance) {
          setState(() {
            _currentBalance = newBalance;
            _activeSimulations.clear();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF4A6B53),
              content: Text('Plan saved & applied to Spendable Balance!', style: GoogleFonts.outfit(color: Colors.white)),
            ),
          );
        },
        onClearSimulations: () => setState(() => _activeSimulations.clear()),
        onAddSimulation: (day, offset, amount, note) {
          setState(() {
            _activeSimulations.add(SimulatedSpendItem(dayOfMonth: day, monthOffset: offset, amount: amount, note: note));
          });
        },
      ),

      BudgyScreenView(
        budgyName: widget.budgyName,
        hatchedAsset: widget.hatchedAsset,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentTab,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFFFDF7),
          border: Border(top: BorderSide(color: Color(0xFFE8DFD0), width: 1.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTab,
          onTap: (index) => setState(() => _currentTab = index),
          backgroundColor: const Color(0xFFFFFDF7),
          selectedItemColor: const Color(0xFF4A6B53),
          unselectedItemColor: const Color(0xFF8D6E63),
          selectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: GoogleFonts.outfit(fontSize: 12),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_rounded), label: 'Simulate'),
            BottomNavigationBarItem(icon: Icon(Icons.pets_rounded), label: 'Budgy'),
          ],
        ),
      ),
    );
  }
}

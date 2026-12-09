import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models.dart';
import 'engine/budget_engine.dart';
import 'services/storage_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/journey_screen.dart';
import 'screens/budgy_screen.dart';
import 'screens/money_buckets_screen.dart';

class BudgiesMainNavigationShell extends StatefulWidget {
  final AppStateData initialState;
  const BudgiesMainNavigationShell({super.key, required this.initialState});

  @override
  State<BudgiesMainNavigationShell> createState() => _BudgiesMainNavigationShellState();
}

class _BudgiesMainNavigationShellState extends State<BudgiesMainNavigationShell> {
  int _currentTab = 0;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  late AppStateData _state;
  String _numpadValue = '0';

  @override
  void initState() {
    super.initState();
    _state = widget.initialState;
    if (_state.checklistGroups.isEmpty) {
      _state.checklistGroups = [ChecklistGroup(id: 'bills', name: 'Bills', items: [])];
    }
    _refreshUnlocks();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = DateTime.now();
      if (current.day != _now.day || current.minute != _now.minute) {
        if (mounted) setState(() => _now = current);
      } else {
        _now = current;
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _persist() => StorageService.saveState(_state);

  MoneyBucket? get _activeGoalBucket {
    for (final b in _state.buckets) {
      if (b.isActiveGoal) return b;
    }
    return null;
  }

  double get _monthlyBillsTotal {
    final double fromChecklist = BudgetEngine.sumAllBills(_state.checklistGroups);
    return fromChecklist > 0 ? fromChecklist : _state.fixedExpensesFallback;
  }

  DailyBudgetSnapshot get _snapshot => BudgetEngine.computeDailySnapshot(
        currentSpendable: _state.currentBalance,
        expenses: _state.loggedExpenses,
        checklistGroups: _state.checklistGroups,
        reserveUnpaidBills: _state.reserveUnpaidBills,
        paydayDay: _state.paydayDay,
        now: _now,
      );

  GrowthStage get _growthStage {
    final int daysActive = max(0, _now.difference(_state.firstActiveDate).inDays);
    return BudgetEngine.computeGrowthStage(
      streakDays: _state.streakDays,
      goalProgressPercent: _activeGoalBucket?.progressPercent ?? 0.0,
      daysActive: daysActive,
    );
  }

  void _refreshUnlocks() {
    _state.unlockedCosmeticIds = BudgetEngine.evaluateCosmeticUnlocks(
      currentUnlocked: _state.unlockedCosmeticIds,
      streakDays: _state.streakDays,
      stage: _growthStage,
      anyBucketCompleted: _state.buckets.any((b) => b.isCompleted),
    );
  }

  void _updateStreak() {
    final DateTime today = DateTime(_now.year, _now.month, _now.day);
    if (_state.lastLoggedDate == null) {
      _state.streakDays = 1;
    } else {
      final DateTime prev = DateTime(_state.lastLoggedDate!.year, _state.lastLoggedDate!.month, _state.lastLoggedDate!.day);
      final int diff = today.difference(prev).inDays;
      if (diff == 1) {
        _state.streakDays++;
      } else if (diff > 1) {
        _state.streakDays = 1;
      }
    }
    _state.lastLoggedDate = _now;
  }

  void _logSpend(String title, double amount, String sourceAccount) {
    setState(() {
      _state.loggedExpenses.insert(
        0,
        LoggedExpense(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title.isEmpty ? 'Quick Spend' : title,
          amount: amount,
          date: DateTime.now(),
          sourceAccount: sourceAccount,
        ),
      );
      if (sourceAccount == 'Spendable') {
        _state.currentBalance = max(0.0, _state.currentBalance - amount);
      } else {
        final idx = _state.buckets.indexWhere((b) => b.id == sourceAccount);
        if (idx != -1) {
          _state.buckets[idx].currentAmount = max(0.0, _state.buckets[idx].currentAmount - amount);
        }
      }
      _updateStreak();
      _refreshUnlocks();
    });
    _persist();
  }

  void _transferToBucket(String bucketId, double amountFromSpendable) {
    setState(() {
      final idx = _state.buckets.indexWhere((b) => b.id == bucketId);
      if (idx == -1) return;
      if (amountFromSpendable > 0) {
        final double moved = min(amountFromSpendable, _state.currentBalance);
        _state.currentBalance -= moved;
        _state.buckets[idx].currentAmount += moved;
      } else {
        final double moved = min(amountFromSpendable.abs(), _state.buckets[idx].currentAmount);
        _state.buckets[idx].currentAmount -= moved;
        _state.currentBalance += moved;
      }
      _refreshUnlocks();
    });
    _persist();
  }

  void _checkInNoSpendToday() {
    if (BudgetEngine.hasLoggedForDate(_state.loggedExpenses, _now)) return;
    _logSpend('No-Spend Day', 0.0, 'Spendable');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: const Color(0xFF4A6B53),
      content: Text('Checked in for ₱0 today. Streak updated.', style: GoogleFonts.outfit(color: Colors.white)),
    ));
  }

  void _deleteExpense(LoggedExpense exp) {
    setState(() {
      _state.loggedExpenses.removeWhere((e) => e.id == exp.id);
      if (exp.amount > 0) {
        if (exp.sourceAccount == 'Spendable') {
          _state.currentBalance += exp.amount;
        } else {
          final idx = _state.buckets.indexWhere((b) => b.id == exp.sourceAccount);
          if (idx != -1) _state.buckets[idx].currentAmount += exp.amount;
        }
      }
      _refreshUnlocks();
    });
    _persist();
  }

  void _showLogSpendSheet(BuildContext context) {
    _numpadValue = '0';
    final titleCtrl = TextEditingController();
    String selectedAccount = 'Spendable';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          void numTap(String v) {
            setSheet(() {
              if (v == 'DEL') {
                _numpadValue = _numpadValue.length > 1 ? _numpadValue.substring(0, _numpadValue.length - 1) : '0';
              } else if (v == '.') {
                if (!_numpadValue.contains('.')) _numpadValue += '.';
              } else {
                if (_numpadValue == '0') {
                  _numpadValue = v;
                } else if (!(_numpadValue.contains('.') && _numpadValue.split('.')[1].length >= 2)) {
                  _numpadValue += v;
                }
              }
            });
          }

          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const SizedBox(height: 12),
                Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Expanded(child: Text('Log Spend', overflow: TextOverflow.ellipsis, style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
                      IconButton(icon: const Icon(Icons.close_rounded, color: Colors.white38), onPressed: () => Navigator.pop(ctx)),
                    ]),
                    Text('₱$_numpadValue', style: GoogleFonts.outfit(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    ...['1 2 3', '4 5 6', '7 8 9', '. 0 DEL'].map((row) => Row(
                      children: row.split(' ').map((k) => Expanded(
                        child: GestureDetector(
                          onTap: () => numTap(k),
                          child: Container(
                            margin: const EdgeInsets.all(3),
                            height: 40,
                            decoration: BoxDecoration(color: k == 'DEL' ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.09), borderRadius: BorderRadius.circular(14)),
                            child: Center(
                              child: k == 'DEL'
                                  ? const Icon(Icons.backspace_outlined, color: Colors.white54, size: 20)
                                  : Text(k, style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      )).toList(),
                    )),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: ['Coffee', 'Lunch', 'Commute', 'Groceries'].map((tag) => ActionChip(
                        label: Text(tag, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11)),
                        backgroundColor: Colors.white.withOpacity(0.08),
                        side: BorderSide(color: Colors.white.withOpacity(0.12)),
                        onPressed: () => titleCtrl.text = tag,
                      )).toList(),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: titleCtrl,
                      style: GoogleFonts.outfit(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'What was it? (e.g. Lunch)',
                        hintStyle: GoogleFonts.outfit(color: Colors.white30),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.08),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedAccount,
                          dropdownColor: const Color(0xFF1E1F28),
                          isExpanded: true,
                          items: [
                            DropdownMenuItem(value: 'Spendable', child: Text('Spendable (₱${_state.currentBalance.toInt()})', style: GoogleFonts.outfit(color: Colors.white, fontSize: 14))),
                            ..._state.buckets.map((b) => DropdownMenuItem(value: b.id, child: Text('${b.name} (₱${b.currentAmount.toInt()})', style: GoogleFonts.outfit(color: Colors.white, fontSize: 14)))),
                          ],
                          onChanged: (v) {
                            if (v != null) setSheet(() => selectedAccount = v);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      onPressed: () {
                        final double amount = double.tryParse(_numpadValue) ?? 0;
                        if (amount > 0) {
                          _logSpend(titleCtrl.text.trim(), amount, selectedAccount);
                          Navigator.pop(ctx);
                        }
                      },
                      child: Text('Log It', style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ]),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }

  void _showPaydayPrompt() {
    final ctrl = TextEditingController(text: _state.monthlyIncome.toInt().toString());
    bool resetBills = BudgetEngine.isPaydayToday(_now, _state.paydayDay);
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: const Color(0xFF1E1F28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('Add Income / Payday', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Add pay received to Spendable:', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              style: GoogleFonts.outfit(fontSize: 16, color: Colors.white),
              decoration: InputDecoration(prefixText: '₱ ', prefixStyle: GoogleFonts.outfit(color: Colors.white70), filled: true, fillColor: Colors.white.withOpacity(0.1), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
            ),
            const SizedBox(height: 6),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Reset bills checklist for new cycle', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12)),
              value: resetBills,
              activeColor: const Color(0xFF4A6B53),
              checkColor: Colors.white,
              onChanged: (v) => setDlg(() => resetBills = v ?? false),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Not now', style: GoogleFonts.outfit(color: Colors.white38))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
              onPressed: () {
                final double val = double.tryParse(ctrl.text.trim()) ?? _state.monthlyIncome;
                setState(() {
                  _state.currentBalance += val;
                  if (resetBills) {
                    _state.lastPaydayRefillDate = DateTime.now();
                    for (final g in _state.checklistGroups) {
                      for (final item in g.items) {
                        item.isCompleted = false;
                      }
                    }
                  }
                });
                _persist();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  backgroundColor: const Color(0xFF4A6B53),
                  content: Text('₱${val.toInt()} added to Spendable.', style: GoogleFonts.outfit(color: Colors.white)),
                ));
              },
              child: Text('Confirm', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showStatsCalendarModal() {
    final int daysInMonth = DateTime(_now.year, _now.month + 1, 0).day;
    final int limit = _snapshot.dailySafeLimit;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          height: MediaQuery.of(ctx).size.height * 0.78,
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text('Monthly Pace Calendar', overflow: TextOverflow.ellipsis, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))),
              IconButton(icon: const Icon(Icons.close_rounded, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
            ]),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 6, crossAxisSpacing: 6),
              itemCount: daysInMonth,
              itemBuilder: (c, i) {
                final int day = i + 1;
                final DateTime cellDate = DateTime(_now.year, _now.month, day);
                final double spent = BudgetEngine.sumSpendableForDate(_state.loggedExpenses, cellDate);
                final bool hasLog = BudgetEngine.hasLoggedForDate(_state.loggedExpenses, cellDate);
                final bool isToday = day == _now.day;
                final Color bg = !hasLog
                    ? Colors.white.withOpacity(0.05)
                    : (spent <= limit ? const Color(0xFF5B9B6B).withOpacity(0.28) : const Color(0xFFD96B43).withOpacity(0.32));
                return Container(
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: isToday ? Border.all(color: Colors.white, width: 1.5) : null),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('$day', style: GoogleFonts.outfit(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    if (hasLog) Text('₱${spent.toInt()}', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 8)),
                  ]),
                );
              },
            ),
            const SizedBox(height: 14),
            Text('Logged Activity (tap trash to undo & refund)', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: _state.loggedExpenses.isEmpty
                  ? Center(child: Text('No expenses logged yet.', style: GoogleFonts.outfit(color: Colors.white38)))
                  : ListView.builder(
                      itemCount: _state.loggedExpenses.length,
                      itemBuilder: (c, i) {
                        final e = _state.loggedExpenses[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                          child: Row(children: [
                            Expanded(child: Text(e.title, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold))),
                            Text(e.amount == 0 ? '₱0' : '-₱${e.amount.toInt()}', style: GoogleFonts.outfit(color: e.amount == 0 ? const Color(0xFF5B9B6B) : const Color(0xFFD96B43), fontWeight: FontWeight.bold, fontSize: 13)),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.white38, size: 18),
                              onPressed: () {
                                _deleteExpense(e);
                                setSheet(() {});
                              },
                            ),
                          ]),
                        );
                      },
                    ),
            ),
          ]),
        ),
      ),
    );
  }

  void _showChecklistBoardModal() {
    final nameCtrl = TextEditingController();
    final amtCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          height: MediaQuery.of(ctx).size.height * 0.78,
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text('Bills Checklist', overflow: TextOverflow.ellipsis, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))),
              IconButton(icon: const Icon(Icons.close_rounded, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
            ]),
            Text('Checked bills release their reserved cash into your daily limit.', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 11)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: _state.checklistGroups.map((group) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.08))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(group.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFFE29D47))),
                    ...group.items.map((item) => Row(children: [
                      Checkbox(
                        value: item.isCompleted,
                        activeColor: const Color(0xFF4A6B53),
                        checkColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                        onChanged: (val) {
                          setState(() => item.isCompleted = val ?? false);
                          setSheet(() {});
                          _persist();
                        },
                      ),
                      Expanded(child: Text('${item.title} · ₱${item.targetAmount.toInt()}', style: GoogleFonts.outfit(fontSize: 12, color: item.isCompleted ? Colors.white38 : Colors.white70, decoration: item.isCompleted ? TextDecoration.lineThrough : null))),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.white30, size: 18),
                        onPressed: () {
                          setState(() => group.items.removeWhere((x) => x.id == item.id));
                          setSheet(() {});
                          _persist();
                        },
                      ),
                    ])),
                  ]),
                )).toList(),
              ),
            ),
            Row(children: [
              Expanded(
                flex: 3,
                child: TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(hintText: 'New bill name', hintStyle: const TextStyle(color: Colors.white30), isDense: true, filled: true, fillColor: Colors.white.withOpacity(0.08), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: TextField(controller: amtCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(hintText: '₱', hintStyle: const TextStyle(color: Colors.white30), isDense: true, filled: true, fillColor: Colors.white.withOpacity(0.08), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  final String title = nameCtrl.text.trim();
                  final double amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                  if (title.isNotEmpty && amt > 0) {
                    setState(() {
                      _state.checklistGroups.first.items.add(ChecklistItem(id: DateTime.now().millisecondsSinceEpoch.toString(), title: title, targetAmount: amt));
                    });
                    nameCtrl.clear();
                    amtCtrl.clear();
                    setSheet(() {});
                    _persist();
                  }
                },
                child: Text('Add', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DailyBudgetSnapshot snap = _snapshot;
    final GrowthStage stage = _growthStage;
    final MoodState mood = BudgetEngine.computeMoodState(_state.lastLoggedDate, _now);
    final String budgyAsset = BudgetEngine.budgyAssetPath(isRare: _state.isRareBudgy, stage: stage);
    final List<CosmeticItem> equippedItems = BudgetEngine.allCosmetics
        .where((c) => _state.equippedCosmetics[c.slotType.name] == c.id)
        .toList();

    final List<Widget> tabs = [
      HomeScreenView(
        budgyName: _state.budgyName,
        userName: _state.userName,
        budgyAsset: budgyAsset,
        currentBalance: _state.currentBalance,
        monthlyIncome: _state.monthlyIncome,
        paydayDay: _state.paydayDay,
        reserveUnpaidBills: _state.reserveUnpaidBills,
        activeGoalBucket: _activeGoalBucket,
        loggedExpenses: _state.loggedExpenses,
        buckets: _state.buckets,
        now: _now,
        snapshot: snap,
        streakDays: _state.streakDays,
        moodState: mood,
        hasLoggedToday: BudgetEngine.hasLoggedForDate(_state.loggedExpenses, _now),
        onNoSpendCheckIn: _checkInNoSpendToday,
        equippedCosmetics: equippedItems,
        onShowPaydayCheck: _showPaydayPrompt,
        onShowStatsCalendar: _showStatsCalendarModal,
        onShowChecklistBoard: _showChecklistBoardModal,
        onUpdateBalance: (v) { setState(() => _state.currentBalance = v); _persist(); },
        onUpdateIncome: (v) { setState(() => _state.monthlyIncome = v); _persist(); },
        onUpdatePayday: (d) { setState(() => _state.paydayDay = d); _persist(); },
        onToggleReserveBills: (b) { setState(() => _state.reserveUnpaidBills = b); _persist(); },
        onResetApp: () async {
          await StorageService.clearState();
          if (!mounted) return;
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const OnboardingStoryScreen()));
        },
      ),
      JourneyScreenView(
        currentBalance: _state.currentBalance,
        monthlyIncome: _state.monthlyIncome,
        monthlyBills: _monthlyBillsTotal,
        snapshot: snap,
        now: _now,
        activeSimulations: _state.simulations,
        onClearSimulations: () { setState(() => _state.simulations.clear()); _persist(); },
        onAddSimulation: (day, offset, amount, note) {
          setState(() => _state.simulations.add(SimulatedSpendItem(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                dayOfMonth: day,
                monthOffset: offset,
                amount: amount,
                note: note,
              )));
          _persist();
        },
        onRemoveSimulation: (id) { setState(() => _state.simulations.removeWhere((s) => s.id == id)); _persist(); },
      ),
      MoneyBucketsScreenView(
        buckets: _state.buckets,
        currentBalance: _state.currentBalance,
        dailySafeLimit: snap.dailySafeLimit,
        fixedExpenses: _monthlyBillsTotal,
        onTransferToBucket: _transferToBucket,
        onUpdateBucket: (id, name, current, target, isHomeGoal, type, delayDays, eBasis, eMultiplier) {
          setState(() {
            final idx = _state.buckets.indexWhere((b) => b.id == id);
            if (idx != -1) {
              if (isHomeGoal) {
                for (final b in _state.buckets) {
                  b.isActiveGoal = false;
                }
              }
              _state.buckets[idx]
                ..name = name
                ..currentAmount = current
                ..targetAmount = target
                ..isActiveGoal = isHomeGoal
                ..bucketType = type
                ..delayDays = delayDays
                ..emergencyBasis = eBasis
                ..emergencyMultiplier = eMultiplier;
              _refreshUnlocks();
            }
          });
          _persist();
        },
        onAddBucket: (name, current, target, type, eBasis, eMultiplier) {
          setState(() => _state.buckets.add(MoneyBucket(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name,
                currentAmount: current,
                targetAmount: target,
                bucketType: type,
                emergencyBasis: eBasis,
                emergencyMultiplier: eMultiplier,
              )));
          _persist();
        },
        onDeleteBucket: (id) { setState(() => _state.buckets.removeWhere((b) => b.id == id)); _persist(); },
      ),
      BudgyScreenView(
        budgyName: _state.budgyName,
        budgyAsset: budgyAsset,
        streakDays: _state.streakDays,
        growthStage: stage,
        moodState: mood,
        budgyRarity: _state.budgyRarity,
        budgyRarityColor: Color(_state.budgyRarityColorValue),
        unlockedCosmeticIds: _state.unlockedCosmeticIds,
        equippedCosmetics: _state.equippedCosmetics,
        anyBucketCompleted: _state.buckets.any((b) => b.isCompleted),
        onToggleEquipCosmetic: (item) {
          setState(() {
            final key = item.slotType.name;
            _state.equippedCosmetics[key] = _state.equippedCosmetics[key] == item.id ? null : item.id;
          });
          _persist();
        },
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF14151C),
      body: IndexedStack(index: _currentTab, children: tabs),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showLogSpendSheet(context),
        backgroundColor: const Color(0xFF4A6B53),
        elevation: 6,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: const Color(0xFF0D0E14),
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 60,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _navItem(0, Icons.home_rounded, 'Home'),
            _navItem(1, Icons.science_outlined, 'Simulate'),
            const SizedBox(width: 56),
            _navItem(2, Icons.account_balance_wallet_outlined, 'Buckets'),
            _navItem(3, Icons.pets_rounded, 'Budgy'),
          ]),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final bool active = _currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = index),
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: active ? const Color(0xFF5B9B6B) : Colors.white38, size: 22),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.outfit(color: active ? const Color(0xFF5B9B6B) : Colors.white38, fontSize: 10, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }
}

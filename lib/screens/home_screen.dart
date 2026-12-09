import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../engine/budget_engine.dart';

class HomeScreenView extends StatefulWidget {
  final String budgyName;
  final String userName;
  final String budgyAsset;
  final double currentBalance;
  final double monthlyIncome;
  final int paydayDay;
  final bool reserveUnpaidBills;
  final MoneyBucket? activeGoalBucket;
  final List<LoggedExpense> loggedExpenses;
  final List<MoneyBucket> buckets;
  final DateTime now;
  final DailyBudgetSnapshot snapshot;
  final int streakDays;
  final MoodState moodState;
  final bool hasLoggedToday;
  final VoidCallback onNoSpendCheckIn;
  final List<CosmeticItem> equippedCosmetics;
  final VoidCallback onShowPaydayCheck;
  final VoidCallback onShowStatsCalendar;
  final VoidCallback onShowChecklistBoard;
  final Function(double) onUpdateBalance;
  final Function(double) onUpdateIncome;
  final Function(int) onUpdatePayday;
  final Function(bool) onToggleReserveBills;
  final VoidCallback onResetApp;

  const HomeScreenView({
    super.key,
    required this.budgyName,
    required this.userName,
    required this.budgyAsset,
    required this.currentBalance,
    required this.monthlyIncome,
    required this.paydayDay,
    required this.reserveUnpaidBills,
    required this.activeGoalBucket,
    required this.loggedExpenses,
    required this.buckets,
    required this.now,
    required this.snapshot,
    required this.streakDays,
    required this.moodState,
    required this.hasLoggedToday,
    required this.onNoSpendCheckIn,
    this.equippedCosmetics = const [],
    required this.onShowPaydayCheck,
    required this.onShowStatsCalendar,
    required this.onShowChecklistBoard,
    required this.onUpdateBalance,
    required this.onUpdateIncome,
    required this.onUpdatePayday,
    required this.onToggleReserveBills,
    required this.onResetApp,
  });

  @override
  State<HomeScreenView> createState() => _HomeScreenViewState();
}

class _HomeScreenViewState extends State<HomeScreenView>
    with SingleTickerProviderStateMixin {
  late AnimationController _bobController;
  late Animation<double> _bobAnimation;
  bool _activityExpanded = false;

  @override
  void initState() {
    super.initState();
    _bobController = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _bobAnimation = Tween<double>(begin: -5.0, end: 5.0)
        .animate(CurvedAnimation(parent: _bobController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _bobController.dispose();
    super.dispose();
  }

  String get _speechText {
    if (widget.moodState == MoodState.mopey) {
      return "Missed you, ${widget.userName}. Ready whenever you want to check in.";
    }
    if (widget.snapshot.remainingToday < 0) {
      return "Over today's pace, ${widget.userName}. Tomorrow's limit will gently rebalance.";
    }
    if (widget.snapshot.spentTodaySpendable == 0) {
      final int hour = widget.now.hour;
      if (hour < 12) return "Good morning, ${widget.userName}. Ready for a calm day?";
      if (hour < 17) return "Hey ${widget.userName}, how is your day pacing?";
      return "Evening, ${widget.userName}. Quiet days add up.";
    }
    if (widget.snapshot.remainingToday > widget.snapshot.dailySafeLimit * 0.5) {
      return "Pacing smoothly today, ${widget.userName}.";
    }
    return "Close to today's pace. Keep an eye on Spendable.";
  }

  void _showEditModal(BuildContext context, String title, double currentValue, Function(double) onSave) {
    final ctrl = TextEditingController(text: currentValue.toInt().toString());
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1F28),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Update $title', style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: GoogleFonts.outfit(fontSize: 16, color: Colors.white),
              decoration: InputDecoration(
                prefixText: '₱ ',
                prefixStyle: GoogleFonts.outfit(color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () {
                onSave(double.tryParse(ctrl.text.trim()) ?? currentValue);
                Navigator.pop(context);
              },
              child: Text('Save', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14151C),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/onboarding_bg.jpeg', fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(color: const Color(0xFF1E2B22))),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.4, 1.0],
                  colors: [Colors.black.withOpacity(0.12), Colors.black.withOpacity(0.20), Colors.black.withOpacity(0.78)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(child: _buildBudgyScene()),
                _buildBottomPanel(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Hello, ${widget.userName}', overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17, shadows: const [Shadow(color: Colors.black54, blurRadius: 6)])),
            Text(_formatDate(widget.now),
                style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12, shadows: const [Shadow(color: Colors.black45, blurRadius: 4)]), overflow: TextOverflow.ellipsis),
          ]),
          ),
          Row(children: [
            if (widget.streakDays > 0)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.42),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange.withOpacity(0.6), width: 1),
                ),
                child: Row(children: [
                  const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 14),
                  const SizedBox(width: 4),
                  Text('${widget.streakDays}', style: GoogleFonts.outfit(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13)),
                ]),
              ),
            _iconBtn(Icons.fact_check_outlined, widget.onShowChecklistBoard),
            const SizedBox(width: 6),
            _iconBtn(Icons.calendar_month_rounded, widget.onShowStatsCalendar),
            const SizedBox(width: 6),
            _iconBtn(Icons.tune_rounded, () => _showSettingsSheet(context)),
          ]),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.black.withOpacity(0.38), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.2), width: 1)),
        child: Icon(icon, color: Colors.white.withOpacity(0.9), size: 18),
      ),
    );
  }

  Widget _buildBudgyScene() {
    final bool isMopey = widget.moodState == MoodState.mopey;
    return LayoutBuilder(builder: (context, constraints) {
      final double imgH = (constraints.maxHeight - (widget.equippedCosmetics.isNotEmpty ? 92.0 : 64.0)).clamp(44.0, 175.0);
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _bobAnimation,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, isMopey ? 2.0 : _bobAnimation.value),
                  child: Opacity(opacity: isMopey ? 0.78 : 1.0, child: child),
                ),
                child: Image.asset(
                  widget.budgyAsset,
                  height: imgH,
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) => Image.asset('assets/base-common.png', height: imgH, fit: BoxFit.contain,
                      errorBuilder: (c2, e2, s2) => SizedBox(height: imgH)),
                ),
              ),
          if (widget.equippedCosmetics.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: widget.equippedCosmetics.map((c) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.45),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.accentColor.withOpacity(0.6)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(c.icon, size: 12, color: c.accentColor),
                  const SizedBox(width: 4),
                  Text(c.name, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600)),
                ]),
              )).toList(),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            constraints: const BoxConstraints(maxWidth: 290),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.50),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.18), width: 1),
            ),
            child: Text(_speechText,
                style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.92), fontSize: 12, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center),
          ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildBottomPanel(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D0E14).withOpacity(0.92),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: Colors.white.withOpacity(0.07), width: 1),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 10),
          _buildSafeSpendPill(),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _buildGoalChip()),
            const SizedBox(width: 8),
            Expanded(child: _buildPaydayChip()),
          ]),
          const SizedBox(height: 8),
          _buildRecentActivity(),
        ],
      ),
    );
  }

  Widget _buildSafeSpendPill() {
    final s = widget.snapshot;
    final bool isOver = s.remainingToday < 0;
    final Color accent = isOver ? const Color(0xFFD96B43) : const Color(0xFF5B9B6B);
    final double spentRatio = s.dailySafeLimit > 0 ? (s.spentTodaySpendable / s.dailySafeLimit).clamp(0.0, 1.0) : (s.spentTodaySpendable > 0 ? 1.0 : 0.0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withOpacity(0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('SAFE TO SPEND TODAY',
                    style: GoogleFonts.outfit(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                const SizedBox(height: 2),
                Text('₱${s.remainingToday.abs()}${isOver ? ' over' : ''}',
                    style: GoogleFonts.outfit(color: isOver ? const Color(0xFFD96B43) : Colors.white, fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1)),
                Text('₱${s.spentTodaySpendable} spent · ₱${s.dailySafeLimit} limit · ${s.daysUntilPayday}d left',
                    style: GoogleFonts.outfit(color: Colors.white38, fontSize: 11)),
              ]),
            ),
            SizedBox(
              width: 52,
              height: 52,
              child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(value: spentRatio, strokeWidth: 5, backgroundColor: Colors.white12, valueColor: AlwaysStoppedAnimation<Color>(accent)),
                Text('${(spentRatio * 100).toInt()}%', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
              ]),
            ),
          ]),
          if (s.billsShortfall > 0) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: widget.onShowChecklistBoard,
              child: Row(children: [
                const Icon(Icons.info_outline_rounded, color: Color(0xFFE29D47), size: 13),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Unpaid bills exceed Spendable by ₱${s.billsShortfall.toInt()} · Tap to mark paid',
                      style: GoogleFonts.outfit(color: const Color(0xFFE29D47), fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ],
          if (!widget.hasLoggedToday) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: widget.onNoSpendCheckIn,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF5B9B6B).withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF5B9B6B).withOpacity(0.45)),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF5B9B6B), size: 15),
                  const SizedBox(width: 6),
                  Flexible(child: Text('No-Spend Check-In (₱0 today)', overflow: TextOverflow.ellipsis, style: GoogleFonts.outfit(color: const Color(0xFF5B9B6B), fontSize: 11, fontWeight: FontWeight.bold))),
                ]),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGoalChip() {
    final MoneyBucket? goal = widget.activeGoalBucket;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.flag_rounded, size: 12, color: Color(0xFF5B9B6B)),
          const SizedBox(width: 5),
          Expanded(
            child: Text(goal?.name ?? 'No active goal',
                style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
          ),
        ]),
        const SizedBox(height: 5),
        if (goal != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: goal.progressPercent,
              minHeight: 4,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5B9B6B)),
            ),
          ),
          const SizedBox(height: 3),
          Text('${(goal.progressPercent * 100).toInt()}% · ₱${goal.currentAmount.toInt()}/₱${goal.targetAmount.toInt()}',
              style: GoogleFonts.outfit(color: Colors.white38, fontSize: 10), overflow: TextOverflow.ellipsis),
        ] else
          Text('Set a goal in Buckets', style: GoogleFonts.outfit(color: Colors.white30, fontSize: 10)),
      ]),
    );
  }

  Widget _buildPaydayChip() {
    final bool paydayNow = BudgetEngine.isPaydayToday(widget.now, widget.paydayDay);
    final int daysLeft = widget.snapshot.daysUntilPayday;
    return GestureDetector(
      onTap: widget.onShowPaydayCheck,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: paydayNow ? const Color(0xFFE29D47).withOpacity(0.6) : Colors.white.withOpacity(0.1), width: 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.account_balance_wallet_outlined, size: 12, color: paydayNow ? const Color(0xFFE29D47) : Colors.white60),
            const SizedBox(width: 5),
            Text('Spendable', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 5),
          Text('₱${widget.currentBalance.toInt()}',
              style: GoogleFonts.outfit(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 1),
          Text(paydayNow ? 'Payday today · Tap to refill' : 'Payday in $daysLeft days',
              style: GoogleFonts.outfit(color: paydayNow || daysLeft <= 3 ? const Color(0xFFE29D47) : Colors.white38, fontSize: 10, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }

  Widget _buildRecentActivity() {
    final List<LoggedExpense> recent = widget.loggedExpenses.take(3).toList();
    return GestureDetector(
      onTap: () => setState(() => _activityExpanded = !_activityExpanded),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.07), width: 1),
        ),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Recent Activity', style: GoogleFonts.outfit(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w600)),
            Icon(_activityExpanded ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_up_rounded, color: Colors.white30, size: 18),
          ]),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text('Nothing logged yet. Tap + to log a spend.', style: GoogleFonts.outfit(color: Colors.white30, fontSize: 11)),
            ),
          if (recent.isNotEmpty && !_activityExpanded) ...[
            const SizedBox(height: 5),
            Row(children: [
              Expanded(child: Text(recent[0].title, style: GoogleFonts.outfit(color: Colors.white60, fontSize: 12), overflow: TextOverflow.ellipsis)),
              Text(recent[0].amount == 0 ? '₱0' : '-₱${recent[0].amount.toInt()}', style: GoogleFonts.outfit(color: recent[0].amount == 0 ? const Color(0xFF5B9B6B) : const Color(0xFFD96B43), fontSize: 12, fontWeight: FontWeight.bold)),
            ]),
          ],
          if (_activityExpanded)
            ...recent.map((e) => Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.title, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                    Text('${_accountLabel(e.sourceAccount)} · ${_shortDate(e.date)}', style: GoogleFonts.outfit(color: Colors.white30, fontSize: 10)),
                  ]),
                ),
                Text(e.amount == 0 ? '₱0' : '-₱${e.amount.toInt()}', style: GoogleFonts.outfit(color: e.amount == 0 ? const Color(0xFF5B9B6B) : const Color(0xFFD96B43), fontSize: 12, fontWeight: FontWeight.bold)),
              ]),
            )),
        ]),
      ),
    );
  }

  String _accountLabel(String sourceId) {
    if (sourceId == 'Spendable') return 'Spendable';
    for (final b in widget.buckets) {
      if (b.id == sourceId) return b.name;
    }
    return sourceId;
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Budget Settings', style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _settingTile('Monthly Income', '₱${widget.monthlyIncome.toInt()}', () {
                Navigator.pop(ctx);
                _showEditModal(context, 'Monthly Income', widget.monthlyIncome, widget.onUpdateIncome);
              }),
              const SizedBox(height: 8),
              _settingTile('Spendable Balance', '₱${widget.currentBalance.toInt()}', () {
                Navigator.pop(ctx);
                _showEditModal(context, 'Spendable Balance', widget.currentBalance, widget.onUpdateBalance);
              }),
              const SizedBox(height: 8),
              _settingTile('Payday Day of Month', 'Day ${widget.paydayDay}', () {
                Navigator.pop(ctx);
                _showEditModal(context, 'Payday Day (1-31)', widget.paydayDay.toDouble(), (v) => widget.onUpdatePayday(v.toInt().clamp(1, 31)));
              }),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                title: Text('Reserve Unpaid Bills', style: GoogleFonts.outfit(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text('Protects ₱${widget.snapshot.unpaidBillsTotal.toInt()} for unchecked bills', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 11)),
                value: widget.reserveUnpaidBills,
                activeColor: const Color(0xFF5B9B6B),
                onChanged: (val) {
                  widget.onToggleReserveBills(val);
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _confirmReset(context);
                },
                child: Text('Reset App Data', style: GoogleFonts.outfit(color: const Color(0xFFD96B43), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1F28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Start Fresh?', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text('This clears your saved balance, logs, and Budgy so you can run setup again.', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.outfit(color: Colors.white38))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD96B43)),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onResetApp();
            },
            child: Text('Reset', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _settingTile(String label, String value, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14)),
          Row(children: [
            Text(value, style: GoogleFonts.outfit(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
            if (onTap != null) ...[const SizedBox(width: 6), const Icon(Icons.edit_outlined, color: Colors.white38, size: 15)],
          ]),
        ]),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }

  String _shortDate(DateTime d) {
    final diff = DateTime.now().difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${diff}d ago';
  }
}

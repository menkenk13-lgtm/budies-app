import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';

class HomeScreenView extends StatefulWidget {
  final String budgyName;
  final String userName;
  final String budgyAsset;
  final double currentBalance;
  final double monthlyIncome;
  final double fixedExpenses;
  final MoneyBucket? activeGoalBucket;
  final double totalSavings;
  final int spentToday;
  final List<LoggedExpense> loggedExpenses;
  final DateTime now;
  final int dailyLimit;
  final int remaining;
  final int streakDays;
  final VoidCallback onShowPaydayCheck;
  final VoidCallback onShowStatsCalendar;
  final VoidCallback onShowChecklistBoard;
  final Function(double) onUpdateBalance;
  final Function(double) onUpdateIncome;

  const HomeScreenView({
    super.key,
    required this.budgyName,
    required this.userName,
    required this.budgyAsset,
    required this.currentBalance,
    required this.monthlyIncome,
    required this.fixedExpenses,
    required this.activeGoalBucket,
    required this.totalSavings,
    required this.spentToday,
    required this.loggedExpenses,
    required this.now,
    required this.dailyLimit,
    required this.remaining,
    required this.streakDays,
    required this.onShowPaydayCheck,
    required this.onShowStatsCalendar,
    required this.onShowChecklistBoard,
    required this.onUpdateBalance,
    required this.onUpdateIncome,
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
    _bobController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _bobAnimation = Tween<double>(begin: -6.0, end: 6.0).animate(
      CurvedAnimation(parent: _bobController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bobController.dispose();
    super.dispose();
  }

  String get _speechText {
    if (widget.remaining < 0) {
      return "We've gone over budget today... let's slow down 😬";
    }
    if (widget.spentToday == 0) {
      int hour = widget.now.hour;
      if (hour < 12) return "Good morning, ${widget.userName}! Ready to make it count?";
      if (hour < 17) return "Hey ${widget.userName}! How's the day going?";
      return "Evening, ${widget.userName}! Almost there 🌙";
    }
    if (widget.remaining > widget.dailyLimit * 0.6) {
      return "Looking good, ${widget.userName}! You're pacing well 🌟";
    }
    if (widget.remaining > 0) {
      return "Almost at the limit — stay mindful, ${widget.userName} 👀";
    }
    return "Right on track today!";
  }

  void _showEditModal(
      BuildContext context, String title, double currentValue, Function(double) onSave) {
    final ctrl = TextEditingController(text: currentValue.toInt().toString());
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1F28),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Update $title',
                style: GoogleFonts.outfit(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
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
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A6B53),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
              onPressed: () {
                onSave(double.tryParse(ctrl.text) ?? currentValue);
                Navigator.pop(context);
              },
              child: Text('Save',
                  style: GoogleFonts.outfit(
                      color: Colors.white, fontWeight: FontWeight.bold)),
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
          // Full-bleed room background
          Positioned.fill(
            child: Image.asset(
              'assets/onboarding_bg.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) =>
                  Container(color: const Color(0xFF1E2B22)),
            ),
          ),
          // Gradient overlay — light at top, darker at bottom for legibility
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.4, 1.0],
                  colors: [
                    Colors.black.withOpacity(0.10),
                    Colors.black.withOpacity(0.18),
                    Colors.black.withOpacity(0.75),
                  ],
                ),
              ),
            ),
          ),
          // UI content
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${widget.userName} 👋',
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    shadows: const [
                      Shadow(color: Colors.black54, blurRadius: 6)
                    ]),
              ),
              Text(
                _formatDate(widget.now),
                style: GoogleFonts.outfit(
                    color: Colors.white70,
                    fontSize: 12,
                    shadows: const [
                      Shadow(color: Colors.black45, blurRadius: 4)
                    ]),
              ),
            ],
          ),
          Row(
            children: [
              if (widget.streakDays > 0) ...[
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.orange.withOpacity(0.6), width: 1),
                  ),
                  child: Row(children: [
                    const Text('🔥', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Text('${widget.streakDays}',
                        style: GoogleFonts.outfit(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ]),
                ),
              ],
              _iconBtn(Icons.fact_check_outlined, widget.onShowChecklistBoard),
              const SizedBox(width: 6),
              _iconBtn(Icons.bar_chart_rounded, widget.onShowStatsCalendar),
              const SizedBox(width: 6),
              _iconBtn(
                  Icons.tune_rounded, () => _showSettingsSheet(context)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.38),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
        ),
        child: Icon(icon, color: Colors.white.withOpacity(0.88), size: 18),
      ),
    );
  }

  Widget _buildBudgyScene() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _bobAnimation,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, _bobAnimation.value),
              child: child,
            ),
            child: Image.asset(
              widget.budgyAsset,
              height: 190,
              fit: BoxFit.contain,
              errorBuilder: (c, e, s) => Image.asset(
                'assets/base-common.png',
                height: 190,
                fit: BoxFit.contain,
                errorBuilder: (c2, e2, s2) => const SizedBox(height: 190),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            constraints: const BoxConstraints(maxWidth: 280),
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.48),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: Colors.white.withOpacity(0.18), width: 1),
            ),
            child: Text(
              _speechText,
              style: GoogleFonts.outfit(
                  color: Colors.white.withOpacity(0.92),
                  fontSize: 13,
                  fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomPanel(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D0E14).withOpacity(0.90),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: Colors.white.withOpacity(0.07), width: 1),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 12),
          _buildSafeSpendPill(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildGoalChip()),
              const SizedBox(width: 8),
              Expanded(child: _buildPaydayChip()),
            ],
          ),
          const SizedBox(height: 10),
          _buildRecentActivity(),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildSafeSpendPill() {
    bool isOver = widget.remaining < 0;
    Color accent =
        isOver ? const Color(0xFFD96B43) : const Color(0xFF5B9B6B);
    double spentRatio = widget.dailyLimit > 0
        ? (widget.spentToday / widget.dailyLimit).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withOpacity(0.45), width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SAFE TO SPEND TODAY',
                  style: GoogleFonts.outfit(
                      color: Colors.white54,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2),
                ),
                const SizedBox(height: 4),
                Text(
                  '₱${widget.remaining.abs()}${isOver ? ' over' : ''}',
                  style: GoogleFonts.outfit(
                      color: isOver ? const Color(0xFFD96B43) : Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1),
                ),
                Text(
                  '₱${widget.spentToday} spent  ·  ₱${widget.dailyLimit} limit',
                  style: GoogleFonts.outfit(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: spentRatio,
                  strokeWidth: 5,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                ),
                Text(
                  '${(spentRatio * 100).toInt()}%',
                  style: GoogleFonts.outfit(
                      color: Colors.white60,
                      fontSize: 10,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalChip() {
    MoneyBucket? goal = widget.activeGoalBucket;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('🎯', style: TextStyle(fontSize: 11)),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                goal?.name ?? 'No goal set',
                style: GoogleFonts.outfit(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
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
                valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF5B9B6B)),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${(goal.progressPercent * 100).toInt()}%  ·  ₱${goal.currentAmount.toInt()} / ₱${goal.targetAmount.toInt()}',
              style: GoogleFonts.outfit(color: Colors.white38, fontSize: 10),
            ),
          ] else
            Text('Add one in Buckets',
                style: GoogleFonts.outfit(color: Colors.white30, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildPaydayChip() {
    int daysInMonth = DateTime(widget.now.year, widget.now.month + 1, 0).day;
    int daysLeft = daysInMonth - widget.now.day;

    return GestureDetector(
      onTap: widget.onShowPaydayCheck,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Text('💰', style: TextStyle(fontSize: 11)),
              const SizedBox(width: 5),
              Text('Payday',
                  style: GoogleFonts.outfit(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 5),
            Text(
              daysLeft == 0 ? 'Today! Tap to refill ↗' : 'in $daysLeft days',
              style: GoogleFonts.outfit(
                  color: daysLeft <= 3
                      ? const Color(0xFFE29D47)
                      : Colors.white38,
                  fontSize: 11,
                  fontWeight:
                      daysLeft <= 3 ? FontWeight.bold : FontWeight.normal),
            ),
            const SizedBox(height: 3),
            Text(
              '₱${widget.currentBalance.toInt()} balance',
              style: GoogleFonts.outfit(color: Colors.white30, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    List<LoggedExpense> recent = widget.loggedExpenses.take(3).toList();
    return GestureDetector(
      onTap: () => setState(() => _activityExpanded = !_activityExpanded),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: Colors.white.withOpacity(0.07), width: 1),
        ),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Recent Activity',
                  style: GoogleFonts.outfit(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              Icon(
                _activityExpanded
                    ? Icons.keyboard_arrow_down_rounded
                    : Icons.keyboard_arrow_up_rounded,
                color: Colors.white30,
                size: 18,
              ),
            ]),
            if (recent.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Nothing logged yet — tap + to log a spend',
                    style: GoogleFonts.outfit(
                        color: Colors.white30, fontSize: 11)),
              ),
            if (recent.isNotEmpty && !_activityExpanded) ...[
              const SizedBox(height: 6),
              Row(children: [
                Expanded(
                  child: Text(recent[0].title,
                      style:
                          GoogleFonts.outfit(color: Colors.white60, fontSize: 12),
                      overflow: TextOverflow.ellipsis),
                ),
                Text('-₱${recent[0].amount.toInt()}',
                    style: GoogleFonts.outfit(
                        color: const Color(0xFFD96B43),
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ]),
            ],
            if (_activityExpanded)
              ...recent.map((e) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(children: [
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.title,
                                  style: GoogleFonts.outfit(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis),
                              Text(_shortDate(e.date),
                                  style: GoogleFonts.outfit(
                                      color: Colors.white30, fontSize: 10)),
                            ]),
                      ),
                      Text('-₱${e.amount.toInt()}',
                          style: GoogleFonts.outfit(
                              color: const Color(0xFFD96B43),
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ]),
                  )),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Settings',
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _settingTile(
              'Monthly Income',
              '₱${widget.monthlyIncome.toInt()}',
              () => _showEditModal(context, 'Monthly Income',
                  widget.monthlyIncome, widget.onUpdateIncome),
            ),
            const SizedBox(height: 10),
            _settingTile(
              'Spendable Balance',
              '₱${widget.currentBalance.toInt()}',
              () => _showEditModal(context, 'Spendable Balance',
                  widget.currentBalance, widget.onUpdateBalance),
            ),
            const SizedBox(height: 10),
            _settingTile(
              'Fixed Expenses',
              '₱${widget.fixedExpenses.toInt()}/mo',
              null,
            ),
          ],
        ),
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
          Text(label,
              style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14)),
          Row(children: [
            Text(value,
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              const Icon(Icons.edit_outlined, color: Colors.white38, size: 15),
            ],
          ]),
        ]),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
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

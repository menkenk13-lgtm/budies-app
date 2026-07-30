import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../helpers.dart';

class HomeScreenView extends StatelessWidget {
  final String budgyName;
  final String userName;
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

  final Function(double) onUpdateBalance;
  final Function(double) onUpdateIncome;
  final VoidCallback onShowPaydayCheck;
  final VoidCallback onShowDaysAhead;
  final VoidCallback onShowStatsCalendar;
  final VoidCallback onShowChecklistBoard;
  final VoidCallback onOpenBucketsScreen;
  final Function(String, double, String, DateTime?) onLogSpend;
  final Function(double) onAddExtraIncome;

  const HomeScreenView({
    super.key,
    required this.budgyName,
    required this.userName,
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
    required this.onUpdateBalance,
    required this.onUpdateIncome,
    required this.onShowPaydayCheck,
    required this.onShowDaysAhead,
    required this.onShowStatsCalendar,
    required this.onShowChecklistBoard,
    required this.onOpenBucketsScreen,
    required this.onLogSpend,
    required this.onAddExtraIncome,
  });

  void _showEditBalanceModal(BuildContext context, String title, double currentValue, Function(double) onSave) {
    final TextEditingController ctrl = TextEditingController(text: currentValue.toInt().toString());
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFDF7),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Update $title', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                autofocus: true,
                style: GoogleFonts.outfit(fontSize: 16),
                decoration: InputDecoration(
                  prefixText: '₱ ',
                  filled: true,
                  fillColor: const Color(0xFFFAF5EB),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
                onPressed: () {
                  double val = double.tryParse(ctrl.text) ?? currentValue;
                  onSave(val);
                  Navigator.pop(context);
                },
                child: Text('Save Balance', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLogSpendModal(BuildContext context) {
    final TextEditingController titleCtrl = TextEditingController();
    final TextEditingController amountCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFDF7),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Log Quick Spend', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                style: GoogleFonts.outfit(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Expense description (e.g. Lunch)',
                  filled: true,
                  fillColor: const Color(0xFFFAF5EB),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                style: GoogleFonts.outfit(fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Amount spent',
                  prefixText: '₱ ',
                  filled: true,
                  fillColor: const Color(0xFFFAF5EB),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
                onPressed: () {
                  double val = double.tryParse(amountCtrl.text) ?? 0.0;
                  onLogSpend(titleCtrl.text, val, 'Spendable', DateTime.now());
                  Navigator.pop(context);
                },
                child: Text('Confirm Log', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showExtraIncomeModal(BuildContext context) {
    final TextEditingController amountCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFDF7),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Extra Income / Windfall', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                style: GoogleFonts.outfit(fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Amount received',
                  prefixText: '₱ ',
                  filled: true,
                  fillColor: const Color(0xFFFAF5EB),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
                onPressed: () {
                  double val = double.tryParse(amountCtrl.text) ?? 0.0;
                  onAddExtraIncome(val);
                  Navigator.pop(context);
                },
                child: Text('Add to Spendable Balance', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  String _calculateSpendingPaceText() {
    int dayOfMonth = now.day;
    int cumulativeLimit = dailyLimit * dayOfMonth;

    double mtdSpent = 0.0;
    for (var exp in loggedExpenses) {
      if (exp.date.year == now.year && exp.date.month == now.month) {
        mtdSpent += exp.amount;
      }
    }

    if (cumulativeLimit <= 0) return "Right on track";

    double diffPct = ((mtdSpent - cumulativeLimit) / cumulativeLimit) * 100.0;
    if (diffPct < -10) {
      int underPct = diffPct.abs().toInt();
      return "You're pacing $underPct% under budget — nice work";
    } else if (diffPct > 10) {
      int overPct = diffPct.toInt();
      return "You're spending $overPct% faster than planned this month";
    } else {
      return "Right on track";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: buildAssetImage('assets/onboarding bg.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.25)),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTopHeader(),
                  const SizedBox(height: 16),

                  _buildSalaryCheckBanner(),
                  const SizedBox(height: 16),

                  _buildBalancesCard(context),
                  const SizedBox(height: 20),

                  _buildDailySafeCard(context),
                  const SizedBox(height: 20),

                  _buildGoalProgressCard(context),
                  const SizedBox(height: 20),

                  _buildActionButtonsRow(context),
                  const SizedBox(height: 20),

                  _buildForecastSnapshotCard(),
                  const SizedBox(height: 20),

                  _buildRecentExpensesCard(context),
                  const SizedBox(height: 20),

                  _buildTaylorInsightCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF7).withOpacity(0.95),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
          ),
          child: Row(
            children: [
              buildAssetImage('assets/Taylor.png', width: 22, height: 22),
              const SizedBox(width: 8),
              Text('Taylor Guide', style: GoogleFonts.outfit(color: const Color(0xFF3E2723), fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
        ),
        Row(
          children: [
            GestureDetector(
              onTap: onShowChecklistBoard,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDF7).withOpacity(0.95),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF4A6B53), width: 1.5),
                ),
                child: const Icon(Icons.fact_check_outlined, color: Color(0xFF4A6B53), size: 18),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onShowStatsCalendar,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDF7).withOpacity(0.95),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF4A6B53), width: 1.5),
                ),
                child: const Icon(Icons.calendar_month_rounded, color: Color(0xFF4A6B53), size: 18),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onOpenBucketsScreen,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDF7).withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF4A6B53), width: 1.5),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined, size: 16, color: Color(0xFF4A6B53)),
                    const SizedBox(width: 4),
                    Text('Buckets', style: GoogleFonts.outfit(color: const Color(0xFF4A6B53), fontWeight: FontWeight.w700, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSalaryCheckBanner() {
    return GestureDetector(
      onTap: onShowPaydayCheck,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF4A6B53).withOpacity(0.92),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Payday Check / Salary Refill', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
            Text('Check Status', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFFFFF59D))),
          ],
        ),
      ),
    );
  }

  Widget _buildBalancesCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7).withOpacity(0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text('Spendable Balance: ₱${currentBalance.toInt()}',
                          style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w800, color: const Color(0xFF3E2723)),
                          overflow: TextOverflow.ellipsis),
                    ),
                    IconButton(
                      icon: const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF4A6B53)),
                      onPressed: () => showInfoExplainerDialog(context, 'Spendable Balance', 'Your available spending money right now. Used as a ceiling check to ensure safe spending.'),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF4A6B53)),
                onPressed: () => _showEditBalanceModal(context, 'Spendable Balance', currentBalance, onUpdateBalance),
              ),
            ],
          ),

          GestureDetector(
            onTap: onOpenBucketsScreen,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text('Total Savings: ₱${totalSavings.toInt()}',
                            style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53)),
                            overflow: TextOverflow.ellipsis),
                      ),
                      IconButton(
                        icon: const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF4A6B53)),
                        onPressed: () => showInfoExplainerDialog(context, 'Total Savings', 'Sum of all your Money Buckets. Tap to open the Money Buckets screen!'),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF4A6B53)),
              ],
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('Monthly Income: ₱${monthlyIncome.toInt()}', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
                  IconButton(
                    icon: const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF4A6B53)),
                    onPressed: () => showInfoExplainerDialog(context, 'Monthly Income', 'Your expected monthly pay.'),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF4A6B53)),
                onPressed: () => _showEditBalanceModal(context, 'Monthly Income', monthlyIncome, onUpdateIncome),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailySafeCard(BuildContext context) {
    bool isOverspent = remaining < 0;
    Color displayColor = isOverspent ? const Color(0xFFD96B43) : const Color(0xFF3E2723);
    String paceText = _calculateSpendingPaceText();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7).withOpacity(0.96),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: isOverspent ? const Color(0xFFD96B43) : const Color(0xFFE8DFD0), width: isOverspent ? 2.0 : 1.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('DAILY SAFE LIMIT', style: GoogleFonts.outfit(color: const Color(0xFF4A6B53), fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 1.5)),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF4A6B53)),
                    onPressed: () => showInfoExplainerDialog(
                      context,
                      'Daily Safe Limit Formula',
                      'Daily Safe Limit = (Monthly Income − Fixed Bills − Sum of Active Bucket Contributions) ÷ 30.\n\n'
                      'This single normalized rate applies everywhere automatically.',
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onShowDaysAhead,
                child: Row(
                  children: [
                    const Icon(Icons.visibility_outlined, size: 14, color: Color(0xFF4A6B53)),
                    const SizedBox(width: 4),
                    Text('View Ahead', style: GoogleFonts.outfit(color: const Color(0xFF4A6B53), fontWeight: FontWeight.bold, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('₱$remaining', style: GoogleFonts.outfit(color: displayColor, fontSize: 52, fontWeight: FontWeight.w800, letterSpacing: -1.0)),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5EB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE8DFD0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('₱$spentToday spent today', style: GoogleFonts.outfit(color: displayColor, fontSize: 11, fontWeight: FontWeight.bold)),
                Text('₱$remaining remaining', style: GoogleFonts.outfit(color: displayColor, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5EB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE8DFD0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.speed_rounded, size: 15, color: Color(0xFF4A6B53)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    paceText,
                    style: GoogleFonts.outfit(color: const Color(0xFF3E2723), fontSize: 11, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalProgressCard(BuildContext context) {
    if (activeGoalBucket == null) {
      return GestureDetector(
        onTap: onOpenBucketsScreen,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF7).withOpacity(0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Goal Progress: None Active', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFFB85328))),
              Text('Set Home Goal →', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
            ],
          ),
        ),
      );
    }

    var bucket = activeGoalBucket!;
    double target = bucket.targetAmount;
    double alloc = bucket.currentAmount;
    double progress = bucket.progressPercent;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7).withOpacity(0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('Goal Progress: ${bucket.name}', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFFB85328))),
                  IconButton(
                    icon: const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFFB85328)),
                    onPressed: () => showInfoExplainerDialog(context, 'Goal Progress', 'Active home goal progress.'),
                  ),
                ],
              ),
              Text('₱${alloc.toInt()} / ₱${target.toInt()}', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(value: progress, minHeight: 10, backgroundColor: const Color(0xFFFAF5EB), valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4A6B53))),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtonsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
              onPressed: () => _showLogSpendModal(context),
              icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
              label: Text('Log Spend', style: GoogleFonts.outfit(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE29D47), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
              onPressed: () => _showExtraIncomeModal(context),
              icon: const Icon(Icons.payments_outlined, color: Colors.white, size: 20),
              label: Text('Extra Income', style: GoogleFonts.outfit(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForecastSnapshotCard() {
    double proj30 = currentBalance + monthlyIncome - (dailyLimit * 30);
    if (proj30 < 0) proj30 = 0;
    double proj90 = currentBalance + (monthlyIncome * 3) - (dailyLimit * 90);
    if (proj90 < 0) proj90 = 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7).withOpacity(0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up_rounded, color: Color(0xFF4A6B53), size: 20),
              const SizedBox(width: 8),
              Text('Forecast Snapshot', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('In 30 days:', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF8D6E63))),
              Text('₱${proj30.toInt()}', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('In 90 days:', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF8D6E63))),
              Text('₱${proj90.toInt()}', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentExpensesCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7).withOpacity(0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Daily Log History', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
          const SizedBox(height: 10),
          if (loggedExpenses.isEmpty)
            Text('No expenses logged yet today.', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF8D6E63))),
          
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 180),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: loggedExpenses.length,
              itemBuilder: (context, index) {
                var item = loggedExpenses[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF3E2723))),
                  subtitle: Text('Deducted from ${item.sourceAccount}', style: GoogleFonts.outfit(fontSize: 10, color: const Color(0xFF8D6E63))),
                  trailing: Text('-₱${item.amount.toInt()}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFFD96B43), fontSize: 13)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaylorInsightCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7).withOpacity(0.96),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE29D47).withOpacity(0.5), width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFE29D47), size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Taylor\'s Tip: Single formula active. Daily Safe Limit is computed automatically from Monthly Income, Fixed Bills & Active Buckets.',
              style: GoogleFonts.outfit(color: const Color(0xFF3E2723), fontSize: 13, fontWeight: FontWeight.w500, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

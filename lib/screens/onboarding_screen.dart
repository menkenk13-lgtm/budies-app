import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../helpers.dart';
import '../main_navigation_shell.dart';

class OnboardingStoryScreen extends StatefulWidget {
  const OnboardingStoryScreen({super.key});

  @override
  State<OnboardingStoryScreen> createState() => _OnboardingStoryScreenState();
}

class _OnboardingStoryScreenState extends State<OnboardingStoryScreen>
    with SingleTickerProviderStateMixin {
  int _step = 0;
  bool _isHatchingSequence = false;
  int _hatchStage = 0; // 0: Base Egg, 1: Crack 1, 2: Near Reveal, 3: Hatched Reveal
  BudgySpecies? _rolledSpecies;

  late AnimationController _eggBobController;
  late Animation<double> _eggBobAnimation;

  final String _bgAsset = 'assets/onboarding bg.png';
  final String _taylorAsset = 'assets/Taylor.png';
  final String _eggBaseAsset = 'assets/Egg-Base.png';
  final String _eggCrack1Asset = 'assets/egg-crack1.png';
  final String _eggCrack2Asset = 'assets/egg-crack-near-reveal.png';

  final TextEditingController _budgyNameCtrl = TextEditingController(text: 'Budgy');
  final TextEditingController _userNameCtrl = TextEditingController(text: 'Alex');
  final TextEditingController _balanceCtrl = TextEditingController(text: '18000');
  final TextEditingController _incomeCtrl = TextEditingController(text: '27200');
  final TextEditingController _goalNameCtrl = TextEditingController(text: 'Travel Goal');
  final TextEditingController _goalContribCtrl = TextEditingController(text: '3000');

  String _selectedCategoryChip = 'Travel';
  final List<String> _categoryChips = [
    'Travel',
    'Emergency Buffer',
    'Gadget',
    'School',
    'Debt Payoff',
    'Just pacing my money, no goal'
  ];

  final List<ExpenseRowItem> _expenseRows = [
    ExpenseRowItem(label: 'Rent', amount: '8500'),
    ExpenseRowItem(label: 'Internet', amount: '1500'),
  ];

  @override
  void initState() {
    super.initState();
    _eggBobController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _eggBobAnimation = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _eggBobController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _eggBobController.dispose();
    _budgyNameCtrl.dispose();
    _userNameCtrl.dispose();
    _balanceCtrl.dispose();
    _incomeCtrl.dispose();
    _goalNameCtrl.dispose();
    _goalContribCtrl.dispose();
    for (var r in _expenseRows) {
      r.dispose();
    }
    super.dispose();
  }

  double get _calculatedFixedExpensesTotal {
    double sum = 0.0;
    for (var r in _expenseRows) {
      sum += double.tryParse(r.amountController.text) ?? 0.0;
    }
    return sum;
  }

  void _startCinematicHatchSequence() {
    setState(() {
      _rolledSpecies = rollRandomBudgySpecies();
      _isHatchingSequence = true;
      _hatchStage = 0; // Egg-Base.png
    });

    Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _hatchStage = 1); // egg-crack1.png
    });

    Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _hatchStage = 2); // egg-crack-near-reveal.png
    });

    Timer(const Duration(milliseconds: 2700), () {
      if (mounted) setState(() => _hatchStage = 3); // Rolled Species Reveal
    });

    Timer(const Duration(milliseconds: 4800), () {
      if (mounted) _finishOnboarding();
    });
  }

  void _finishOnboarding() {
    double income = double.tryParse(_incomeCtrl.text) ?? 27200.0;
    double fixed = _calculatedFixedExpensesTotal;
    double balance = double.tryParse(_balanceCtrl.text) ?? 18000.0;
    double goalContrib = double.tryParse(_goalContribCtrl.text) ?? 3000.0;
    String goalName = _selectedCategoryChip == 'Just pacing my money, no goal'
        ? 'General Savings'
        : (_goalNameCtrl.text.isEmpty ? _selectedCategoryChip : _goalNameCtrl.text);

    String companionName = _budgyNameCtrl.text.isEmpty ? 'Budgy' : _budgyNameCtrl.text;
    if (_rolledSpecies != null) {
      companionName = '${_rolledSpecies!.name} (${_budgyNameCtrl.text})';
    }

    List<MoneyBucket> initialBuckets = [];
    if (_selectedCategoryChip != 'Just pacing my money, no goal') {
      initialBuckets.add(MoneyBucket(
        id: '1',
        name: goalName,
        targetAmount: goalContrib,
        currentAmount: 0.0,
        isActiveGoal: true,
        bucketType: _selectedCategoryChip == 'Emergency Buffer' ? BucketType.emergencyBuffer : BucketType.general,
      ));
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => BudgiesMainNavigationShell(
          budgyName: companionName,
          hatchedAsset: _rolledSpecies?.assetPath ?? 'assets/hatched budgy.png',
          userName: _userNameCtrl.text.isEmpty ? 'Alex' : _userNameCtrl.text,
          currentBalance: balance,
          piggyBankAmount: 0.0,
          monthlyIncome: income,
          fixedExpenses: fixed,
          goalName: goalName,
          monthlyGoalContribution: goalContrib,
          initialBuckets: initialBuckets,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          if (_step == 0) {
            setState(() => _step = 1);
          }
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: buildAssetImage(_bgAsset, fit: BoxFit.cover),
            ),

            Positioned(
              left: 30,
              bottom: MediaQuery.of(context).size.height * 0.28,
              child: AnimatedBuilder(
                animation: _eggBobAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _eggBobAnimation.value),
                    child: SizedBox(
                      width: 80,
                      height: 100,
                      child: buildAssetImage(_eggBaseAsset, fit: BoxFit.contain),
                    ),
                  );
                },
              ),
            ),

            Positioned(
              right: 10,
              bottom: 20,
              child: SizedBox(
                height: 250,
                child: buildAssetImage(_taylorAsset, fit: BoxFit.contain),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  children: [
                    _buildTaylorSpeechBubble(),
                    const Spacer(),

                    if (_step == 1) _buildStep1BudgyNameForm(),
                    if (_step == 2) _buildStep2IncomeAndBillsForm(),
                    if (_step == 3) _buildStep3GoalBucketsForm(),

                    const SizedBox(height: 12),
                    if (_step == 0) _buildTapToContinueFooter(),
                    if (_step > 0) _buildStepNavigationButtons(),
                  ],
                ),
              ),
            ),

            if (_isHatchingSequence) _buildHatchSequenceOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildTaylorSpeechBubble() {
    String title = "Hi! I'm Taylor.";
    String body = "I'll be your little guide around here!";

    if (_step == 1) {
      title = "Let's name your pet!";
      body = "What should we call your Budgy companion?";
    } else if (_step == 2) {
      title = "Income & Bills Setup";
      body = "Enter your monthly pay and recurring fixed expenses.";
    } else if (_step == 3) {
      title = "Starting Cash & Goal";
      body = "Pick a savings goal category and enter your starting balance!";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7).withOpacity(0.96),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              color: const Color(0xFFB85328),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: GoogleFonts.outfit(
              color: const Color(0xFF3E2723),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTapToContinueFooter() {
    return Column(
      children: [
        Text(
          'TAP ANYWHERE TO CONTINUE',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            letterSpacing: 1.2,
            shadows: [const Shadow(color: Colors.black54, blurRadius: 4)],
          ),
        ),
        const SizedBox(height: 4),
        const Icon(Icons.touch_app_rounded, color: Colors.white, size: 22),
      ],
    );
  }

  Widget _buildStep1BudgyNameForm() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.75,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF7).withOpacity(0.94),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _budgyNameCtrl,
              decoration: InputDecoration(
                labelText: 'Budgy Companion Name',
                filled: true,
                fillColor: const Color(0xFFFAF5EB),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _userNameCtrl,
              decoration: InputDecoration(
                labelText: 'Your Name',
                filled: true,
                fillColor: const Color(0xFFFAF5EB),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2IncomeAndBillsForm() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.78,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF7).withOpacity(0.94),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _incomeCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Monthly Income',
                prefixText: '₱ ',
                filled: true,
                fillColor: const Color(0xFFFAF5EB),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 8),

            Text('Fixed Monthly Bills:', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF3E2723))),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 100),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _expenseRows.length,
                itemBuilder: (context, idx) {
                  var row = _expenseRows[idx];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: row.labelController,
                            decoration: InputDecoration(hintText: 'Bill Name', isDense: true, filled: true, fillColor: const Color(0xFFFAF5EB), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: row.amountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(hintText: 'Amount', prefixText: '₱ ', isDense: true, filled: true, fillColor: const Color(0xFFFAF5EB), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _expenseRows.add(ExpenseRowItem());
                    });
                  },
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 14, color: Color(0xFF4A6B53)),
                  label: Text('Add Bill', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
                ),
                Text('Total: ₱${_calculatedFixedExpensesTotal.toInt()}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFFB85328))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3GoalBucketsForm() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.78,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF7).withOpacity(0.94),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _balanceCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Starting Spendable Balance',
                prefixText: '₱ ',
                filled: true,
                fillColor: const Color(0xFFFAF5EB),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 8),

            Text('Goal Category:', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF3E2723))),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: _categoryChips.map((chip) {
                bool isSel = _selectedCategoryChip == chip;
                return ChoiceChip(
                  label: Text(chip, style: GoogleFonts.outfit(fontSize: 10, color: isSel ? Colors.white : const Color(0xFF3E2723), fontWeight: FontWeight.bold)),
                  selected: isSel,
                  selectedColor: const Color(0xFF4A6B53),
                  backgroundColor: const Color(0xFFFAF5EB),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedCategoryChip = chip;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),

            if (_selectedCategoryChip != 'Just pacing my money, no goal') ...[
              TextField(
                controller: _goalNameCtrl,
                decoration: InputDecoration(
                  labelText: 'Goal Bucket Name',
                  filled: true,
                  fillColor: const Color(0xFFFAF5EB),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _goalContribCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Target Monthly Contribution',
                  prefixText: '₱ ',
                  filled: true,
                  fillColor: const Color(0xFFFAF5EB),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStepNavigationButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white, width: 1.5),
              backgroundColor: Colors.black.withOpacity(0.3),
            ),
            onPressed: () => setState(() => _step--),
            child: Text('Back', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
            onPressed: () {
              if (_step < 3) {
                setState(() => _step++);
              } else {
                _startCinematicHatchSequence();
              }
            },
            child: Text(
              _step < 3 ? 'Next' : 'Hatch Budgy & Start',
              style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHatchSequenceOverlay() {
    String currentAsset = _eggBaseAsset;
    String statusText = 'Warming Up Egg...';

    if (_hatchStage == 1) {
      currentAsset = _eggCrack1Asset;
      statusText = 'Cracks are appearing!';
    } else if (_hatchStage == 2) {
      currentAsset = _eggCrack2Asset;
      statusText = 'Almost hatched!';
    } else if (_hatchStage == 3 && _rolledSpecies != null) {
      currentAsset = _rolledSpecies!.assetPath;
      statusText = 'Hatched: ${_rolledSpecies!.name}!';
    }

    return Positioned.fill(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        color: Colors.black.withOpacity(_hatchStage == 3 ? 0.95 : 0.85),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_hatchStage == 3 && _rolledSpecies != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: _rolledSpecies!.rarityColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _rolledSpecies!.rarityColor, width: 2),
                  ),
                  child: Text(
                    _rolledSpecies!.rarity,
                    style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),

              SizedBox(
                height: 200,
                width: 200,
                child: buildAssetImage(currentAsset, fit: BoxFit.contain),
              ),
              const SizedBox(height: 24),
              Text(
                statusText,
                style: GoogleFonts.outfit(
                  color: const Color(0xFFFFFDF7),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../engine/budget_engine.dart';
import '../services/storage_service.dart';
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
  int _hatchStage = 0;
  BudgySpecies? _rolledSpecies;
  int _paydayDay = 30;

  late AnimationController _eggBobController;
  late Animation<double> _eggBobAnimation;

  static const String _bgAsset = 'assets/onboarding_bg.jpeg';
  static const String _taylorAsset = 'assets/Taylor.png';
  static const String _eggBaseAsset = 'assets/Egg-Base.png';
  static const String _eggCrack1Asset = 'assets/egg-crack1.png';
  static const String _eggCrack2Asset = 'assets/egg_crack_near_reveal.png';

  final TextEditingController _budgyNameCtrl = TextEditingController(text: 'Budgy');
  final TextEditingController _userNameCtrl = TextEditingController(text: 'Alex');
  final TextEditingController _balanceCtrl = TextEditingController(text: '18000');
  final TextEditingController _incomeCtrl = TextEditingController(text: '27200');
  final TextEditingController _goalNameCtrl = TextEditingController(text: 'Travel Goal');
  final TextEditingController _goalContribCtrl = TextEditingController(text: '3000');

  String _selectedCategoryChip = 'Travel';
  final List<String> _categoryChips = const [
    'Travel',
    'Emergency Buffer',
    'Gadget',
    'School',
    'Debt Payoff',
    'Just pacing my money, no goal',
  ];

  final List<ExpenseRowItem> _expenseRows = [
    ExpenseRowItem(label: 'Rent', amount: '8500'),
    ExpenseRowItem(label: 'Internet', amount: '1500'),
  ];

  @override
  void initState() {
    super.initState();
    _eggBobController = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _eggBobAnimation = Tween<double>(begin: -4.0, end: 4.0)
        .animate(CurvedAnimation(parent: _eggBobController, curve: Curves.easeInOut));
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
    for (final r in _expenseRows) {
      r.dispose();
    }
    super.dispose();
  }

  double get _calculatedFixedExpensesTotal {
    double sum = 0.0;
    for (final r in _expenseRows) {
      sum += double.tryParse(r.amountController.text.trim()) ?? 0.0;
    }
    return sum;
  }

  void _startCinematicHatchSequence() {
    setState(() {
      _rolledSpecies = BudgetEngine.rollRandomBudgySpecies();
      _isHatchingSequence = true;
      _hatchStage = 0;
    });
    Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _hatchStage = 1);
    });
    Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _hatchStage = 2);
    });
    Timer(const Duration(milliseconds: 2700), () {
      if (mounted) setState(() => _hatchStage = 3);
    });
    Timer(const Duration(milliseconds: 4500), () {
      if (mounted) _finishOnboarding();
    });
  }

  Future<void> _finishOnboarding() async {
    final double income = double.tryParse(_incomeCtrl.text.trim()) ?? 27200.0;
    final double fixed = _calculatedFixedExpensesTotal;
    final double balance = double.tryParse(_balanceCtrl.text.trim()) ?? 18000.0;
    final double goalContrib = double.tryParse(_goalContribCtrl.text.trim()) ?? 3000.0;
    final String goalName = _selectedCategoryChip == 'Just pacing my money, no goal'
        ? 'General Savings'
        : (_goalNameCtrl.text.trim().isEmpty ? _selectedCategoryChip : _goalNameCtrl.text.trim());

    final BudgySpecies species = _rolledSpecies ?? BudgetEngine.rollRandomBudgySpecies();
    final String petNick = _budgyNameCtrl.text.trim().isEmpty ? 'Budgy' : _budgyNameCtrl.text.trim();
    final String companionName = '${species.name} ($petNick)';

    final List<MoneyBucket> initialBuckets = [];
    if (_selectedCategoryChip != 'Just pacing my money, no goal') {
      initialBuckets.add(MoneyBucket(
        id: '1',
        name: goalName,
        targetAmount: goalContrib > 0 ? goalContrib : 3000.0,
        currentAmount: 0.0,
        isActiveGoal: true,
        bucketType: _selectedCategoryChip == 'Emergency Buffer'
            ? BucketType.emergencyBuffer
            : BucketType.general,
      ));
    }

    final List<ChecklistItem> billItems = [];
    for (int i = 0; i < _expenseRows.length; i++) {
      final String title = _expenseRows[i].labelController.text.trim();
      final double amt = double.tryParse(_expenseRows[i].amountController.text.trim()) ?? 0.0;
      if (title.isNotEmpty || amt > 0) {
        billItems.add(ChecklistItem(
          id: 'bill_${DateTime.now().millisecondsSinceEpoch}_$i',
          title: title.isEmpty ? 'Monthly Bill' : title,
          targetAmount: amt,
        ));
      }
    }

    final state = AppStateData(
      hasCompletedOnboarding: true,
      userName: _userNameCtrl.text.trim().isEmpty ? 'Alex' : _userNameCtrl.text.trim(),
      budgyName: companionName,
      hatchedAsset: species.assetPath,
      isRareBudgy: species.isRare,
      budgyRarity: species.rarity,
      budgyRarityColorValue: species.rarityColor.value,
      currentBalance: balance,
      monthlyIncome: income,
      fixedExpensesFallback: fixed,
      paydayDay: _paydayDay,
      reserveUnpaidBills: true,
      buckets: initialBuckets,
      checklistGroups: [ChecklistGroup(id: 'bills', name: 'Bills', items: billItems)],
    );

    await StorageService.saveState(state);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => BudgiesMainNavigationShell(initialState: state)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          if (_step == 0) setState(() => _step = 1);
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(_bgAsset, fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(color: const Color(0xFF1E2B22))),
            ),
            Positioned(
              left: 30,
              bottom: MediaQuery.of(context).size.height * 0.28,
              child: AnimatedBuilder(
                animation: _eggBobAnimation,
                builder: (context, child) => Transform.translate(offset: Offset(0, _eggBobAnimation.value), child: child),
                child: SizedBox(
                  width: 80,
                  height: 100,
                  child: Image.asset(_eggBaseAsset, fit: BoxFit.contain, errorBuilder: (c, e, s) => const SizedBox()),
                ),
              ),
            ),
            Positioned(
              right: 10,
              bottom: 20,
              child: SizedBox(
                height: 240,
                child: Image.asset(_taylorAsset, fit: BoxFit.contain, errorBuilder: (c, e, s) => const SizedBox()),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  children: [
                    _buildSpeechBubble(),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_step == 1) _buildStep1(),
                              if (_step == 2) _buildStep2(),
                              if (_step == 3) _buildStep3(),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_step == 0) _buildTapFooter(),
                    if (_step > 0) _buildNavButtons(),
                  ],
                ),
              ),
            ),
            if (_isHatchingSequence) _buildHatchOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeechBubble() {
    String title = "Hi! I'm Taylor.";
    String body = "I'll be your calm guide around here.";
    if (_step == 1) {
      title = "Let's name your Budgy";
      body = "Give your companion a name and tell me yours.";
    } else if (_step == 2) {
      title = "Income, Payday & Bills";
      body = "This sets up your daily safe limit and bills checklist.";
    } else if (_step == 3) {
      title = "Spendable Cash & Goal";
      body = "Enter what you currently have to spend until payday.";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7).withOpacity(0.96),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: GoogleFonts.outfit(color: const Color(0xFFB85328), fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(body, style: GoogleFonts.outfit(color: const Color(0xFF3E2723), fontSize: 12, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildTapFooter() {
    return Column(children: [
      Text('TAP ANYWHERE TO CONTINUE',
          style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2, shadows: const [Shadow(color: Colors.black54, blurRadius: 4)])),
      const SizedBox(height: 4),
      const Icon(Icons.touch_app_rounded, color: Colors.white, size: 22),
    ]);
  }

  Widget _buildStep1() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.78,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF7).withOpacity(0.95),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field(_budgyNameCtrl, 'Budgy Companion Name'),
            const SizedBox(height: 10),
            _field(_userNameCtrl, 'Your Name'),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.82,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF7).withOpacity(0.95),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _field(_incomeCtrl, 'Monthly Income', keyboardType: TextInputType.number, prefix: 'PHP '),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Payday Day:', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF3E2723))),
                Row(children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.remove_circle_outline_rounded, size: 18, color: Color(0xFF4A6B53)),
                    onPressed: () => setState(() => _paydayDay = (_paydayDay - 1).clamp(1, 31)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('Day $_paydayDay', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFB85328))),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: Color(0xFF4A6B53)),
                    onPressed: () => setState(() => _paydayDay = (_paydayDay + 1).clamp(1, 31)),
                  ),
                ]),
              ],
            ),
            const SizedBox(height: 8),
            Text('Fixed Monthly Bills:', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF3E2723))),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 110),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _expenseRows.length,
                itemBuilder: (context, idx) {
                  final row = _expenseRows[idx];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: row.labelController,
                          style: const TextStyle(fontSize: 12),
                          decoration: InputDecoration(hintText: 'Bill', isDense: true, filled: true, fillColor: const Color(0xFFFAF5EB), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: row.amountController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(fontSize: 12),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(hintText: '0', isDense: true, filled: true, fillColor: const Color(0xFFFAF5EB), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                      ),
                      if (_expenseRows.length > 1)
                        IconButton(
                          padding: const EdgeInsets.only(left: 4),
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.close_rounded, size: 16, color: Color(0xFFD96B43)),
                          onPressed: () => setState(() => _expenseRows.removeAt(idx).dispose()),
                        ),
                    ]),
                  );
                },
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              TextButton.icon(
                onPressed: () => setState(() => _expenseRows.add(ExpenseRowItem())),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 14, color: Color(0xFF4A6B53)),
                label: Text('Add Bill', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
              ),
              Text('Total: PHP ${_calculatedFixedExpensesTotal.toInt()}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFFB85328))),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.82,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF7).withOpacity(0.95),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10)],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _field(_balanceCtrl, 'Current Spendable Cash', keyboardType: TextInputType.number, prefix: 'PHP '),
              const SizedBox(height: 8),
              Text('Goal Focus:', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF3E2723))),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: _categoryChips.map((chip) {
                  final bool isSel = _selectedCategoryChip == chip;
                  return ChoiceChip(
                    label: Text(chip, style: GoogleFonts.outfit(fontSize: 10, color: isSel ? Colors.white : const Color(0xFF3E2723), fontWeight: FontWeight.bold)),
                    selected: isSel,
                    selectedColor: const Color(0xFF4A6B53),
                    backgroundColor: const Color(0xFFFAF5EB),
                    onSelected: (sel) {
                      if (sel) setState(() => _selectedCategoryChip = chip);
                    },
                  );
                }).toList(),
              ),
              if (_selectedCategoryChip != 'Just pacing my money, no goal') ...[
                const SizedBox(height: 8),
                _field(_goalNameCtrl, 'Goal Bucket Name'),
                const SizedBox(height: 6),
                _field(_goalContribCtrl, 'Target Amount', keyboardType: TextInputType.number, prefix: 'PHP '),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, {TextInputType? keyboardType, String? prefix}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFFAF5EB),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _buildNavButtons() {
    return Row(children: [
      Expanded(
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white, width: 1.5), backgroundColor: Colors.black.withOpacity(0.3)),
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
          child: Text(_step < 3 ? 'Next' : 'Hatch Budgy & Start', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    ]);
  }

  Widget _buildHatchOverlay() {
    String currentAsset = _eggBaseAsset;
    String statusText = 'Warming up egg...';
    if (_hatchStage == 1) {
      currentAsset = _eggCrack1Asset;
      statusText = 'Cracks are appearing...';
    } else if (_hatchStage == 2) {
      currentAsset = _eggCrack2Asset;
      statusText = 'Almost hatched...';
    } else if (_hatchStage == 3 && _rolledSpecies != null) {
      currentAsset = _rolledSpecies!.assetPath;
      statusText = 'Hatched: ${_rolledSpecies!.name}';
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
                  child: Text(_rolledSpecies!.rarity, style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              SizedBox(
                height: 200,
                width: 200,
                child: Image.asset(currentAsset, fit: BoxFit.contain, errorBuilder: (c, e, s) => const SizedBox()),
              ),
              const SizedBox(height: 24),
              Text(statusText, style: GoogleFonts.outfit(color: const Color(0xFFFFFDF7), fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

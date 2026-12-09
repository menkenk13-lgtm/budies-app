import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../engine/budget_engine.dart';

class JourneyScreenView extends StatefulWidget {
  final double currentBalance;
  final double monthlyIncome;
  final double monthlyBills;
  final DailyBudgetSnapshot snapshot;
  final DateTime now;
  final List<SimulatedSpendItem> activeSimulations;
  final VoidCallback onClearSimulations;
  final Function(int, int, double, String) onAddSimulation;
  final Function(String) onRemoveSimulation;

  const JourneyScreenView({
    super.key,
    required this.currentBalance,
    required this.monthlyIncome,
    required this.monthlyBills,
    required this.snapshot,
    required this.now,
    required this.activeSimulations,
    required this.onClearSimulations,
    required this.onAddSimulation,
    required this.onRemoveSimulation,
  });

  @override
  State<JourneyScreenView> createState() => _JourneyScreenViewState();
}

class _JourneyScreenViewState extends State<JourneyScreenView> {
  int _selectedMonthOffset = 0;
  int? _customDailySpend;

  int get _baselineDailySpend => max(
        0,
        ((widget.monthlyIncome - widget.monthlyBills) / 30.0).round(),
      );

  int get _assumedDailySpend => _customDailySpend ?? _baselineDailySpend;

  double get _proj30 => BudgetEngine.forecastBalance(
        currentSpendable: widget.currentBalance,
        monthlyIncome: widget.monthlyIncome,
        monthlyBills: widget.monthlyBills,
        assumedDailySpend: _assumedDailySpend,
        monthsAhead: 1,
        simulations: widget.activeSimulations,
      );

  double get _proj90 => BudgetEngine.forecastBalance(
        currentSpendable: widget.currentBalance,
        monthlyIncome: widget.monthlyIncome,
        monthlyBills: widget.monthlyBills,
        assumedDailySpend: _assumedDailySpend,
        monthsAhead: 3,
        simulations: widget.activeSimulations,
      );

  double get _simImpactForOffset => widget.activeSimulations
      .where((s) => s.monthOffset <= _selectedMonthOffset)
      .fold(0.0, (sum, s) => sum + s.amount);

  int get _simulatedDailyLimit => BudgetEngine.simulateDailyLimitWithPlannedSpend(
        snapshot: widget.snapshot,
        plannedSpendTotal: widget.activeSimulations
            .where((s) => s.monthOffset == 0)
            .fold(0.0, (sum, s) => sum + s.amount),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14151C),
      body: SafeArea(
        child: Column(children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 4),
                  _buildForecastCard(),
                  const SizedBox(height: 16),
                  _buildSimulatorCard(context),
                  const SizedBox(height: 16),
                  if (widget.activeSimulations.isNotEmpty) _buildPlannedList(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Simulate', overflow: TextOverflow.ellipsis, style: GoogleFonts.outfit(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          Text('Forecast & what-if planning', overflow: TextOverflow.ellipsis, style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF5B9B6B).withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF5B9B6B).withOpacity(0.3)),
          ),
          child: Text('₱${widget.currentBalance.toInt()} Spendable',
              style: GoogleFonts.outfit(color: const Color(0xFF5B9B6B), fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }

  Widget _buildForecastCard() {
    final double maxSlider = max(1500.0, max(_baselineDailySpend * 2.0, widget.snapshot.dailySafeLimit * 2.0));
    final double sliderVal = _assumedDailySpend.toDouble().clamp(0.0, maxSlider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            const Icon(Icons.trending_up_rounded, color: Color(0xFF5B9B6B), size: 20),
            const SizedBox(width: 8),
            Text('Balance Forecast', style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ]),
          if (_customDailySpend != null)
            GestureDetector(
              onTap: () => setState(() => _customDailySpend = null),
              child: Text('Reset', style: GoogleFonts.outfit(color: const Color(0xFF5B9B6B), fontSize: 11, fontWeight: FontWeight.bold)),
            ),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _forecastBox('In 1 Month', _proj30, const Color(0xFF5B9B6B))),
          const SizedBox(width: 10),
          Expanded(child: _forecastBox('In 3 Months', _proj90, const Color(0xFF4A6B53))),
        ]),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Assumed daily spend', style: GoogleFonts.outfit(color: Colors.white54, fontSize: 12)),
          Text('₱$_assumedDailySpend/day', style: GoogleFonts.outfit(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
        ]),
        Slider(
          value: sliderVal,
          min: 0,
          max: maxSlider,
          divisions: 30,
          activeColor: const Color(0xFF5B9B6B),
          inactiveColor: Colors.white12,
          onChanged: (v) => setState(() => _customDailySpend = v.round()),
        ),
        Text(
          'Net after ₱${widget.monthlyIncome.toInt()}/mo pay & ₱${widget.monthlyBills.toInt()}/mo bills',
          style: GoogleFonts.outfit(color: Colors.white38, fontSize: 11),
        ),
      ]),
    );
  }

  Widget _forecastBox(String label, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: GoogleFonts.outfit(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('₱${amount.toInt()}', style: GoogleFonts.outfit(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        Text('projected', style: GoogleFonts.outfit(color: color, fontSize: 10)),
      ]),
    );
  }

  Widget _buildSimulatorCard(BuildContext context) {
    final int currentDaily = widget.snapshot.dailySafeLimit;
    final int simDaily = _simulatedDailyLimit;
    final int dailyDelta = currentDaily - simDaily;
    final double monthForecast = BudgetEngine.forecastBalance(
      currentSpendable: widget.currentBalance,
      monthlyIncome: widget.monthlyIncome,
      monthlyBills: widget.monthlyBills,
      assumedDailySpend: _assumedDailySpend,
      monthsAhead: _selectedMonthOffset + 1,
      simulations: widget.activeSimulations,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.science_outlined, color: Color(0xFFE29D47), size: 20),
          const SizedBox(width: 8),
          Text('What If?', style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const Spacer(),
          Text('Test planned spends', style: GoogleFonts.outfit(color: Colors.white30, fontSize: 11)),
        ]),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(3, (i) => GestureDetector(
              onTap: () => setState(() => _selectedMonthOffset = i),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: _selectedMonthOffset == i ? const Color(0xFFE29D47) : Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(i == 0 ? 'This cycle' : i == 1 ? 'Next month' : 'Month +2',
                    style: GoogleFonts.outfit(color: _selectedMonthOffset == i ? Colors.white : Colors.white54, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            )),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE29D47).withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE29D47).withOpacity(0.25)),
          ),
          child: Column(children: [
            if (_selectedMonthOffset == 0) ...[
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Simulated Daily Limit', style: GoogleFonts.outfit(color: Colors.white54, fontSize: 12)),
                Text('₱$simDaily/day', style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
              if (dailyDelta > 0) ...[
                const SizedBox(height: 4),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Daily pace change', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 11)),
                  Text('-₱$dailyDelta/day (from ₱$currentDaily)', style: GoogleFonts.outfit(color: const Color(0xFFD96B43), fontSize: 11, fontWeight: FontWeight.bold)),
                ]),
              ],
            ] else ...[
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Projected balance', style: GoogleFonts.outfit(color: Colors.white54, fontSize: 12)),
                Text('₱${monthForecast.toInt()}', style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
            ],
            if (_simImpactForOffset > 0) ...[
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Planned spends total', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 11)),
                Text('-₱${_simImpactForOffset.toInt()}', style: GoogleFonts.outfit(color: const Color(0xFFD96B43), fontSize: 11, fontWeight: FontWeight.bold)),
              ]),
            ],
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE29D47), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () => _showAddSimulationSheet(context),
              icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
              label: Text('Add Planned Spend', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ),
          if (widget.activeSimulations.isNotEmpty) ...[
            const SizedBox(width: 10),
            TextButton(onPressed: widget.onClearSimulations, child: Text('Clear', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12))),
          ],
        ]),
      ]),
    );
  }

  Widget _buildPlannedList() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF1A1B24), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white.withOpacity(0.08))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Simulated Spends', style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          Text('${widget.activeSimulations.length} items', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12)),
        ]),
        const SizedBox(height: 12),
        ...widget.activeSimulations.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: const Color(0xFFE29D47).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.event_rounded, color: Color(0xFFE29D47), size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.note, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                Text(s.monthOffset == 0 ? 'This cycle' : '+${s.monthOffset} month', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 11)),
              ]),
            ),
            Text('-₱${s.amount.toInt()}', style: GoogleFonts.outfit(color: const Color(0xFFD96B43), fontSize: 13, fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white30, size: 16),
              onPressed: () => widget.onRemoveSimulation(s.id),
            ),
          ]),
        )),
      ]),
    );
  }

  void _showAddSimulationSheet(BuildContext context) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add Planned Expense', style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: GoogleFonts.outfit(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(labelText: 'Amount', labelStyle: GoogleFonts.outfit(color: Colors.white54), prefixText: '₱ ', prefixStyle: GoogleFonts.outfit(color: Colors.white70), filled: true, fillColor: Colors.white.withOpacity(0.08), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              style: GoogleFonts.outfit(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(labelText: 'What is it?', labelStyle: GoogleFonts.outfit(color: Colors.white54), hintText: 'e.g. Gift, Phone repair', hintStyle: GoogleFonts.outfit(color: Colors.white30), filled: true, fillColor: Colors.white.withOpacity(0.08), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE29D47), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () {
                final double amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (amount > 0) {
                  widget.onAddSimulation(widget.now.day, _selectedMonthOffset, amount, noteCtrl.text.trim().isEmpty ? 'Planned Spend' : noteCtrl.text.trim());
                  Navigator.pop(context);
                }
              },
              child: Text('Simulate Impact', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ],
        ),
      ),
    );
  }
}

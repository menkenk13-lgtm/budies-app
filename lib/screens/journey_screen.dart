import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';

class JourneyScreenView extends StatefulWidget {
  final double currentBalance;
  final double monthlyIncome;
  final int dailyLimit;
  final DateTime now;
  final List<SimulatedSpendItem> activeSimulations;
  final Function(double) onSavePlan;
  final VoidCallback onClearSimulations;
  final Function(int, int, double, String) onAddSimulation;

  const JourneyScreenView({
    super.key,
    required this.currentBalance,
    required this.monthlyIncome,
    required this.dailyLimit,
    required this.now,
    required this.activeSimulations,
    required this.onSavePlan,
    required this.onClearSimulations,
    required this.onAddSimulation,
  });

  @override
  State<JourneyScreenView> createState() => _JourneyScreenViewState();
}

class _JourneyScreenViewState extends State<JourneyScreenView> {
  int _selectedMonthOffset = 0;

  double get _proj30 {
    double p = widget.currentBalance +
        widget.monthlyIncome -
        (widget.dailyLimit * 30.0);
    return p < 0 ? 0 : p;
  }

  double get _proj90 {
    double p = widget.currentBalance +
        (widget.monthlyIncome * 3) -
        (widget.dailyLimit * 90.0);
    return p < 0 ? 0 : p;
  }

  double get _forecastedBalance {
    double base = widget.currentBalance +
        (widget.monthlyIncome * (_selectedMonthOffset + 1));
    int daysInPeriod = 30 * (_selectedMonthOffset + 1);
    base -= widget.dailyLimit * daysInPeriod;
    for (var s in widget.activeSimulations) {
      if (s.monthOffset <= _selectedMonthOffset) base -= s.amount;
    }
    return base < 0 ? 0 : base;
  }

  double get _simImpact => widget.activeSimulations
      .where((s) => s.monthOffset <= _selectedMonthOffset)
      .fold(0.0, (sum, s) => sum + s.amount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14151C),
      body: SafeArea(
        child: Column(
          children: [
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
                    if (widget.activeSimulations.isNotEmpty)
                      _buildPlannedList(),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Journey',
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800)),
            Text('Forecast & what-if planning',
                style:
                    GoogleFonts.outfit(color: Colors.white38, fontSize: 13)),
          ]),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF5B9B6B).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: const Color(0xFF5B9B6B).withOpacity(0.3), width: 1),
            ),
            child: Text('₱${widget.currentBalance.toInt()} now',
                style: GoogleFonts.outfit(
                    color: const Color(0xFF5B9B6B),
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(24),
        border:
            Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.trending_up_rounded,
                color: Color(0xFF5B9B6B), size: 20),
            const SizedBox(width: 8),
            Text('Forecast',
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: _forecastBox(
                    '30 days', _proj30, const Color(0xFF5B9B6B))),
            const SizedBox(width: 10),
            Expanded(
                child: _forecastBox(
                    '90 days', _proj90, const Color(0xFF4A6B53))),
          ]),
          const SizedBox(height: 14),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded,
                  color: Colors.white30, size: 14),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Based on ₱${widget.dailyLimit}/day spend rate · ₱${widget.monthlyIncome.toInt()}/mo income',
                  style:
                      GoogleFonts.outfit(color: Colors.white38, fontSize: 11),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _forecastBox(String label, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.outfit(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('₱${amount.toInt()}',
              style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          Text('projected',
              style: GoogleFonts.outfit(color: color, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildSimulatorCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(24),
        border:
            Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.science_outlined,
                color: Color(0xFFE29D47), size: 20),
            const SizedBox(width: 8),
            Text('What If?',
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const Spacer(),
            Text('Simulate planned spends',
                style:
                    GoogleFonts.outfit(color: Colors.white30, fontSize: 11)),
          ]),
          const SizedBox(height: 16),
          // Month selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(3, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _selectedMonthOffset = i),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: _selectedMonthOffset == i
                          ? const Color(0xFFE29D47)
                          : Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      i == 0
                          ? 'This month'
                          : i == 1
                              ? 'Next month'
                              : 'Month +2',
                      style: GoogleFonts.outfit(
                          color: _selectedMonthOffset == i
                              ? Colors.white
                              : Colors.white54,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE29D47).withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFFE29D47).withOpacity(0.25),
                  width: 1),
            ),
            child: Column(
              children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Projected balance',
                          style: GoogleFonts.outfit(
                              color: Colors.white54, fontSize: 12)),
                      Text('₱${_forecastedBalance.toInt()}',
                          style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800)),
                    ]),
                if (_simImpact > 0) ...[
                  const SizedBox(height: 6),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Planned spends impact',
                            style: GoogleFonts.outfit(
                                color: Colors.white38, fontSize: 11)),
                        Text('-₱${_simImpact.toInt()}',
                            style: GoogleFonts.outfit(
                                color: const Color(0xFFD96B43),
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      ]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE29D47),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => _showAddSimulationSheet(context),
                icon: const Icon(Icons.add_rounded,
                    color: Colors.white, size: 18),
                label: Text('Add Planned Spend',
                    style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
              ),
            ),
            if (widget.activeSimulations.isNotEmpty) ...[
              const SizedBox(width: 10),
              TextButton(
                onPressed: widget.onClearSimulations,
                child: Text('Clear',
                    style: GoogleFonts.outfit(
                        color: Colors.white38, fontSize: 12)),
              ),
            ],
          ]),
        ],
      ),
    );
  }

  Widget _buildPlannedList() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(24),
        border:
            Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Planned Expenses',
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            Text('${widget.activeSimulations.length} items',
                style:
                    GoogleFonts.outfit(color: Colors.white38, fontSize: 12)),
          ]),
          const SizedBox(height: 12),
          ...widget.activeSimulations.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color:
                          const Color(0xFFE29D47).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.event_rounded,
                        color: Color(0xFFE29D47), size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.note,
                              style: GoogleFonts.outfit(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                          Text(
                              'Day ${s.dayOfMonth}${s.monthOffset > 0 ? '  ·  +${s.monthOffset}mo' : ''}',
                              style: GoogleFonts.outfit(
                                  color: Colors.white38, fontSize: 11)),
                        ]),
                  ),
                  Text('-₱${s.amount.toInt()}',
                      style: GoogleFonts.outfit(
                          color: const Color(0xFFD96B43),
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                ]),
              )),
        ],
      ),
    );
  }

  void _showAddSimulationSheet(BuildContext context) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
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
            Text('Add Planned Expense',
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: GoogleFonts.outfit(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                labelText: 'Amount',
                labelStyle: GoogleFonts.outfit(color: Colors.white54),
                prefixText: '₱ ',
                prefixStyle: GoogleFonts.outfit(color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              style: GoogleFonts.outfit(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                labelText: 'What is it?',
                labelStyle: GoogleFonts.outfit(color: Colors.white54),
                hintText: 'e.g. Phone bill, Dinner out',
                hintStyle: GoogleFonts.outfit(color: Colors.white30),
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE29D47),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                double amount = double.tryParse(amountCtrl.text) ?? 0;
                if (amount > 0) {
                  widget.onAddSimulation(
                      widget.now.day,
                      _selectedMonthOffset,
                      amount,
                      noteCtrl.text.isEmpty
                          ? 'Planned Spend'
                          : noteCtrl.text);
                  Navigator.pop(context);
                }
              },
              child: Text('Add to Plan',
                  style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ),
          ],
        ),
      ),
    );
  }
}

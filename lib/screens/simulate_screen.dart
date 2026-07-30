import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../helpers.dart';

class SimulateForecastScreenView extends StatefulWidget {
  final double currentBalance;
  final DateTime now;
  final List<SimulatedSpendItem> activeSimulations;
  final Function(double) onSavePlan;
  final VoidCallback onClearSimulations;
  final Function(int, int, double, String) onAddSimulation;

  const SimulateForecastScreenView({
    super.key,
    required this.currentBalance,
    required this.now,
    required this.activeSimulations,
    required this.onSavePlan,
    required this.onClearSimulations,
    required this.onAddSimulation,
  });

  @override
  State<SimulateForecastScreenView> createState() =>
      _SimulateForecastScreenViewState();
}

class _SimulateForecastScreenViewState
    extends State<SimulateForecastScreenView> {
  final TextEditingController _amountCtrl = TextEditingController(text: '2000');
  final TextEditingController _noteCtrl = TextEditingController(text: 'Special Event');
  final TextEditingController _forecastedBalanceCtrl = TextEditingController();

  int _selectedDay = DateTime.now().day < 28 ? DateTime.now().day + 2 : DateTime.now().day;
  int _viewMonthOffset = 0;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _forecastedBalanceCtrl.dispose();
    super.dispose();
  }

  void _showSavedForecastsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFDF7),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(22.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Saved Forecast Plans', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF4A6B53))),
                  Text('${widget.activeSimulations.length} Entry(ies)', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFE29D47))),
                ],
              ),
              const SizedBox(height: 12),
              if (widget.activeSimulations.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0),
                  child: Text('No active simulated entries currently saved.', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF8D6E63)), textAlign: TextAlign.center),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 250),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: widget.activeSimulations.length,
                    itemBuilder: (context, index) {
                      var sim = widget.activeSimulations[index];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_note_rounded, color: Color(0xFF4A6B53)),
                        title: Text('${sim.note} (Day ${sim.dayOfMonth})', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('Offset: ${sim.monthOffset} month(s)', style: GoogleFonts.outfit(fontSize: 10, color: const Color(0xFF8D6E63))),
                        trailing: Text('₱${sim.amount.toInt()}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFFB85328), fontSize: 14)),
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

  @override
  Widget build(BuildContext context) {
    DateTime targetMonthDate = DateTime(widget.now.year, widget.now.month + _viewMonthOffset, 1);
    int daysInMonth = DateTime(targetMonthDate.year, targetMonthDate.month + 1, 0).day;
    int today = widget.now.day;

    double baseBalance = double.tryParse(_forecastedBalanceCtrl.text) ?? widget.currentBalance;

    double simTotal = 0.0;
    for (var s in widget.activeSimulations) {
      if (s.monthOffset == _viewMonthOffset) {
        simTotal += s.amount;
      }
    }

    double remainingPool = baseBalance - simTotal;
    if (remainingPool < 0) remainingPool = 0;

    int remainingNormalDays = daysInMonth;
    if (_viewMonthOffset == 0) {
      remainingNormalDays = (daysInMonth - today + 1) - widget.activeSimulations.where((s) => s.monthOffset == 0).length;
    }
    if (remainingNormalDays < 1) remainingNormalDays = 1;

    int forecastedDailyLimit = (remainingPool / remainingNormalDays).clamp(1.0, double.infinity).toInt();

    bool isTooClose = _viewMonthOffset == 0 && (_selectedDay - today) < 2;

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
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFFDF7), size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'Simulate & Forecast',
                            style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFFFFFDF7)),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE29D47),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: _showSavedForecastsModal,
                            icon: const Icon(Icons.bookmark_outline_rounded, color: Colors.white, size: 16),
                            label: Text('Saved (${widget.activeSimulations.length})', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 20),
                            onPressed: () => showInfoExplainerDialog(context, 'Simulate Tool', 'Plan large future spending ahead. See how adding an expense reshapes your daily limit without changing your actual money until you save/confirm.'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDF7).withOpacity(0.96),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE8DFD0)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _forecastedBalanceCtrl,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.outfit(fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Forecasted Balance (Optional)',
                              hintText: 'Default: ₱${widget.currentBalance.toInt()}',
                              prefixText: '₱ ',
                              isDense: true,
                              filled: true,
                              fillColor: const Color(0xFFFAF5EB),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.info_outline_rounded, size: 20, color: Color(0xFF4A6B53)),
                          onPressed: () => showInfoExplainerDialog(
                            context,
                            'Forecasted Balance Note',
                            'Forecasted balance must deduct your expense/bill beforehand to get accurate rebalances.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDF7).withOpacity(0.96),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Add Planned Future Expense', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFFB85328))),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _amountCtrl,
                                keyboardType: TextInputType.number,
                                style: GoogleFonts.outfit(fontSize: 14),
                                decoration: InputDecoration(
                                  labelText: 'Planned Amount',
                                  prefixText: '₱ ',
                                  filled: true,
                                  fillColor: const Color(0xFFFAF5EB),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<int>(
                                value: _selectedDay,
                                decoration: InputDecoration(
                                  labelText: 'Date',
                                  filled: true,
                                  fillColor: const Color(0xFFFAF5EB),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                items: List.generate(daysInMonth, (i) => i + 1).map((d) {
                                  return DropdownMenuItem<int>(
                                    value: d,
                                    child: Text('Day $d', style: GoogleFonts.outfit(fontSize: 12)),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _selectedDay = val;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        if (isTooClose)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFECB3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Not enough runway before Day $_selectedDay to spread this out in advance — here\'s how it affects your budget after that date instead.',
                              style: GoogleFonts.outfit(fontSize: 10, color: const Color(0xFFB85328)),
                            ),
                          ),

                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
                                onPressed: () {
                                  double amt = double.tryParse(_amountCtrl.text) ?? 2000;
                                  widget.onAddSimulation(_selectedDay, _viewMonthOffset, amt, _noteCtrl.text);
                                },
                                icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                                label: Text('Add to Simulation', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                            ),
                            if (widget.activeSimulations.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFD96B43))),
                                onPressed: widget.onClearSimulations,
                                child: Text('Clear', style: GoogleFonts.outfit(color: const Color(0xFFD96B43), fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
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
                              IconButton(
                                icon: const Icon(Icons.chevron_left_rounded, color: Color(0xFF4A6B53)),
                                onPressed: () {
                                  setState(() {
                                    _viewMonthOffset--;
                                  });
                                },
                              ),
                              Text(
                                '${targetMonthDate.month}/${targetMonthDate.year} Forecast',
                                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF3E2723)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_right_rounded, color: Color(0xFF4A6B53)),
                                onPressed: () {
                                  setState(() {
                                    _viewMonthOffset++;
                                  });
                                },
                              ),
                            ],
                          ),
                          Text('Forecasted Daily Limit: ₱$forecastedDailyLimit/day', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF4A6B53))),
                          const SizedBox(height: 8),

                          Expanded(
                            child: GridView.builder(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 5,
                                crossAxisSpacing: 6,
                                mainAxisSpacing: 6,
                              ),
                              itemCount: daysInMonth,
                              itemBuilder: (context, index) {
                                int day = index + 1;
                                SimulatedSpendItem? simItem;
                                for (var s in widget.activeSimulations) {
                                  if (s.dayOfMonth == day && s.monthOffset == _viewMonthOffset) simItem = s;
                                }

                                bool isPast = _viewMonthOffset == 0 && day < today;
                                bool isTodayDate = _viewMonthOffset == 0 && day == today;

                                return Container(
                                  decoration: BoxDecoration(
                                    color: simItem != null
                                        ? const Color(0xFFFFECB3)
                                        : isTodayDate
                                            ? const Color(0xFF4A6B53).withOpacity(0.2)
                                            : isPast
                                                ? Colors.grey.shade200
                                                : const Color(0xFFFAF5EB),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: simItem != null
                                          ? const Color(0xFFE29D47)
                                          : isTodayDate
                                              ? const Color(0xFF4A6B53)
                                              : const Color(0xFFE8DFD0),
                                      width: simItem != null || isTodayDate ? 2.0 : 1.0,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('$day', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11, color: const Color(0xFF3E2723))),
                                      if (simItem != null)
                                        Text(
                                          '₱${simItem.amount.toInt()}',
                                          style: GoogleFonts.outfit(fontSize: 8, fontWeight: FontWeight.bold, color: const Color(0xFFB85328)),
                                        )
                                      else if (!isPast)
                                        Text(
                                          '₱$forecastedDailyLimit',
                                          style: GoogleFonts.outfit(fontSize: 8, color: const Color(0xFF4A6B53), fontWeight: FontWeight.bold),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),

                          if (widget.activeSimulations.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
                                onPressed: () {
                                  widget.onSavePlan(remainingPool);
                                },
                                icon: const Icon(Icons.save_rounded, color: Colors.white, size: 18),
                                label: Text('Save', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../helpers.dart';

class SavingsLedgerScreenView extends StatefulWidget {
  final double totalSavings;
  final List<SavingsSectionBucket> savingsBuckets;
  final Function(String, String, double, double, bool) onUpdateBucket;
  final Function(String, double, double) onAddBucket;
  final Function(String) onDeleteBucket;

  const SavingsLedgerScreenView({
    super.key,
    required this.totalSavings,
    required this.savingsBuckets,
    required this.onUpdateBucket,
    required this.onAddBucket,
    required this.onDeleteBucket,
  });

  @override
  State<SavingsLedgerScreenView> createState() => _SavingsLedgerScreenViewState();
}

class _SavingsLedgerScreenViewState extends State<SavingsLedgerScreenView> {

  void _showAddCategoryDialog() {
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController allocCtrl = TextEditingController(text: '0');
    final TextEditingController targetCtrl = TextEditingController(text: '1000');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFFFDF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Add Savings Category', style: GoogleFonts.outfit(color: const Color(0xFF4A6B53), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Category Name (e.g. Gadget, Travel, School)')),
            const SizedBox(height: 8),
            TextField(controller: allocCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Initial Allocated Amount', prefixText: '₱ ')),
            const SizedBox(height: 8),
            TextField(controller: targetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Target Goal Amount', prefixText: '₱ ')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF8D6E63))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                double alloc = double.tryParse(allocCtrl.text) ?? 0.0;
                double target = double.tryParse(targetCtrl.text) ?? 1000.0;
                widget.onAddBucket(nameCtrl.text, alloc, target);
              }
              Navigator.pop(context);
            },
            child: Text('Create Category', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showEditBucketDialog(SavingsSectionBucket bucket) {
    final TextEditingController nameCtrl = TextEditingController(text: bucket.name);
    final TextEditingController allocCtrl = TextEditingController(text: bucket.allocatedAmount.toInt().toString());
    final TextEditingController targetCtrl = TextEditingController(text: bucket.targetAmount.toInt().toString());
    bool isDashboardGoal = bucket.isMainDashboardGoal;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFFFDF7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text('Edit ${bucket.name}', style: GoogleFonts.outfit(color: const Color(0xFFB85328), fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Category Name')),
                  const SizedBox(height: 8),
                  TextField(controller: allocCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Allocated Amount', prefixText: '₱ ')),
                  const SizedBox(height: 8),
                  TextField(controller: targetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Target Goal Amount', prefixText: '₱ ')),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: Text('Set as Main Dashboard Goal', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
                    value: isDashboardGoal,
                    activeColor: const Color(0xFF4A6B53),
                    onChanged: (val) {
                      setModalState(() {
                        isDashboardGoal = val;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    widget.onDeleteBucket(bucket.id);
                    Navigator.pop(context);
                  },
                  child: Text('Delete', style: GoogleFonts.outfit(color: const Color(0xFFD96B43))),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
                  onPressed: () {
                    double alloc = double.tryParse(allocCtrl.text) ?? bucket.allocatedAmount;
                    double target = double.tryParse(targetCtrl.text) ?? bucket.targetAmount;
                    widget.onUpdateBucket(bucket.id, nameCtrl.text, alloc, target, isDashboardGoal);
                    Navigator.pop(context);
                  },
                  child: Text('Save Category', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double computedTotal = widget.savingsBuckets.fold(0.0, (sum, item) => sum + item.allocatedAmount);
    double displayTotal = widget.totalSavings > computedTotal ? widget.totalSavings : computedTotal;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF7),
        elevation: 0,
        title: Text('Total Savings Ledger', style: GoogleFonts.outfit(color: const Color(0xFF3E2723), fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF3E2723)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF4A6B53),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  Text('TOTAL SAVINGS', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                  const SizedBox(height: 6),
                  Text('₱${displayTotal.toInt()}', style: GoogleFonts.outfit(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Includes underspent daily savings & allocated goals', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Savings Categories & Goals', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: _showAddCategoryDialog,
                  icon: const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                  label: Text('Add Section', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: widget.savingsBuckets.length,
                itemBuilder: (context, index) {
                  var bucket = widget.savingsBuckets[index];
                  bool isDone = bucket.isCompleted;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDone ? const Color(0xFFE8F5E9) : const Color(0xFFFFFDF7),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: isDone ? const Color(0xFF4A6B53) : const Color(0xFFE8DFD0), width: isDone ? 2.0 : 1.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(bucket.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF3E2723))),
                                if (isDone) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.check_circle_rounded, color: Color(0xFF4A6B53), size: 18)),
                                if (bucket.isMainDashboardGoal) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.star_rounded, color: Color(0xFFE29D47), size: 18)),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF4A6B53)),
                              onPressed: () => _showEditBucketDialog(bucket),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '₱${bucket.allocatedAmount.toInt()} / ₱${bucket.targetAmount.toInt()}',
                              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: isDone ? const Color(0xFF4A6B53) : const Color(0xFFB85328)),
                            ),
                            Text(
                              '${(bucket.progressPercent * 100).toInt()}%',
                              style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: isDone ? const Color(0xFF4A6B53) : const Color(0xFF8D6E63)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: bucket.progressPercent,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFFAF5EB),
                            valueColor: AlwaysStoppedAnimation<Color>(isDone ? const Color(0xFF4A6B53) : const Color(0xFFE29D47)),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

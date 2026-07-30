import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../helpers.dart';

class MoneyBucketsScreenView extends StatefulWidget {
  final List<MoneyBucket> buckets;
  final int dailySafeLimit;
  final double fixedExpenses;
  final Function(String, String, double, double, bool, BucketType, int, EmergencyTargetBasis, int) onUpdateBucket;
  final Function(String, double, double, BucketType, EmergencyTargetBasis, int) onAddBucket;
  final Function(String) onDeleteBucket;

  const MoneyBucketsScreenView({
    super.key,
    required this.buckets,
    required this.dailySafeLimit,
    required this.fixedExpenses,
    required this.onUpdateBucket,
    required this.onAddBucket,
    required this.onDeleteBucket,
  });

  @override
  State<MoneyBucketsScreenView> createState() => _MoneyBucketsScreenViewState();
}

class _MoneyBucketsScreenViewState extends State<MoneyBucketsScreenView> {

  void _showAddBucketDialog() {
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController currentCtrl = TextEditingController(text: '0');
    final TextEditingController targetCtrl = TextEditingController(text: '1000');
    BucketType selectedType = BucketType.general;
    EmergencyTargetBasis eBasis = EmergencyTargetBasis.salaryDelay;
    int eMultiplier = 3;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFFFDF7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text('Create Money Bucket', style: GoogleFonts.outfit(color: const Color(0xFF4A6B53), fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Bucket Name')),
                    const SizedBox(height: 8),
                    TextField(controller: currentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Current Saved Amount', prefixText: '₱ ')),
                    const SizedBox(height: 8),
                    TextField(controller: targetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Target Amount', prefixText: '₱ ')),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<BucketType>(
                      value: selectedType,
                      decoration: const InputDecoration(labelText: 'Bucket Type'),
                      items: const [
                        DropdownMenuItem(value: BucketType.general, child: Text('General Goal')),
                        DropdownMenuItem(value: BucketType.emergencyBuffer, child: Text('Emergency / Delay Buffer')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            selectedType = val;
                            if (val == BucketType.emergencyBuffer) {
                              targetCtrl.text = (widget.dailySafeLimit * 7).toString();
                            }
                          });
                        }
                      },
                    ),
                  ],
                ),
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
                      double current = double.tryParse(currentCtrl.text) ?? 0.0;
                      double target = double.tryParse(targetCtrl.text) ?? 1000.0;
                      widget.onAddBucket(nameCtrl.text, current, target, selectedType, eBasis, eMultiplier);
                    }
                    Navigator.pop(context);
                  },
                  child: Text('Create Bucket', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditBucketDialog(MoneyBucket bucket) {
    final TextEditingController nameCtrl = TextEditingController(text: bucket.name);
    final TextEditingController currentCtrl = TextEditingController(text: bucket.currentAmount.toInt().toString());
    final TextEditingController targetCtrl = TextEditingController(text: bucket.targetAmount.toInt().toString());
    bool isHomeGoal = bucket.isActiveGoal;
    BucketType bType = bucket.bucketType;
    int delayDays = bucket.delayDays;
    EmergencyTargetBasis eBasis = bucket.emergencyBasis;
    int eMultiplier = bucket.emergencyMultiplier;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFFFDF7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text('Edit ${bucket.name}', style: GoogleFonts.outfit(color: const Color(0xFFB85328), fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Bucket Name')),
                    const SizedBox(height: 8),
                    TextField(controller: currentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Current Saved Amount', prefixText: '₱ ')),
                    const SizedBox(height: 8),
                    TextField(controller: targetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Target Amount', prefixText: '₱ ')),
                    const SizedBox(height: 12),

                    if (bType == BucketType.emergencyBuffer) ...[
                      Text('Target Basis Option:', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: Text('Salary Delay', style: GoogleFonts.outfit(fontSize: 10, color: eBasis == EmergencyTargetBasis.salaryDelay ? Colors.white : const Color(0xFF3E2723))),
                              selected: eBasis == EmergencyTargetBasis.salaryDelay,
                              selectedColor: const Color(0xFF4A6B53),
                              onSelected: (val) {
                                if (val) {
                                  setModalState(() {
                                    eBasis = EmergencyTargetBasis.salaryDelay;
                                    targetCtrl.text = (widget.dailySafeLimit * delayDays).toString();
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: ChoiceChip(
                              label: Text('Full Reserve', style: GoogleFonts.outfit(fontSize: 10, color: eBasis == EmergencyTargetBasis.fullReserve ? Colors.white : const Color(0xFF3E2723))),
                              selected: eBasis == EmergencyTargetBasis.fullReserve,
                              selectedColor: const Color(0xFF4A6B53),
                              onSelected: (val) {
                                if (val) {
                                  setModalState(() {
                                    eBasis = EmergencyTargetBasis.fullReserve;
                                    targetCtrl.text = (widget.fixedExpenses * eMultiplier).toString();
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (eBasis == EmergencyTargetBasis.salaryDelay) ...[
                        Text('Delay Days Coverage:', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 4,
                          children: [3, 7, 14, 30].map((d) {
                            bool isSel = delayDays == d;
                            return ChoiceChip(
                              label: Text('$d Days', style: GoogleFonts.outfit(fontSize: 10, color: isSel ? Colors.white : const Color(0xFF3E2723))),
                              selected: isSel,
                              selectedColor: const Color(0xFF4A6B53),
                              onSelected: (selected) {
                                if (selected) {
                                  setModalState(() {
                                    delayDays = d;
                                    targetCtrl.text = (widget.dailySafeLimit * d).toString();
                                  });
                                }
                              },
                            );
                          }).toList(),
                        ),
                      ] else ...[
                        Text('Bills Reserve Multiplier:', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 4,
                          children: [3, 4, 5, 6].map((m) {
                            bool isSel = eMultiplier == m;
                            return ChoiceChip(
                              label: Text('${m}x Bills', style: GoogleFonts.outfit(fontSize: 10, color: isSel ? Colors.white : const Color(0xFF3E2723))),
                              selected: isSel,
                              selectedColor: const Color(0xFF4A6B53),
                              onSelected: (selected) {
                                if (selected) {
                                  setModalState(() {
                                    eMultiplier = m;
                                    targetCtrl.text = (widget.fixedExpenses * m).toString();
                                  });
                                }
                              },
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 10),
                    ],

                    SwitchListTile(
                      title: Text('Set as Home Goal Progress', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
                      value: isHomeGoal,
                      activeColor: const Color(0xFF4A6B53),
                      onChanged: (val) {
                        setModalState(() {
                          isHomeGoal = val;
                        });
                      },
                    ),
                  ],
                ),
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
                    double current = double.tryParse(currentCtrl.text) ?? bucket.currentAmount;
                    double target = double.tryParse(targetCtrl.text) ?? bucket.targetAmount;
                    widget.onUpdateBucket(bucket.id, nameCtrl.text, current, target, isHomeGoal, bType, delayDays, eBasis, eMultiplier);
                    Navigator.pop(context);
                  },
                  child: Text('Save Bucket', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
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
    double totalSavings = widget.buckets.fold(0.0, (sum, item) => sum + item.currentAmount);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF7),
        elevation: 0,
        title: Text('Money Buckets', style: GoogleFonts.outfit(color: const Color(0xFF3E2723), fontWeight: FontWeight.bold)),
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
                  Text('₱${totalSavings.toInt()}', style: GoogleFonts.outfit(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Sum of all active money buckets', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('All Buckets', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: _showAddBucketDialog,
                  icon: const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                  label: Text('New Bucket', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: widget.buckets.length,
                itemBuilder: (context, index) {
                  var bucket = widget.buckets[index];
                  bool isDone = bucket.isCompleted;

                  double fixed = widget.fixedExpenses > 0 ? widget.fixedExpenses : 10000.0;
                  double monthsCoverage = bucket.currentAmount / fixed;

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
                                if (bucket.isActiveGoal) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.star_rounded, color: Color(0xFFE29D47), size: 18)),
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
                              '₱${bucket.currentAmount.toInt()} / ₱${bucket.targetAmount.toInt()}',
                              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: isDone ? const Color(0xFF4A6B53) : const Color(0xFFB85328)),
                            ),
                            Text(
                              '${(bucket.progressPercent * 100).toInt()}%',
                              style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: isDone ? const Color(0xFF4A6B53) : const Color(0xFF8D6E63)),
                            ),
                          ],
                        ),

                        if (bucket.bucketType == BucketType.emergencyBuffer) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${monthsCoverage.toStringAsFixed(1)} months of coverage',
                            style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF4A6B53)),
                          ),
                        ],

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

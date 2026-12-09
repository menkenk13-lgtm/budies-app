import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';

class MoneyBucketsScreenView extends StatefulWidget {
  final List<MoneyBucket> buckets;
  final double currentBalance;
  final int dailySafeLimit;
  final double fixedExpenses;
  final Function(String bucketId, double amountFromSpendable) onTransferToBucket;
  final Function(String, String, double, double, bool, BucketType, int, EmergencyTargetBasis, int) onUpdateBucket;
  final Function(String, double, double, BucketType, EmergencyTargetBasis, int) onAddBucket;
  final Function(String) onDeleteBucket;

  const MoneyBucketsScreenView({
    super.key,
    required this.buckets,
    required this.currentBalance,
    required this.dailySafeLimit,
    required this.fixedExpenses,
    required this.onTransferToBucket,
    required this.onUpdateBucket,
    required this.onAddBucket,
    required this.onDeleteBucket,
  });

  @override
  State<MoneyBucketsScreenView> createState() => _MoneyBucketsScreenViewState();
}

class _MoneyBucketsScreenViewState extends State<MoneyBucketsScreenView> {
  @override
  Widget build(BuildContext context) {
    final double totalSavings = widget.buckets.fold(0.0, (sum, item) => sum + item.currentAmount);

    return Scaffold(
      backgroundColor: const Color(0xFF14151C),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Money Buckets', overflow: TextOverflow.ellipsis, style: GoogleFonts.outfit(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                Text('Protected savings & buffers', overflow: TextOverflow.ellipsis, style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12)),
              ])),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: _showAddBucketDialog,
                icon: const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                label: Text('New', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF4A6B53).withOpacity(0.22),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF5B9B6B).withOpacity(0.45)),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('TOTAL IN BUCKETS', style: GoogleFonts.outfit(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  const SizedBox(height: 4),
                  Text('₱${totalSavings.toInt()}', style: GoogleFonts.outfit(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('SPENDABLE', style: GoogleFonts.outfit(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                  const SizedBox(height: 4),
                  Text('₱${widget.currentBalance.toInt()}', style: GoogleFonts.outfit(color: const Color(0xFF5B9B6B), fontSize: 18, fontWeight: FontWeight.bold)),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: widget.buckets.isEmpty
                ? Center(child: Text('No buckets yet. Tap New to create one.', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 13)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: widget.buckets.length,
                    itemBuilder: (context, index) => _buildBucketCard(widget.buckets[index]),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _buildBucketCard(MoneyBucket bucket) {
    final bool isDone = bucket.isCompleted;
    final double fixed = widget.fixedExpenses > 0 ? widget.fixedExpenses : 10000.0;
    final double monthsCoverage = bucket.currentAmount / fixed;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDone ? const Color(0xFF5B9B6B) : Colors.white.withOpacity(0.08),
          width: isDone ? 1.5 : 1.0,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Row(children: [
              Flexible(child: Text(bucket.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white), overflow: TextOverflow.ellipsis)),
              if (isDone) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.check_circle_rounded, color: Color(0xFF5B9B6B), size: 17)),
              if (bucket.isActiveGoal) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.flag_rounded, color: Color(0xFFE29D47), size: 17)),
            ]),
          ),
          Row(children: [
            TextButton(
              onPressed: () => _showTransferSheet(bucket),
              child: Text('Transfer', style: GoogleFonts.outfit(color: const Color(0xFF5B9B6B), fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.white54),
              onPressed: () => _showEditBucketDialog(bucket),
            ),
          ]),
        ]),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('₱${bucket.currentAmount.toInt()} / ₱${bucket.targetAmount.toInt()}',
              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: isDone ? const Color(0xFF5B9B6B) : const Color(0xFFE29D47))),
          Text('${(bucket.progressPercent * 100).toInt()}%', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white54)),
        ]),
        if (bucket.bucketType == BucketType.emergencyBuffer) ...[
          const SizedBox(height: 4),
          Text('${monthsCoverage.toStringAsFixed(1)} months of bills covered',
              style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF5B9B6B))),
        ],
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: bucket.progressPercent,
            minHeight: 7,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(isDone ? const Color(0xFF5B9B6B) : const Color(0xFFE29D47)),
          ),
        ),
      ]),
    );
  }

  void _showTransferSheet(MoneyBucket bucket) {
    final amountCtrl = TextEditingController();
    bool toBucket = true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Transfer: ${bucket.name}', style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text('Spendable to Bucket', style: GoogleFonts.outfit(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold))),
                    selected: toBucket,
                    selectedColor: const Color(0xFF4A6B53),
                    backgroundColor: Colors.white10,
                    onSelected: (_) => setSheet(() => toBucket = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text('Bucket to Spendable', style: GoogleFonts.outfit(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold))),
                    selected: !toBucket,
                    selectedColor: const Color(0xFFE29D47),
                    backgroundColor: Colors.white10,
                    onSelected: (_) => setSheet(() => toBucket = false),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                autofocus: true,
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  labelText: toBucket ? 'Available Spendable: ₱${widget.currentBalance.toInt()}' : 'Available in Bucket: ₱${bucket.currentAmount.toInt()}',
                  labelStyle: GoogleFonts.outfit(color: Colors.white54, fontSize: 12),
                  prefixText: '₱ ',
                  prefixStyle: GoogleFonts.outfit(color: Colors.white70),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.08),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: toBucket ? const Color(0xFF4A6B53) : const Color(0xFFE29D47), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: () {
                  final double val = double.tryParse(amountCtrl.text.trim()) ?? 0;
                  if (val > 0) {
                    widget.onTransferToBucket(bucket.id, toBucket ? val : -val);
                    Navigator.pop(ctx);
                  }
                },
                child: Text('Confirm Transfer', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddBucketDialog() {
    final nameCtrl = TextEditingController();
    final currentCtrl = TextEditingController(text: '0');
    final targetCtrl = TextEditingController(text: '3000');
    BucketType selectedType = BucketType.general;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          backgroundColor: const Color(0xFF1E1F28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('New Money Bucket', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _darkField(nameCtrl, 'Bucket Name'),
              const SizedBox(height: 8),
              _darkField(currentCtrl, 'Starting Amount', isNumber: true, prefix: '₱ '),
              const SizedBox(height: 8),
              _darkField(targetCtrl, 'Target Amount', isNumber: true, prefix: '₱ '),
              const SizedBox(height: 10),
              DropdownButtonFormField<BucketType>(
                value: selectedType,
                dropdownColor: const Color(0xFF1E1F28),
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(labelText: 'Bucket Type', labelStyle: GoogleFonts.outfit(color: Colors.white54), filled: true, fillColor: Colors.white.withOpacity(0.08), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
                items: const [
                  DropdownMenuItem(value: BucketType.general, child: Text('General Goal')),
                  DropdownMenuItem(value: BucketType.emergencyBuffer, child: Text('Emergency / Delay Buffer')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setModal(() {
                      selectedType = val;
                      if (val == BucketType.emergencyBuffer) {
                        targetCtrl.text = (widget.dailySafeLimit * 7).toString();
                      }
                    });
                  }
                },
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.outfit(color: Colors.white38))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty) {
                  widget.onAddBucket(
                    nameCtrl.text.trim(),
                    double.tryParse(currentCtrl.text.trim()) ?? 0.0,
                    double.tryParse(targetCtrl.text.trim()) ?? 3000.0,
                    selectedType,
                    EmergencyTargetBasis.salaryDelay,
                    3,
                  );
                }
                Navigator.pop(ctx);
              },
              child: Text('Create', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditBucketDialog(MoneyBucket bucket) {
    final nameCtrl = TextEditingController(text: bucket.name);
    final currentCtrl = TextEditingController(text: bucket.currentAmount.toInt().toString());
    final targetCtrl = TextEditingController(text: bucket.targetAmount.toInt().toString());
    bool isHomeGoal = bucket.isActiveGoal;
    BucketType bType = bucket.bucketType;
    int delayDays = bucket.delayDays;
    EmergencyTargetBasis eBasis = bucket.emergencyBasis;
    int eMultiplier = bucket.emergencyMultiplier;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          backgroundColor: const Color(0xFF1E1F28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('Edit ${bucket.name}', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _darkField(nameCtrl, 'Bucket Name'),
              const SizedBox(height: 8),
              _darkField(currentCtrl, 'Current Saved', isNumber: true, prefix: '₱ '),
              const SizedBox(height: 8),
              _darkField(targetCtrl, 'Target Amount', isNumber: true, prefix: '₱ '),
              if (bType == BucketType.emergencyBuffer) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  children: [3, 7, 14, 30].map((d) => ChoiceChip(
                    label: Text('$d Days', style: GoogleFonts.outfit(fontSize: 10, color: Colors.white)),
                    selected: delayDays == d,
                    selectedColor: const Color(0xFF4A6B53),
                    backgroundColor: Colors.white10,
                    onSelected: (_) => setModal(() {
                      delayDays = d;
                      eBasis = EmergencyTargetBasis.salaryDelay;
                      targetCtrl.text = (widget.dailySafeLimit * d).toString();
                    }),
                  )).toList(),
                ),
              ],
              SwitchListTile(
                title: Text('Show as Home Goal', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70)),
                value: isHomeGoal,
                activeColor: const Color(0xFF5B9B6B),
                onChanged: (val) => setModal(() => isHomeGoal = val),
              ),
            ]),
          ),
          actions: [
            TextButton(
              onPressed: () {
                widget.onDeleteBucket(bucket.id);
                Navigator.pop(ctx);
              },
              child: Text('Delete', style: GoogleFonts.outfit(color: const Color(0xFFD96B43))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B53)),
              onPressed: () {
                widget.onUpdateBucket(
                  bucket.id,
                  nameCtrl.text.trim().isEmpty ? bucket.name : nameCtrl.text.trim(),
                  double.tryParse(currentCtrl.text.trim()) ?? bucket.currentAmount,
                  double.tryParse(targetCtrl.text.trim()) ?? bucket.targetAmount,
                  isHomeGoal,
                  bType,
                  delayDays,
                  eBasis,
                  eMultiplier,
                );
                Navigator.pop(ctx);
              },
              child: Text('Save', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _darkField(TextEditingController ctrl, String label, {bool isNumber = false, String? prefix}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: GoogleFonts.outfit(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.outfit(color: Colors.white54, fontSize: 12),
        prefixText: prefix,
        prefixStyle: GoogleFonts.outfit(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}

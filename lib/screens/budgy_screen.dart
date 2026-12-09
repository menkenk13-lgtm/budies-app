import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../engine/budget_engine.dart';

class BudgyScreenView extends StatelessWidget {
  final String budgyName;
  final String budgyAsset;
  final int streakDays;
  final GrowthStage growthStage;
  final MoodState moodState;
  final String budgyRarity;
  final Color budgyRarityColor;
  final List<String> unlockedCosmeticIds;
  final Map<String, String?> equippedCosmetics;
  final bool anyBucketCompleted;
  final Function(CosmeticItem) onToggleEquipCosmetic;

  const BudgyScreenView({
    super.key,
    required this.budgyName,
    required this.budgyAsset,
    required this.streakDays,
    required this.growthStage,
    required this.moodState,
    required this.budgyRarity,
    required this.budgyRarityColor,
    required this.unlockedCosmeticIds,
    required this.equippedCosmetics,
    required this.anyBucketCompleted,
    required this.onToggleEquipCosmetic,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14151C),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildNameRow(),
              const SizedBox(height: 18),
              _buildHero(),
              const SizedBox(height: 14),
              _buildStreakCard(),
              const SizedBox(height: 14),
              _buildEvolutionTimeline(),
              const SizedBox(height: 14),
              _buildTraitsCard(),
              const SizedBox(height: 14),
              _buildActionsRow(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameRow() {
    final bool isMopey = moodState == MoodState.mopey;
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(budgyName, style: GoogleFonts.outfit(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
          Text(isMopey ? 'Mood: Mopey (quietly resting)' : 'Mood: Awake & pacing with you',
              style: GoogleFonts.outfit(color: isMopey ? const Color(0xFFE29D47) : Colors.white38, fontSize: 12)),
        ]),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: budgyRarityColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: budgyRarityColor.withOpacity(0.6), width: 1.5),
        ),
        child: Text(budgyRarity, style: GoogleFonts.outfit(color: budgyRarityColor, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.5)),
      ),
    ]);
  }

  Widget _buildHero() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Center(
        child: Opacity(
          opacity: moodState == MoodState.mopey ? 0.72 : 1.0,
          child: Image.asset(
            budgyAsset,
            height: 165,
            fit: BoxFit.contain,
            errorBuilder: (c, e, s) => Image.asset('assets/base-common.png', height: 165, fit: BoxFit.contain,
                errorBuilder: (c2, e2, s2) => const Icon(Icons.pets_rounded, size: 80, color: Colors.white24)),
          ),
        ),
      ),
    );
  }

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(streakDays > 0 ? '$streakDays-day check-in streak' : 'No streak yet',
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            Text(
              streakDays > 0
                  ? 'Logging daily helps ${_nameOnly(budgyName)} grow.'
                  : 'Log any spend today to start your streak.',
              style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12),
            ),
          ]),
        ),
        if (streakDays > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: Colors.orange.withOpacity(0.18), borderRadius: BorderRadius.circular(10)),
            child: Text('x$streakDays', style: GoogleFonts.outfit(color: Colors.orange, fontWeight: FontWeight.w800, fontSize: 15)),
          ),
      ]),
    );
  }

  Widget _buildEvolutionTimeline() {
    const stages = [GrowthStage.hatchling, GrowthStage.growing, GrowthStage.thriving, GrowthStage.evolved];
    const labels = ['Hatchling', 'Growing', 'Thriving', 'Evolved'];
    const milestones = ['Day 0', 'Day 7', 'Day 30', 'Day 180'];
    final int currentIdx = stages.indexOf(growthStage);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: const Color(0xFF1A1B24), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.08))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Growth Stage', style: GoogleFonts.outfit(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(
          children: List.generate(stages.length * 2 - 1, (i) {
            if (i.isOdd) {
              return Expanded(child: Container(height: 2, color: (i ~/ 2 < currentIdx) ? const Color(0xFF5B9B6B) : Colors.white12));
            }
            final int idx = i ~/ 2;
            final bool active = idx <= currentIdx;
            final bool current = idx == currentIdx;
            return Column(children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: current ? const Color(0xFF5B9B6B) : active ? const Color(0xFF5B9B6B).withOpacity(0.35) : Colors.white12,
                  shape: BoxShape.circle,
                  border: current ? Border.all(color: Colors.white, width: 2) : null,
                ),
                child: Icon(current ? Icons.star_rounded : active ? Icons.check_rounded : Icons.circle_outlined, color: Colors.white, size: 15),
              ),
              const SizedBox(height: 5),
              Text(labels[idx], style: GoogleFonts.outfit(color: current ? Colors.white : Colors.white38, fontSize: 9, fontWeight: current ? FontWeight.bold : FontWeight.normal)),
              Text(milestones[idx], style: GoogleFonts.outfit(color: Colors.white24, fontSize: 8)),
            ]);
          }),
        ),
        const SizedBox(height: 12),
        Text(_nextStageHint(currentIdx), style: GoogleFonts.outfit(color: Colors.white38, fontSize: 11)),
      ]),
    );
  }

  String _nextStageHint(int idx) {
    if (idx == 0) return 'Log daily for 7 days or reach 25% of a goal for Growing.';
    if (idx == 1) return 'Reach 30 days or 75% goal progress for Thriving.';
    if (idx == 2) return 'Reach 180 days or complete a goal for Evolved.';
    return 'Fully Evolved. Consistent pacing pays off.';
  }

  Widget _buildTraitsCard() {
    final List<String> traits = ['Budget Buddy'];
    if (streakDays >= 3) traits.add('Consistent');
    if (streakDays >= 7) traits.add('7-Day Steady');
    if (streakDays >= 14) traits.add('Habit Builder');
    if (growthStage.index >= GrowthStage.growing.index) traits.add('Growing Strong');
    if (growthStage.index >= GrowthStage.thriving.index) traits.add('Thriving');
    if (growthStage == GrowthStage.evolved) traits.add('Fully Evolved');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: const Color(0xFF1A1B24), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.08))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Traits', style: GoogleFonts.outfit(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: traits.map((t) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF4A6B53).withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF4A6B53).withOpacity(0.45)),
            ),
            child: Text(t, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          )).toList(),
        ),
      ]),
    );
  }

  Widget _buildActionsRow(BuildContext context) {
    return Row(children: [
      Expanded(child: _actionBtn(Icons.checkroom_rounded, 'Wardrobe', const Color(0xFF6B5B95), () => _showWardrobeSheet(context))),
      const SizedBox(width: 10),
      Expanded(child: _actionBtn(Icons.emoji_events_rounded, 'Milestones', const Color(0xFFB85328), () => _showAchievementsSheet(context))),
    ]);
  }

  Widget _actionBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(color: color.withOpacity(0.13), borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withOpacity(0.3))),
        child: Column(children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  void _showWardrobeSheet(BuildContext context) {
    final localEquipped = Map<String, String?>.from(equippedCosmetics);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Wardrobe', style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Tap an unlocked item to equip or remove it.', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12)),
              const SizedBox(height: 16),
              ...BudgetEngine.allCosmetics.map((item) {
                final bool unlocked = unlockedCosmeticIds.contains(item.id);
                final bool equipped = localEquipped[item.slotType.name] == item.id;
                return GestureDetector(
                  onTap: unlocked ? () {
                    onToggleEquipCosmetic(item);
                    setSheet(() {
                      final k = item.slotType.name;
                      localEquipped[k] = localEquipped[k] == item.id ? null : item.id;
                    });
                  } : null,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: equipped ? item.accentColor.withOpacity(0.18) : unlocked ? Colors.white.withOpacity(0.06) : Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: equipped ? item.accentColor : Colors.white.withOpacity(0.08)),
                    ),
                    child: Row(children: [
                      Icon(item.icon, color: unlocked ? item.accentColor : Colors.white24, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(item.name, style: GoogleFonts.outfit(color: unlocked ? Colors.white : Colors.white38, fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(item.unlockHint, style: GoogleFonts.outfit(color: Colors.white30, fontSize: 11)),
                        ]),
                      ),
                      if (!unlocked)
                        const Icon(Icons.lock_outline_rounded, color: Colors.white24, size: 18)
                      else
                        Text(equipped ? 'Equipped' : 'Equip', style: GoogleFonts.outfit(color: equipped ? item.accentColor : Colors.white54, fontSize: 12, fontWeight: FontWeight.bold)),
                    ]),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showAchievementsSheet(BuildContext context) {
    final items = [
      {'icon': Icons.egg_rounded, 'title': 'First Hatch', 'desc': 'Hatched your Budgy companion', 'done': true},
      {'icon': Icons.edit_note_rounded, 'title': 'First Check-In', 'desc': 'Logged your first expense', 'done': streakDays > 0},
      {'icon': Icons.local_fire_department_rounded, 'title': '7-Day Streak', 'desc': 'Checked in 7 days in a row', 'done': streakDays >= 7},
      {'icon': Icons.trending_up_rounded, 'title': 'Growing Stage', 'desc': 'Reached Growing stage', 'done': growthStage.index >= GrowthStage.growing.index},
      {'icon': Icons.flag_rounded, 'title': 'Goal Reached', 'desc': 'Completed a Money Bucket', 'done': anyBucketCompleted},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Text('Milestones', style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${items.where((a) => a['done'] == true).length}/${items.length} reached', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12)),
            const SizedBox(height: 16),
            ...items.map((a) {
              final bool done = a['done'] == true;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: done ? const Color(0xFFB85328).withOpacity(0.12) : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: done ? const Color(0xFFB85328).withOpacity(0.3) : Colors.white.withOpacity(0.06)),
                ),
                child: Row(children: [
                  Icon(a['icon'] as IconData, color: done ? const Color(0xFFE29D47) : Colors.white24, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a['title'] as String, style: GoogleFonts.outfit(color: done ? Colors.white : Colors.white38, fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(a['desc'] as String, style: GoogleFonts.outfit(color: Colors.white30, fontSize: 11)),
                    ]),
                  ),
                  if (done) const Icon(Icons.check_circle_rounded, color: Color(0xFF5B9B6B), size: 20),
                ]),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _nameOnly(String fullName) {
    final match = RegExp(r'\((.+)\)').firstMatch(fullName);
    return match != null ? match.group(1)! : fullName.split(' ').first;
  }
}

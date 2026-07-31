import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';

class BudgyScreenView extends StatelessWidget {
  final String budgyName;
  final String budgyAsset;
  final int streakDays;
  final GrowthStage growthStage;
  final String budgyRarity;
  final Color budgyRarityColor;

  const BudgyScreenView({
    super.key,
    required this.budgyName,
    required this.budgyAsset,
    required this.streakDays,
    required this.growthStage,
    required this.budgyRarity,
    required this.budgyRarityColor,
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
              const SizedBox(height: 20),
              _buildHero(),
              const SizedBox(height: 16),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(budgyName,
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            Text('Your companion',
                style:
                    GoogleFonts.outfit(color: Colors.white38, fontSize: 13)),
          ]),
        ),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: budgyRarityColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: budgyRarityColor.withOpacity(0.6), width: 1.5),
          ),
          child: Text(budgyRarity,
              style: GoogleFonts.outfit(
                  color: budgyRarityColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 0.5)),
        ),
      ],
    );
  }

  Widget _buildHero() {
    return Container(
      height: 210,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(28),
        border:
            Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Center(
        child: Image.asset(
          budgyAsset,
          height: 170,
          fit: BoxFit.contain,
          errorBuilder: (c, e, s) => Image.asset(
            'assets/base-common.png',
            height: 170,
            fit: BoxFit.contain,
            errorBuilder: (c2, e2, s2) =>
                const Icon(Icons.pets_rounded, size: 80, color: Colors.white24),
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
        border:
            Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text('🔥', style: TextStyle(fontSize: 22)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              streakDays > 0 ? '$streakDays-day streak!' : 'No streak yet',
              style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold),
            ),
            Text(
              streakDays > 0
                  ? 'Keep logging every day to grow ${_nameOnly(budgyName)}!'
                  : 'Log a spend today to start your streak',
              style:
                  GoogleFonts.outfit(color: Colors.white38, fontSize: 12),
            ),
          ]),
        ),
        if (streakDays > 0)
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('×$streakDays',
                style: GoogleFonts.outfit(
                    color: Colors.orange,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
          ),
      ]),
    );
  }

  Widget _buildEvolutionTimeline() {
    final stages = [
      GrowthStage.hatchling,
      GrowthStage.growing,
      GrowthStage.thriving,
      GrowthStage.evolved
    ];
    final labels = ['Hatchling', 'Growing', 'Thriving', 'Evolved'];
    final milestones = ['Day 0', 'Day 7', 'Day 30', 'Day 180'];
    int currentIdx = stages.indexOf(growthStage);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Evolution',
              style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: List.generate(stages.length * 2 - 1, (i) {
              if (i.isOdd) {
                bool lineActive = i ~/ 2 < currentIdx;
                return Expanded(
                  child: Container(
                    height: 2,
                    color: lineActive
                        ? const Color(0xFF5B9B6B)
                        : Colors.white12,
                  ),
                );
              }
              int idx = i ~/ 2;
              bool active = idx <= currentIdx;
              bool current = idx == currentIdx;
              return Column(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: current
                          ? const Color(0xFF5B9B6B)
                          : active
                              ? const Color(0xFF5B9B6B).withOpacity(0.35)
                              : Colors.white12,
                      shape: BoxShape.circle,
                      border: current
                          ? Border.all(color: Colors.white, width: 2)
                          : null,
                    ),
                    child: Icon(
                      current
                          ? Icons.star_rounded
                          : active
                              ? Icons.check_rounded
                              : Icons.circle_outlined,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(labels[idx],
                      style: GoogleFonts.outfit(
                          color: current ? Colors.white : Colors.white38,
                          fontSize: 9,
                          fontWeight: current
                              ? FontWeight.bold
                              : FontWeight.normal)),
                  Text(milestones[idx],
                      style: GoogleFonts.outfit(
                          color: Colors.white24, fontSize: 8)),
                ],
              );
            }),
          ),
          const SizedBox(height: 12),
          Text(_nextStageHint(currentIdx),
              style:
                  GoogleFonts.outfit(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }

  String _nextStageHint(int idx) {
    if (idx == 0) return 'Log daily for 7 days → Growing stage';
    if (idx == 1) return 'Keep the streak going! 30 days → Thriving';
    if (idx == 2) return 'Almost there! 180 days → Fully Evolved';
    return 'Maximum evolution reached 🌟 You\'re legendary!';
  }

  Widget _buildTraitsCard() {
    List<String> traits = _traitsForStage(growthStage, streakDays);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B24),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Traits',
              style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: traits
                .map((t) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color:
                            const Color(0xFF4A6B53).withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFF4A6B53).withOpacity(0.45),
                            width: 1),
                      ),
                      child: Text(t,
                          style: GoogleFonts.outfit(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  List<String> _traitsForStage(GrowthStage stage, int streak) {
    List<String> t = ['Budget Buddy'];
    if (streak >= 3) t.add('Consistent');
    if (streak >= 7) t.add('Disciplined');
    if (streak >= 14) t.add('Streak Master');
    if (stage.index >= GrowthStage.growing.index) t.add('Growing Strong');
    if (stage.index >= GrowthStage.thriving.index) t.add('Thriving');
    if (stage == GrowthStage.evolved) t.add('Fully Evolved 🌟');
    return t;
  }

  Widget _buildActionsRow(BuildContext context) {
    return Row(children: [
      Expanded(
          child: _actionBtn(
              context,
              Icons.checkroom_rounded,
              'Wardrobe',
              const Color(0xFF6B5B95),
              () => _showWardrobeSheet(context))),
      const SizedBox(width: 10),
      Expanded(
          child: _actionBtn(
              context,
              Icons.emoji_events_rounded,
              'Achievements',
              const Color(0xFFB85328),
              () => _showAchievementsSheet(context))),
    ]);
  }

  Widget _actionBtn(BuildContext context, IconData icon, String label,
      Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color.withOpacity(0.13),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(label,
              style: GoogleFonts.outfit(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  void _showWardrobeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wardrobe',
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Unlock items by reaching milestones',
                style:
                    GoogleFonts.outfit(color: Colors.white38, fontSize: 12)),
            const SizedBox(height: 20),
            _wardrobeItem('🧣', 'Cozy Scarf', 'Unlock at 7-day streak',
                streakDays >= 7),
            _wardrobeItem(
                '🎩',
                'Mini Hat',
                'Unlock at Growing stage',
                growthStage.index >= GrowthStage.growing.index),
            _wardrobeItem(
                '✨',
                'Amber Aura',
                'Unlock at Thriving stage',
                growthStage.index >= GrowthStage.thriving.index),
          ],
        ),
      ),
    );
  }

  Widget _wardrobeItem(
      String emoji, String name, String hint, bool unlocked) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unlocked
            ? const Color(0xFF4A6B53).withOpacity(0.14)
            : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: unlocked
                ? const Color(0xFF4A6B53).withOpacity(0.4)
                : Colors.white.withOpacity(0.07)),
      ),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                style: GoogleFonts.outfit(
                    color: unlocked ? Colors.white : Colors.white38,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
            Text(hint,
                style:
                    GoogleFonts.outfit(color: Colors.white30, fontSize: 11)),
          ]),
        ),
        Icon(
            unlocked
                ? Icons.check_circle_rounded
                : Icons.lock_outline_rounded,
            color: unlocked ? const Color(0xFF5B9B6B) : Colors.white24,
            size: 20),
      ]),
    );
  }

  void _showAchievementsSheet(BuildContext context) {
    final achievements = [
      {'icon': '🥚', 'title': 'First Hatch', 'desc': 'Hatched your first Budgy', 'done': true},
      {'icon': '📝', 'title': 'First Log', 'desc': 'Logged your first expense', 'done': streakDays > 0},
      {'icon': '🔥', 'title': '7-Day Streak', 'desc': '7 consecutive days logged', 'done': streakDays >= 7},
      {'icon': '🌱', 'title': 'Growing Strong', 'desc': 'Reached Growing stage', 'done': growthStage.index >= GrowthStage.growing.index},
      {'icon': '🌟', 'title': 'Thriving', 'desc': 'Reached Thriving stage', 'done': growthStage.index >= GrowthStage.thriving.index},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1F28),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Text('Achievements',
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            Text(
                '${achievements.where((a) => a['done'] == true).length}/${achievements.length} unlocked',
                style:
                    GoogleFonts.outfit(color: Colors.white38, fontSize: 12)),
            const SizedBox(height: 16),
            ...achievements.map((a) {
              bool done = a['done'] == true;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: done
                      ? const Color(0xFFB85328).withOpacity(0.10)
                      : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: done
                          ? const Color(0xFFB85328).withOpacity(0.28)
                          : Colors.white.withOpacity(0.06)),
                ),
                child: Row(children: [
                  Text(a['icon'] as String,
                      style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a['title'] as String,
                              style: GoogleFonts.outfit(
                                  color:
                                      done ? Colors.white : Colors.white38,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13)),
                          Text(a['desc'] as String,
                              style: GoogleFonts.outfit(
                                  color: Colors.white30, fontSize: 11)),
                        ]),
                  ),
                  if (done)
                    const Icon(Icons.check_circle_rounded,
                        color: Color(0xFFB85328), size: 20),
                ]),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _nameOnly(String fullName) {
    // "Classic Ember Budgy (Kiwi)" → "Kiwi", or just the full name
    final match = RegExp(r'\((.+)\)').firstMatch(fullName);
    return match != null ? match.group(1)! : fullName.split(' ').first;
  }
}

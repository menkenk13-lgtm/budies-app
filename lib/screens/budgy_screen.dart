import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../helpers.dart';

class BudgyScreenView extends StatefulWidget {
  final String budgyName;
  final String hatchedAsset;

  const BudgyScreenView({
    super.key,
    required this.budgyName,
    required this.hatchedAsset,
  });

  @override
  State<BudgyScreenView> createState() => _BudgyScreenViewState();
}

class _BudgyScreenViewState extends State<BudgyScreenView> {
  bool _isMopey = false;

  void _showWardrobeModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFDF7),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Budgy Wardrobe', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF3E2723))),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildWardrobeItem('Cozy Scarf', true),
                  _buildWardrobeItem('Mini Hat', false),
                  _buildWardrobeItem('Amber Aura', true),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWardrobeItem(String name, bool isUnlocked) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isUnlocked ? const Color(0xFFFAF5EB) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isUnlocked ? const Color(0xFFE29D47) : Colors.grey.shade400),
      ),
      child: Column(
        children: [
          Icon(isUnlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded, color: isUnlocked ? const Color(0xFF4A6B53) : Colors.grey),
          const SizedBox(height: 6),
          Text(name, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: isUnlocked ? const Color(0xFF3E2723) : Colors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String statusText = _isMopey
        ? '${widget.budgyName} is a little sleepy — log something to wake them up!'
        : '${widget.budgyName} the Budgy is thriving in Haven';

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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Budgy Companion', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFFFFFDF7))),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE29D47)),
                        onPressed: _showWardrobeModal,
                        icon: const Icon(Icons.checkroom_rounded, color: Colors.white, size: 18),
                        label: Text('Wardrobe', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDF7).withOpacity(0.94),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xFFE8DFD0), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                statusText,
                                style: GoogleFonts.outfit(
                                  color: _isMopey ? const Color(0xFFD96B43) : const Color(0xFF3E2723),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _isMopey = !_isMopey),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAF5EB),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _isMopey ? 'Sleepy' : 'Awake',
                                  style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFF8D6E63)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 180,
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Positioned(
                                bottom: 6,
                                child: Container(
                                  width: 130,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(100),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.35),
                                        blurRadius: 12,
                                        spreadRadius: 3,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Opacity(
                                opacity: _isMopey ? 0.6 : 1.0,
                                child: buildAssetImage(
                                  widget.hatchedAsset,
                                  height: 170,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildTraitRibbon('Calm & Steady'),
                            const SizedBox(width: 8),
                            _buildTraitRibbon('Coffee Guardian'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTraitRibbon(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE29D47).withOpacity(0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE29D47), width: 1.2),
      ),
      child: Text(
        label,
        style: GoogleFonts.outfit(color: const Color(0xFFB85328), fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

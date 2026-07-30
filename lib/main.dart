import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/onboarding_screen.dart';

void main() {
  runApp(const BudgiesApp());
}

class BudgiesApp extends StatelessWidget {
  const BudgiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Budgies',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF14151C),
        textTheme: GoogleFonts.outfitTextTheme(),
      ),
      builder: (context, child) {
        return Container(
          color: const Color(0xFF14151C),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: child,
              ),
            ),
          ),
        );
      },
      home: const OnboardingStoryScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models.dart';
import 'services/storage_service.dart';
import 'screens/onboarding_screen.dart';
import 'main_navigation_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BudgiesApp());
}

class BudgiesApp extends StatefulWidget {
  const BudgiesApp({super.key});

  @override
  State<BudgiesApp> createState() => _BudgiesAppState();
}

class _BudgiesAppState extends State<BudgiesApp> {
  late final Future<AppStateData?> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = StorageService.loadState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Haven - Budgies',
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
      home: FutureBuilder<AppStateData?>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              backgroundColor: Color(0xFF14151C),
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF5B9B6B)),
              ),
            );
          }
          final saved = snapshot.data;
          if (saved != null && saved.hasCompletedOnboarding) {
            return BudgiesMainNavigationShell(initialState: saved);
          }
          return const OnboardingStoryScreen();
        },
      ),
    );
  }
}

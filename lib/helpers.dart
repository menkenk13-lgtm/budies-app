import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildAssetImage(
  String path, {
  double? height,
  double? width,
  BoxFit fit = BoxFit.contain,
}) {
  String cleanName = path;
  if (cleanName.startsWith('assets/')) {
    cleanName = cleanName.substring(7);
  }
  if (cleanName.contains('.')) {
    cleanName = cleanName.substring(0, cleanName.lastIndexOf('.'));
  }

  String withSpaces = cleanName.replaceAll('_', ' ');
  String withUnderscores = cleanName.replaceAll(' ', '_');

  List<String> candidates = [
    'assets/$cleanName.png',
    'assets/$cleanName.jpeg',
    'assets/$cleanName.jpg',
    'assets/$withSpaces.png',
    'assets/$withSpaces.jpeg',
    'assets/$withSpaces.jpg',
    'assets/$withUnderscores.png',
    'assets/$withUnderscores.jpeg',
    'assets/$withUnderscores.jpg',
  ];

  return _tryLoadCandidates(candidates, 0, height, width, fit);
}

Widget _tryLoadCandidates(
  List<String> candidates,
  int index,
  double? height,
  double? width,
  BoxFit fit,
) {
  if (index >= candidates.length) {
    return Container(color: Colors.transparent);
  }
  return Image.asset(
    candidates[index],
    height: height,
    width: width,
    fit: fit,
    errorBuilder: (context, error, stackTrace) {
      return _tryLoadCandidates(candidates, index + 1, height, width, fit);
    },
  );
}

void showInfoExplainerDialog(BuildContext context, String title, String description) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFFFFFDF7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        title,
        style: GoogleFonts.outfit(
          color: const Color(0xFFB85328),
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      content: Text(
        description,
        style: GoogleFonts.outfit(
          color: const Color(0xFF3E2723),
          fontSize: 13,
          height: 1.4,
        ),
      ),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4A6B53),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Understood',
            style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildAssetImage(String assetPath, {double? width, double? height, BoxFit? fit}) {
  return Image.asset(
    assetPath,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (context, error, stackTrace) {
      return Container(width: width, height: height, color: Colors.transparent);
    },
  );
}

void showInfoExplainerDialog(BuildContext context, String title, String description) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF1E1F28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(title, style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      content: Text(description, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Got it', style: GoogleFonts.outfit(color: const Color(0xFF5B9B6B), fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
}

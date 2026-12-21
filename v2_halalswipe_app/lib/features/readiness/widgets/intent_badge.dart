import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Small "Verified Intent" pill shown on profiles that pass every intent check.
class IntentBadge extends StatelessWidget {
  final bool compact;

  const IntentBadge({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 10, vertical: compact ? 3 : 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFF5C451), Color(0xFFE09B1A)]),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_rounded, size: compact ? 11 : 14, color: const Color(0xFF4A2F00)),
          const SizedBox(width: 4),
          Text(
            'Verified Intent',
            style: GoogleFonts.inter(
              fontSize: compact ? 9.5 : 11.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF4A2F00),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';

class EndConnectionDialog extends StatefulWidget {
  final Function(String reason) onConfirmEnd;

  const EndConnectionDialog({super.key, required this.onConfirmEnd});

  static Future<void> show(BuildContext context, {required Function(String reason) onConfirmEnd}) {
    return showDialog(
      context: context,
      builder: (context) => EndConnectionDialog(onConfirmEnd: onConfirmEnd),
    );
  }

  @override
  State<EndConnectionDialog> createState() => _EndConnectionDialogState();
}

class _EndConnectionDialogState extends State<EndConnectionDialog> {
  final List<String> _reasons = [
    'Not compatible',
    'Timing isn\'t right',
    'Different marriage goals',
    'Communication concerns',
    'Prefer not to say',
    'Other',
  ];

  String _selectedReason = 'Prefer not to say';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFDE8EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.close_rounded, color: AppColors.primaryBurgundy, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'End Connection',
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Concluding this connection will close the active Nikah Roadmap. Please select an optional private reason for your own records.',
              style: GoogleFonts.inter(
                fontSize: 13.5,
                color: AppColors.mutedText,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF2F4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFF5D6DE)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_rounded, color: AppColors.rosePink, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Your reason will strictly remain private and will not be shared with the other user.',
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBurgundy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ..._reasons.map((reason) {
              final isSelected = _selectedReason == reason;
              return RadioListTile<String>(
                value: reason,
                groupValue: _selectedReason,
                activeColor: AppColors.primaryBurgundy,
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  reason,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? AppColors.darkText : AppColors.mutedText,
                  ),
                ),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedReason = val);
                },
              );
            }),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Keep Connection',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedText,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            widget.onConfirmEnd(_selectedReason);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF991B1B), // Crimson red
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
          child: Text(
            'End Respectfully',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

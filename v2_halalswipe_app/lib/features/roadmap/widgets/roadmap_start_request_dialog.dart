import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/safe_image.dart';
import '../controller/roadmap_controller.dart';
import '../page/roadmap_journey_page.dart';

class RoadmapStartRequestDialog extends StatefulWidget {
  final String matchId;
  final String initiatorId;
  final String initiatorName;
  final String initiatorPhoto;

  const RoadmapStartRequestDialog({
    super.key,
    required this.matchId,
    required this.initiatorId,
    required this.initiatorName,
    required this.initiatorPhoto,
  });

  static final Set<String> _openMatchIds = {};

  static Future<void> show(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    final String matchId = data['matchId']?.toString() ?? '';
    if (matchId.isEmpty || _openMatchIds.contains(matchId)) return;
    _openMatchIds.add(matchId);

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => RoadmapStartRequestDialog(
          matchId: matchId,
          initiatorId: data['initiatorId']?.toString() ?? '',
          initiatorName: data['initiatorName']?.toString() ?? 'Your Match',
          initiatorPhoto: data['initiatorPhoto']?.toString() ?? '',
        ),
      );
    } finally {
      _openMatchIds.remove(matchId);
    }
  }

  @override
  State<RoadmapStartRequestDialog> createState() =>
      _RoadmapStartRequestDialogState();
}

class _RoadmapStartRequestDialogState extends State<RoadmapStartRequestDialog> {
  bool _isSubmitting = false;

  Future<void> _respond(bool accept) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final controller = RoadmapController();
    final res = await controller.respondRoadmapStart(widget.matchId, accept: accept);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!res.success) {
      showRoadmapResultSnackBar(context, res);
      return;
    }

    Navigator.of(context).pop();
    showRoadmapResultSnackBar(context, res);

    if (accept) {
      controller.activateSeriousConnection(
        connectionId: widget.matchId,
        partnerId: widget.initiatorId,
        partnerName: widget.initiatorName,
        partnerPhoto: widget.initiatorPhoto,
      );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RoadmapJourneyPage(connectionId: widget.matchId),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      title: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFDE8EF),
            ),
            child: ClipOval(
              child: SafeImage.networkOrFile(
                widget.initiatorPhoto,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Nikah Roadmap Invitation',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryBurgundy,
            ),
          ),
        ],
      ),
      content: Text(
        '${widget.initiatorName} would like to begin the 7-Stage Nikah Roadmap with you. Would you like to start together?',
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.darkText,
          height: 1.45,
        ),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isSubmitting ? null : () => _respond(false),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Not Now',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedText,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : () => _respond(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBurgundy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Accept & Start',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

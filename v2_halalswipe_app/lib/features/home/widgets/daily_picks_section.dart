import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/safe_image.dart';
import '../../profile_detail/page/profile_detail_page.dart';
import '../../readiness/widgets/intent_badge.dart';
import '../controller/home_controller.dart';

/// "Today's Picks": the 3-5 curated profiles for the day. Dealbreakers are already enforced
/// by the backend, so everything shown here is eligible.
class DailyPicksSection extends StatelessWidget {
  final List<MatchProfile> matches;

  const DailyPicksSection({super.key, required this.matches});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(color: Color(0xFFFDE8EF), shape: BoxShape.circle),
                child: const Icon(Icons.auto_awesome, color: Color(0xFF6E0D2A), size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                "Today's Picks",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2C141C),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
          child: Text(
            'Hand-picked for you today. They respect your dealbreakers.',
            style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF7A6B71)),
          ),
        ),
        SizedBox(
          height: 250,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: matches.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _PickCard(profile: matches[i]),
          ),
        ),
      ],
    );
  }
}

class _PickCard extends StatelessWidget {
  final MatchProfile profile;

  const _PickCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final topReason = profile.compatibilityReasons
        .where((r) => r.status == 'strong')
        .map((r) => r.note)
        .firstOrNull;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProfileDetailPage(profile: profile)),
      ),
      child: Container(
        width: 170,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF5E0B25).withValues(alpha: 0.14),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              SafeImage.networkOrFile(
                profile.imageUrl,
                fit: BoxFit.cover,
                fallbackWidget: Container(color: const Color(0xFFE5D5DB)),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC2C0A14)],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${profile.matchPercentage}% Match',
                    style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w800, color: const Color(0xFF6E0D2A)),
                  ),
                ),
              ),
              if (profile.verifiedIntent)
                const Positioned(top: 10, right: 10, child: IntentBadge(compact: true)),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${profile.name}, ${profile.age}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    if (topReason != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        topReason,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 11, color: Colors.white.withValues(alpha: 0.9)),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/service_locator.dart';
import '../../home/controller/home_controller.dart';
import '../../messages/data/matching_repository.dart';

/// "Why X% match?" breakdown + tailored conversation starters.
/// Uses data already on the profile (daily picks) or fetches it from the backend.
class MatchInsightsSection extends StatefulWidget {
  final MatchProfile profile;

  const MatchInsightsSection({super.key, required this.profile});

  @override
  State<MatchInsightsSection> createState() => _MatchInsightsSectionState();
}

class _MatchInsightsSectionState extends State<MatchInsightsSection> {
  List<CompatibilityReason> _reasons = const [];
  List<String> _starters = const [];
  int? _score;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _reasons = widget.profile.compatibilityReasons;
    _starters = widget.profile.conversationStarters;
    if (_reasons.isEmpty || _starters.isEmpty) _fetch();
  }

  Future<void> _fetch() async {
    final id = widget.profile.userId.isNotEmpty ? widget.profile.userId : widget.profile.id;
    if (id.isEmpty) return;
    setState(() => _loading = true);
    try {
      final res = await MatchingRepository(ServiceLocator.networkCaller).getMatchInsights(id);
      if (res.isSuccess && res.data != null && mounted) {
        final data = res.data!['data'] ?? res.data!;
        setState(() {
          _score = (data['compatibilityScore'] as num?)?.toInt();
          _reasons = (data['compatibilityReasons'] as List? ?? [])
              .whereType<Map>()
              .map((e) => CompatibilityReason.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          _starters = (data['conversationStarters'] as List? ?? []).map((e) => e.toString()).toList();
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Color _statusColor(String s) =>
      s == 'strong' ? const Color(0xFF10B981) : (s == 'partial' ? const Color(0xFFF59E0B) : const Color(0xFFE11D48));

  @override
  Widget build(BuildContext context) {
    if (_loading && _reasons.isEmpty && _starters.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }
    if (_reasons.isEmpty && _starters.isEmpty) return const SizedBox.shrink();

    final score = _score ?? widget.profile.matchPercentage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, color: Color(0xFF8C1436), size: 19),
            const SizedBox(width: 8),
            Text(
              'Why $score% match?',
              style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._reasons.map(
          (r) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 5),
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(color: _statusColor(r.status), shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${r.label}  ·  ${r.points.toStringAsFixed(r.points % 1 == 0 ? 0 : 1)}/${r.max.toStringAsFixed(0)}',
                        style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 2),
                      Text(r.note, style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF64748B))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_starters.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF8C1436), size: 19),
              const SizedBox(width: 8),
              Text(
                'Conversation starters',
                style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ..._starters.map(
            (t) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF2F5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF6D5DE)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(t, style: GoogleFonts.inter(fontSize: 13.5, height: 1.4, color: const Color(0xFF2C141C))),
                  ),
                  IconButton(
                    tooltip: 'Copy',
                    icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF8C1436)),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: t));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copied. Paste it in the chat after you match.'),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/utils/app_colors.dart';

/// Shows how the couple's compatibility has moved, and WHY: per-topic changes,
/// warnings for direct conflicts, and a short plain-language summary.
class CompatibilityJourneyCard extends StatefulWidget {
  final String connectionId;

  const CompatibilityJourneyCard({super.key, required this.connectionId});

  @override
  State<CompatibilityJourneyCard> createState() => _CompatibilityJourneyCardState();
}

class _CompatibilityJourneyCardState extends State<CompatibilityJourneyCard> {
  bool _loading = true;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ServiceLocator.networkCaller.getRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapCompatibility(widget.connectionId),
      );
      if (res.isSuccess && res.data != null) {
        _data = Map<String, dynamic>.from(res.data!['data'] ?? res.data!);
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Color _deltaColor(num d) => d > 0 ? const Color(0xFF059669) : (d < 0 ? const Color(0xFFE11D48) : AppColors.mutedText);

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }
    final d = _data;
    if (d == null) return const SizedBox.shrink();

    final current = (d['currentScore'] as num?)?.toInt();
    final base = (d['baseScore'] as num?)?.toInt();
    final history = (d['history'] as List? ?? []).whereType<Map>().toList();
    final latest = d['latest'] is Map ? Map<String, dynamic>.from(d['latest']) : null;
    final changes = (latest?['changes'] as List? ?? []).whereType<Map>().toList();
    final warnings = (latest?['warnings'] as List? ?? []).map((e) => e.toString()).toList();
    final topics = (d['topics'] as List? ?? []).whereType<Map>().toList();
    final answered = d['answeredTopics'] ?? 0;
    final total = d['totalTopics'] ?? 8;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.trending_up_rounded, color: AppColors.primaryBurgundy, size: 20),
            const SizedBox(width: 8),
            Text('Compatibility Journey',
                style: GoogleFonts.inter(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.darkText)),
          ]),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(current != null ? '$current%' : '--',
                style: GoogleFonts.inter(fontSize: 34, fontWeight: FontWeight.w800, color: AppColors.primaryBurgundy)),
            const SizedBox(width: 10),
            if (latest != null && (latest['delta'] as num? ?? 0) != 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${(latest['previousScore'] as num?)?.toInt()}% → ${(latest['newScore'] as num?)?.toInt()}%  '
                  '(${(latest['delta'] as num) > 0 ? '+' : ''}${latest['delta']})',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: _deltaColor(latest['delta'] as num)),
                ),
              ),
          ]),
          Text(
            base != null
                ? 'Started at $base% from your profiles. $answered of $total topics answered by both of you.'
                : '$answered of $total topics answered by both of you.',
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
          ),

          // History bars
          if (history.length > 1) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 46,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: history.map((h) {
                  final s = (h['score'] as num?)?.toDouble() ?? 0;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                        Text('${s.round()}', style: GoogleFonts.inter(fontSize: 9.5, color: AppColors.mutedText)),
                        const SizedBox(height: 2),
                        Container(
                          height: (s / 100) * 28,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBurgundy.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ]),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          // Why it changed
          if (latest != null) ...[
            const Divider(height: 24, color: Color(0xFFF1E6EA)),
            Text('Why your score changed',
                style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.darkText)),
            const SizedBox(height: 6),
            if ((latest['summary']?.toString() ?? '').isNotEmpty)
              Text(latest['summary'].toString(),
                  style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.darkText, height: 1.4)),
            const SizedBox(height: 8),
            ...changes.map((c) {
              final delta = (c['delta'] as num?) ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(delta > 0 ? Icons.arrow_upward_rounded : (delta < 0 ? Icons.arrow_downward_rounded : Icons.remove_rounded),
                      size: 16, color: _deltaColor(delta)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${c['title']}  ${delta > 0 ? '+' : ''}$delta',
                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: _deltaColor(delta))),
                      Text(c['note']?.toString() ?? '',
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText, height: 1.35)),
                    ]),
                  ),
                ]),
              );
            }),
            ...warnings.map((w) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFECDD3)),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFE11D48)),
                    const SizedBox(width: 6),
                    Expanded(child: Text(w, style: GoogleFonts.inter(fontSize: 12, height: 1.35, color: const Color(0xFF9F1239)))),
                  ]),
                )),
          ],

          // Per-topic status
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: topics.map((t) {
              final revealed = t['revealed'] == true;
              final label = t['label']?.toString();
              final color = revealed
                  ? (label == 'ALIGNED'
                      ? const Color(0xFF059669)
                      : label == 'CLOSE'
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFFE11D48))
                  : AppColors.mutedText;
              final status = revealed
                  ? (label == 'ALIGNED' ? 'Aligned' : label == 'CLOSE' ? 'Close' : label == 'DIFFERENT' ? 'Different' : 'Conflict')
                  : (t['myAnswered'] == true ? 'Waiting for partner' : 'Not answered');
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${t['title']}: $status',
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/utils/app_colors.dart';

/// Guided questions for one Stage 4 topic. Answers stay private until BOTH people have answered;
/// then the alignment is revealed and the compatibility score is recalculated.
class TopicQuestionsPage extends StatefulWidget {
  final String connectionId;
  final String topicKey;
  final String title;

  const TopicQuestionsPage({
    super.key,
    required this.connectionId,
    required this.topicKey,
    required this.title,
  });

  @override
  State<TopicQuestionsPage> createState() => _TopicQuestionsPageState();
}

class _TopicQuestionsPageState extends State<TopicQuestionsPage> {
  bool _loading = true;
  bool _submitting = false;
  bool _changed = false;
  String? _error;
  Map<String, dynamic>? _topic; // latest server view of this topic
  Map<String, dynamic>? _compat; // recalculation result when it just happened
  final Map<String, int> _answers = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ServiceLocator.networkCaller.getRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapTopicQuestions(widget.connectionId, widget.topicKey),
      );
      if (res.isSuccess && res.data != null) {
        _setTopic(Map<String, dynamic>.from(res.data!['data'] ?? res.data!));
      } else {
        _error = res.message ?? 'Could not load the questions';
      }
    } catch (_) {
      _error = 'Could not load the questions';
    }
    if (mounted) setState(() => _loading = false);
  }

  void _setTopic(Map<String, dynamic> t) {
    _topic = t;
    final mine = t['myAnswers'];
    _answers.clear();
    if (mine is Map) {
      mine.forEach((k, v) {
        if (v is num) _answers[k.toString()] = v.toInt();
      });
    }
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapTopicAnswers(widget.connectionId, widget.topicKey),
        body: {'answers': _answers},
      );
      if (res.isSuccess && res.data != null) {
        final data = Map<String, dynamic>.from(res.data!['data'] ?? res.data!);
        _changed = true;
        _compat = data['compatibility'] is Map ? Map<String, dynamic>.from(data['compatibility']) : null;
        _setTopic(Map<String, dynamic>.from(data['topic']));
      } else {
        _toast(res.message ?? 'Could not save your answers');
      }
    } catch (_) {
      _toast('Could not save your answers');
    }
    if (mounted) setState(() => _submitting = false);
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFCFAF9),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF0F172A), size: 20),
            onPressed: () => Navigator.of(context).pop(_changed),
          ),
          title: Text('${widget.title}: Guided Questions',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A))),
          centerTitle: true,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : _body(),
      ),
    );
  }

  Widget _body() {
    final t = _topic!;
    final questions = (t['questions'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final revealed = t['revealed'] == true;
    final myAnswered = t['myAnswered'] == true;
    final partnerAnswered = t['partnerAnswered'] == true;
    final allAnswered = questions.every((q) => _answers.containsKey(q['id']));
    final result = t['result'] is Map ? Map<String, dynamic>.from(t['result']) : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
      children: [
        // Privacy / state banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFFDF2F5), borderRadius: BorderRadius.circular(14)),
          child: Text(
            revealed
                ? 'You have both answered. Here is how your answers compare.'
                : myAnswered
                    ? 'Your answers are saved and private. They are revealed once your match has answered too.'
                    : partnerAnswered
                        ? 'Your match has already answered. Answer yours to see how you compare.'
                        : 'Your answers stay private until your match has answered as well.',
            style: GoogleFonts.inter(fontSize: 12.5, height: 1.4, color: AppColors.darkText),
          ),
        ),
        const SizedBox(height: 16),

        if (_compat != null && (_compat!['newScore'] != null)) _scoreChange(_compat!),

        if (revealed && result != null) ...[
          _alignmentHeader(result),
          const SizedBox(height: 10),
          ...(result['questions'] as List).whereType<Map>().map(_comparisonTile),
          const SizedBox(height: 16),
          Text('Edit your answers', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
        ],

        ...questions.map((q) => _questionCard(q)),
        const SizedBox(height: 8),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: (!allAnswered || _submitting) ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBurgundy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            ),
            child: _submitting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(myAnswered ? 'Update My Answers' : 'Save My Answers'),
          ),
        ),
      ],
    );
  }

  Widget _scoreChange(Map<String, dynamic> c) {
    final delta = (c['delta'] as num?) ?? 0;
    final color = delta > 0 ? const Color(0xFF059669) : (delta < 0 ? const Color(0xFFE11D48) : AppColors.mutedText);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Compatibility ${c['previousScore']}% → ${c['newScore']}%  (${delta > 0 ? '+' : ''}$delta)',
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
        if ((c['summary']?.toString() ?? '').isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(c['summary'].toString(), style: GoogleFonts.inter(fontSize: 12.5, height: 1.4, color: AppColors.darkText)),
        ],
        ...((c['warnings'] as List? ?? []).map((w) => Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('⚠ $w', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF9F1239), height: 1.35)),
            ))),
      ]),
    );
  }

  Widget _alignmentHeader(Map<String, dynamic> r) {
    final label = r['label']?.toString();
    final text = label == 'ALIGNED'
        ? 'Aligned'
        : label == 'CLOSE'
            ? 'Close'
            : label == 'DIFFERENT'
                ? 'Different views'
                : 'Conflict';
    final color = label == 'ALIGNED'
        ? const Color(0xFF059669)
        : label == 'CLOSE'
            ? const Color(0xFFF59E0B)
            : const Color(0xFFE11D48);
    return Row(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
        child: Text('$text · ${r['alignment']}%', style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: color)),
      ),
    ]);
  }

  Widget _comparisonTile(Map q) {
    final a = (q['alignment'] as num?)?.toInt() ?? 0;
    final color = a >= 85 ? const Color(0xFF059669) : (a >= 55 ? const Color(0xFFF59E0B) : const Color(0xFFE11D48));
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(q['text']?.toString() ?? '', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('You: ${q['mine']}', style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.darkText)),
        Text('Them: ${q['theirs']}', style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.darkText)),
      ]),
    );
  }

  Widget _questionCard(Map<String, dynamic> q) {
    final options = (q['options'] as List).map((e) => e.toString()).toList();
    final selected = _answers[q['id']];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(q['text']?.toString() ?? '', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, height: 1.35)),
        const SizedBox(height: 10),
        ...List.generate(options.length, (i) {
          final on = selected == i;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _answers[q['id'] as String] = i),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: on ? const Color(0xFFFDE8EF) : const Color(0xFFFCFAF9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: on ? AppColors.primaryBurgundy : const Color(0xFFF1E6EA), width: on ? 1.5 : 1),
                ),
                child: Row(children: [
                  Icon(on ? Icons.radio_button_checked : Icons.radio_button_off,
                      size: 18, color: on ? AppColors.primaryBurgundy : const Color(0xFFCBD5E1)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(options[i], style: GoogleFonts.inter(fontSize: 13, height: 1.3))),
                ]),
              ),
            ),
          );
        }),
      ]),
    );
  }
}

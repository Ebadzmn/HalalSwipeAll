import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/utils/app_colors.dart';
import '../data/readiness_repository.dart';
import '../widgets/intent_badge.dart';

const _burgundy = Color(0xFF6E0D2A);

/// Hub: readiness quiz result + Verified Intent badge checklist + intent statement.
class ReadinessPage extends StatefulWidget {
  const ReadinessPage({super.key});

  @override
  State<ReadinessPage> createState() => _ReadinessPageState();
}

class _ReadinessPageState extends State<ReadinessPage> {
  final _repo = ReadinessRepository(ServiceLocator.networkCaller);
  final _statement = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String? _error;
  Map<String, dynamic>? _readiness;
  Map<String, dynamic>? _badge;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _statement.dispose();
    super.dispose();
  }

  void _apply(Map<String, dynamic> data) {
    _readiness = Map<String, dynamic>.from(data['readiness'] ?? {});
    _badge = Map<String, dynamic>.from(data['intentBadge'] ?? {});
    if (_statement.text.isEmpty) _statement.text = _badge?['intentStatement']?.toString() ?? '';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _repo.getStatus();
      if (res.isSuccess && res.data != null) {
        _apply(Map<String, dynamic>.from(res.data!['data'] ?? res.data!));
      } else {
        _error = res.message ?? 'Could not load your readiness status';
      }
    } catch (_) {
      _error = 'Could not load your readiness status';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveStatement() async {
    final text = _statement.text.trim();
    if (text.length < 30) {
      _toast('Please write at least 30 characters');
      return;
    }
    setState(() => _saving = true);
    final res = await _repo.saveIntentStatement(text);
    if (res.isSuccess && res.data != null) {
      _apply(Map<String, dynamic>.from(res.data!['data'] ?? res.data!));
      _toast('Statement saved');
    } else {
      _toast(res.message ?? 'Could not save');
    }
    if (mounted) setState(() => _saving = false);
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m), behavior: SnackBarBehavior.floating),
      );

  Future<void> _startQuiz() async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ReadinessQuizPage()),
    );
    if (done == true) _load();
  }

  String _levelTitle(String? level) => switch (level) {
        'READY' => 'Ready',
        'GETTING_READY' => 'Getting Ready',
        'EXPLORING' => 'Exploring',
        _ => 'Not taken yet',
      };

  Color _levelColor(String? level) => switch (level) {
        'READY' => const Color(0xFF10B981),
        'GETTING_READY' => const Color(0xFFF59E0B),
        'EXPLORING' => const Color(0xFFE11D48),
        _ => const Color(0xFF94A3B8),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF0F172A), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Readiness & Intent',
            style: GoogleFonts.inter(color: const Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ]),
                )
              : RefreshIndicator(onRefresh: _load, child: _content()),
    );
  }

  Widget _content() {
    final r = _readiness ?? {};
    final b = _badge ?? {};
    final taken = r['taken'] == true;
    final level = r['level']?.toString();
    final checks = (b['checks'] as List? ?? []).whereType<Map>().toList();
    final verified = b['verified'] == true;
    final categories = (r['categories'] as List? ?? []).whereType<Map>().toList();
    final advice = (r['advice'] as List? ?? []).whereType<Map>().toList();
    final nextRetake = DateTime.tryParse(r['nextRetakeAt']?.toString() ?? '');
    final canRetake = !taken || (nextRetake != null && DateTime.now().isAfter(nextRetake));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: [
        // Readiness card
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.psychology_alt_outlined, color: _burgundy),
                const SizedBox(width: 8),
                Text('Marriage Readiness', style: _h()),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _levelColor(level).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(_levelTitle(level),
                      style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: _levelColor(level))),
                ),
                if (taken) ...[
                  const SizedBox(width: 12),
                  Text('${r['score']}/100', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                ],
              ]),
              if (taken) ...[
                const SizedBox(height: 14),
                ...categories.map((c) {
                  final score = (c['score'] as num?)?.toInt() ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${c['label']}  ·  $score%', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: score / 100,
                          minHeight: 7,
                          backgroundColor: const Color(0xFFF1E6EA),
                          color: score >= 70 ? const Color(0xFF10B981) : (score >= 40 ? const Color(0xFFF59E0B) : const Color(0xFFE11D48)),
                        ),
                      ),
                    ]),
                  );
                }),
                if (advice.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Where to grow', style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 6),
                  ...advice.map((a) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('• ${a['label']}: ${a['tip']}',
                            style: GoogleFonts.inter(fontSize: 12.5, height: 1.4, color: AppColors.mutedText)),
                      )),
                ],
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text('A short 12-question quiz to reflect on how prepared you feel for marriage. Your score stays private; only your level can contribute to your badge.',
                      style: GoogleFonts.inter(fontSize: 12.5, height: 1.4, color: AppColors.mutedText)),
                ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: canRetake ? _startQuiz : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _burgundy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: Text(!taken
                      ? 'Take the Quiz'
                      : canRetake
                          ? 'Retake the Quiz'
                          : 'Retake available ${nextRetake!.toLocal().toString().substring(0, 10)}'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Badge card
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.verified_outlined, color: _burgundy),
                const SizedBox(width: 8),
                Text('Verified Intent Badge', style: _h()),
                const Spacer(),
                if (verified) const IntentBadge(),
              ]),
              const SizedBox(height: 6),
              Text(
                verified
                    ? 'You have the badge. It shows on your profile and gives you a small boost in discovery.'
                    : 'Complete every step below to earn the badge. It is removed automatically if a step stops being true.',
                style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText, height: 1.4),
              ),
              const SizedBox(height: 12),
              ...checks.map((c) {
                final passed = c['passed'] == true;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(passed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        size: 20, color: passed ? const Color(0xFF10B981) : const Color(0xFFCBD5E1)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c['label']?.toString() ?? '', style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700)),
                        if (!passed)
                          Text(c['hint']?.toString() ?? '',
                              style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText, height: 1.35)),
                      ]),
                    ),
                  ]),
                );
              }),
              const SizedBox(height: 8),
              Text('Why are you ready for marriage?', style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 8),
              TextField(
                controller: _statement,
                maxLines: 4,
                maxLength: 600,
                decoration: InputDecoration(
                  hintText: 'In your own words, insha\'Allah...',
                  filled: true,
                  fillColor: const Color(0xFFFDF2F5),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _saving ? null : _saveStatement,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _burgundy,
                    side: const BorderSide(color: _burgundy),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: _saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Save Statement'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  TextStyle _h() => GoogleFonts.inter(fontSize: 16.5, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A));

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1E6EA)),
        ),
        child: child,
      );
}

/// One question per screen. Pops `true` once the quiz is submitted successfully.
class ReadinessQuizPage extends StatefulWidget {
  const ReadinessQuizPage({super.key});

  @override
  State<ReadinessQuizPage> createState() => _ReadinessQuizPageState();
}

class _ReadinessQuizPageState extends State<ReadinessQuizPage> {
  final _repo = ReadinessRepository(ServiceLocator.networkCaller);

  List<Map<String, dynamic>> _questions = [];
  final Map<String, int> _answers = {};
  int _index = 0;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final res = await _repo.getQuestions();
      if (res.isSuccess && res.data != null) {
        final data = Map<String, dynamic>.from(res.data!['data'] ?? res.data!);
        _questions = (data['questions'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } else {
        _error = res.message ?? 'Could not load the quiz';
      }
    } catch (_) {
      _error = 'Could not load the quiz';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final res = await _repo.submit(
      _answers.entries.map((e) => {'questionId': e.key, 'optionIndex': e.value}).toList(),
    );
    if (!mounted) return;
    if (res.isSuccess) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message ?? 'Could not submit the quiz'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_error != null || _questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error ?? 'No questions available')),
      );
    }

    final q = _questions[_index];
    final options = (q['options'] as List).map((e) => e.toString()).toList();
    final selected = _answers[q['id']];
    final isLast = _index == _questions.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: Text('Question ${_index + 1} of ${_questions.length}',
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A))),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (_index + 1) / _questions.length,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFF1E6EA),
                  color: _burgundy,
                ),
              ),
              const SizedBox(height: 22),
              Text(q['categoryLabel']?.toString().toUpperCase() ?? '',
                  style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w800, color: _burgundy, letterSpacing: 0.8)),
              const SizedBox(height: 8),
              Text(q['text']?.toString() ?? '',
                  style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, height: 1.3)),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.separated(
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final on = selected == i;
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => _answers[q['id'] as String] = i),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: on ? const Color(0xFFFDE8EF) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: on ? _burgundy : const Color(0xFFF1E6EA), width: on ? 1.6 : 1),
                        ),
                        child: Row(children: [
                          Icon(on ? Icons.radio_button_checked : Icons.radio_button_off,
                              color: on ? _burgundy : const Color(0xFFCBD5E1), size: 20),
                          const SizedBox(width: 12),
                          Expanded(child: Text(options[i], style: GoogleFonts.inter(fontSize: 14, height: 1.35))),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              Row(children: [
                if (_index > 0)
                  TextButton(onPressed: () => setState(() => _index--), child: const Text('Back')),
                const Spacer(),
                ElevatedButton(
                  onPressed: (selected == null || _submitting)
                      ? null
                      : () => isLast ? _submit() : setState(() => _index++),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _burgundy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: _submitting
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(isLast ? 'See My Result' : 'Next'),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

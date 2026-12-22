import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../controller/azura_controller.dart';

void _showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
  );
}

Widget _shareSwitch({
  required String title,
  required String subtitle,
  required bool value,
  required ValueChanged<bool>? onChanged,
}) {
  return SwitchListTile(
    contentPadding: EdgeInsets.zero,
    activeThumbColor: AppColors.primaryBurgundy,
    title: Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkText)),
    subtitle: Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText)),
    value: value,
    onChanged: onChanged,
  );
}

const _sharedFields = 'Prayer habit, marriage timeline, relocation and living preference. Never names or photos.';

/// Shown instead of the chat until the user agrees. Nothing is sent to the AI before that.
class AzuraConsentView extends StatefulWidget {
  final AzuraController controller;

  const AzuraConsentView({super.key, required this.controller});

  @override
  State<AzuraConsentView> createState() => _AzuraConsentViewState();
}

class _AzuraConsentViewState extends State<AzuraConsentView> {
  bool _shareMine = true;
  bool _shareMatch = true;
  bool _saving = false;

  Future<void> _agree() async {
    setState(() => _saving = true);
    final error = await widget.controller.updateSettings(
      consent: true,
      shareMyProfile: _shareMine,
      shareMatchProfile: _shareMatch,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) _showMessage(context, error);
  }

  Widget _point(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.primaryBurgundy),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text, style: GoogleFonts.inter(fontSize: 13, height: 1.4, color: AppColors.darkText)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Before you chat with Azura',
            style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.darkText),
          ),
          const SizedBox(height: 14),
          _point(Icons.auto_awesome, 'Azura is an AI. Your messages are sent to Google Gemini to write each reply.'),
          _point(Icons.badge_outlined,
              'We remove the name of the match you select. Please do not type phone numbers, addresses or other private details.'),
          _point(Icons.history_rounded, 'Conversations are saved to your account. You can delete them at any time.'),
          _point(Icons.menu_book_rounded, 'Azura can be wrong and does not give religious rulings.'),
          const Divider(height: 24),
          Text('Choose what Azura may use', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
          _shareSwitch(
            title: 'My profile details',
            subtitle: _sharedFields,
            value: _shareMine,
            onChanged: _saving ? null : (v) => setState(() => _shareMine = v),
          ),
          _shareSwitch(
            title: 'Details of a match I select',
            subtitle: _sharedFields,
            value: _shareMatch,
            onChanged: _saving ? null : (v) => setState(() => _shareMatch = v),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _saving ? null : _agree,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBurgundy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(_saving ? 'Saving...' : 'I agree, start chatting'),
          ),
        ],
      ),
    );
  }
}

/// Shown when the settings could not be loaded.
class AzuraSettingsErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AzuraSettingsErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center, style: GoogleFonts.inter(color: AppColors.mutedText)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

Future<bool> confirmAzuraAction(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(action, style: const TextStyle(color: AppColors.error)),
        ),
      ],
    ),
  );
  return ok == true;
}

Future<void> showAzuraPrivacySheet(BuildContext context, AzuraController controller) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _AzuraPrivacySheet(controller: controller),
  );
}

class _AzuraPrivacySheet extends StatefulWidget {
  final AzuraController controller;

  const _AzuraPrivacySheet({required this.controller});

  @override
  State<_AzuraPrivacySheet> createState() => _AzuraPrivacySheetState();
}

class _AzuraPrivacySheetState extends State<_AzuraPrivacySheet> {
  bool _busy = false;
  String? _status;

  Future<bool> _run(Future<String?> Function() action, {String? done}) async {
    setState(() {
      _busy = true;
      _status = null;
    });
    final error = await action();
    if (mounted) {
      setState(() {
        _busy = false;
        _status = error ?? done;
      });
    }
    return error == null;
  }

  Future<void> _deleteAll() async {
    final ok = await confirmAzuraAction(
      context,
      title: 'Delete all conversations?',
      body: 'Every Azura conversation saved to your account will be permanently deleted.',
      action: 'Delete all',
    );
    if (ok && mounted) await _run(widget.controller.deleteAllConversations, done: 'All conversations deleted.');
  }

  Future<void> _withdraw() async {
    final ok = await confirmAzuraAction(
      context,
      title: 'Withdraw consent?',
      body: 'Azura will stop working until you agree again. Saved conversations stay until you delete them.',
      action: 'Withdraw',
    );
    if (!ok || !mounted) return;
    final done = await _run(() => widget.controller.updateSettings(consent: false));
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.settings;
        if (s == null) return const SizedBox.shrink();
        final locked = _busy || widget.controller.isTyping;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Azura privacy',
                    style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                _shareSwitch(
                  title: 'Use my profile details',
                  subtitle: _sharedFields,
                  value: s.shareMyProfile,
                  onChanged:
                      locked ? null : (v) => _run(() => widget.controller.updateSettings(shareMyProfile: v)),
                ),
                _shareSwitch(
                  title: 'Use details of a match I select',
                  subtitle: _sharedFields,
                  value: s.shareMatchProfile,
                  onChanged:
                      locked ? null : (v) => _run(() => widget.controller.updateSettings(shareMatchProfile: v)),
                ),
                const Divider(),
                TextButton.icon(
                  onPressed: locked ? null : _deleteAll,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete all conversations'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                ),
                TextButton.icon(
                  onPressed: locked ? null : _withdraw,
                  icon: const Icon(Icons.block_rounded),
                  label: const Text('Withdraw consent'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                ),
                if (_status != null)
                  Text(_status!, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 12)),
              ],
            ),
          ),
        );
      },
    );
  }
}

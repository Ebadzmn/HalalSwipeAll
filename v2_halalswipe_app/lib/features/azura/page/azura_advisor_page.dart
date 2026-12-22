import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../../home/controller/home_controller.dart';
import '../controller/azura_controller.dart';
import '../models/azura_model.dart';
import '../widgets/azura_markdown.dart';
import '../widgets/azura_privacy_widgets.dart';

class AzuraAdvisorPage extends StatefulWidget {
  final bool showAppBar;
  final AzuraController? controller; // for tests

  const AzuraAdvisorPage({super.key, this.showAppBar = false, this.controller});

  @override
  State<AzuraAdvisorPage> createState() => _AzuraAdvisorPageState();
}

class _AzuraAdvisorPageState extends State<AzuraAdvisorPage> {
  late final AzuraController _controller;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final HomeController _homeController = HomeController();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AzuraController();
    _controller.addListener(_scrollToBottom);
    _controller.loadSettings();
  }

  @override
  void dispose() {
    _controller.removeListener(_scrollToBottom);
    if (widget.controller == null) _controller.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend() {
    final text = _textController.text;
    if (text.trim().isEmpty || _controller.isTyping || _controller.isLimitReached) return;
    _textController.clear();
    _controller.sendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: widget.showAppBar
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0.5,
              scrolledUnderElevation: 0,
              title: _buildAppBarTitle(),
              actions: [_buildActions(context, null), const SizedBox(width: 8)],
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            if (!widget.showAppBar) _buildEmbeddedHeader(context),

            Expanded(
              child: _buildGate(
                () => Column(
                  children: [
                    // Top Match Context Bar
                    _buildMatchSelectionBar(),

                    // Chat Messages list
                    Expanded(
                      child: ListenableBuilder(
                        listenable: _controller,
                        builder: (context, _) {
                          final messages = _controller.messages;
                          return ListView.builder(
                            controller: _scrollController,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            itemCount: messages.length + (_controller.isTyping ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == messages.length && _controller.isTyping) {
                                return _buildTypingIndicator();
                              }
                              final msg = messages[index];
                              return _buildMessageBubble(msg);
                            },
                          );
                        },
                      ),
                    ),

                    // Prompt Suggestions Chips
                    _buildPromptSuggestionsBar(),

                    _buildUsageLine(),

                    // Bottom Input Bar
                    _buildBottomInputBar(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBarTitle() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            gradient: AppColors.darkBurgundyGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: AppColors.primaryBurgundy.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 2)),
            ],
          ),
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      'Azura AI',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(8)),
                      child: Text(
                        'Halal Guard',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Neutral Premarital & Compatibility Advisor',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontSize: 11, color: AppColors.mutedText),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmbeddedHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.borderLight)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: _buildAppBarTitle()),
          _buildActions(context, 22),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, double? size) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_controller.hasConsented) ...[
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: AppColors.darkText, size: size),
              tooltip: 'Delete Conversation',
              onPressed: _controller.isTyping ? null : _confirmClearChat,
            ),
            IconButton(
              icon: Icon(Icons.privacy_tip_outlined, color: AppColors.darkText, size: size),
              tooltip: 'Azura Privacy',
              onPressed: () => showAzuraPrivacySheet(context, _controller),
            ),
          ],
          IconButton(
            icon: Icon(Icons.info_outline_rounded, color: AppColors.darkText, size: size),
            tooltip: 'About Azura',
            onPressed: () => _showAboutAzuraDialog(context),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearChat() async {
    final ok = await confirmAzuraAction(
      context,
      title: 'Delete this conversation?',
      body: 'It will be permanently deleted from your account and a new one will start.',
      action: 'Delete',
    );
    if (!ok) return;
    final error = await _controller.clearChat();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), behavior: SnackBarBehavior.floating));
    }
  }

  Widget _buildUsageLine() {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final usage = _controller.usage;
        if (usage == null) return const SizedBox.shrink();
        final reset = usage.resetsAt;
        final text = _controller.isLimitReached
            ? 'Daily limit reached.${reset == null ? '' : ' More messages at ${TimeOfDay.fromDateTime(reset).format(context)}.'}'
            : '${usage.remaining} of ${usage.limit} messages left today';
        return Container(
          width: double.infinity,
          color: Colors.white,
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 11, color: AppColors.mutedText),
          ),
        );
      },
    );
  }

  /// Consent, loading and error states replace the whole chat.
  Widget _buildGate(Widget Function() chat) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.hasConsented) return chat();
        if (_controller.settings != null) return AzuraConsentView(controller: _controller);
        final error = _controller.settingsError;
        if (error != null) return AzuraSettingsErrorView(message: error, onRetry: _controller.loadSettings);
        return const Center(child: CircularProgressIndicator(color: AppColors.primaryBurgundy));
      },
    );
  }

  Widget _buildMatchSelectionBar() {
    final profiles = _homeController.profiles;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final selected = _controller.selectedProfileForAnalysis;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.softBlush.withOpacity(0.5),
            border: Border(bottom: BorderSide(color: AppColors.borderLight.withOpacity(0.6))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.people_outline_rounded, size: 16, color: AppColors.primaryBurgundy),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Analyze with a Specific Match:',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBurgundy,
                      ),
                    ),
                  ),
                  if (selected != null)
                    InkWell(
                      onTap: () => _controller.clearSelectedProfile(),
                      child: Text(
                        'Clear selection',
                        style: GoogleFonts.inter(fontSize: 11, color: AppColors.rosePink, fontWeight: FontWeight.w500),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: profiles.map((p) {
                    final isCurrent = selected?.id == p.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            if (_controller.isTyping || _controller.isLimitReached) return;
                            if (isCurrent) {
                              _controller.clearSelectedProfile();
                            } else {
                              _controller.selectProfile(p);
                              _controller.sendMessage('Can you analyze my compatibility fit with ${p.name}?');
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isCurrent ? AppColors.primaryBurgundy : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isCurrent ? AppColors.primaryBurgundy : AppColors.borderLight,
                                width: 1.2,
                              ),
                              boxShadow: [
                                if (isCurrent)
                                  BoxShadow(
                                    color: AppColors.primaryBurgundy.withOpacity(0.25),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(radius: 12, backgroundImage: NetworkImage(p.imageUrl)),
                                const SizedBox(width: 7),
                                Text(
                                  p.name,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                                    color: isCurrent ? Colors.white : AppColors.darkText,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${p.matchPercentage}%',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isCurrent ? AppColors.softBlush : AppColors.rosePink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessageBubble(AzuraMessage msg) {
    final isUser = msg.role == AzuraRole.user;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(gradient: AppColors.darkBurgundyGradient, shape: BoxShape.circle),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 14),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? AppColors.primaryBurgundy : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: isUser ? null : Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    isUser ? TextSpan(text: msg.text) : azuraMarkdown(msg.text),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.45,
                      color: isUser ? Colors.white : AppColors.darkText,
                    ),
                  ),
                  if (!isUser && msg.actionSuggestions != null && msg.actionSuggestions!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: msg.actionSuggestions!.map((s) {
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _controller.sendMessage(s),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.softBlush,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.borderLight),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.touch_app_outlined, size: 12, color: AppColors.rosePink),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      s,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryBurgundy,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.rosePink.withOpacity(0.2),
              child: const Icon(Icons.person, size: 16, color: AppColors.primaryBurgundy),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: const BoxDecoration(gradient: AppColors.darkBurgundyGradient, shape: BoxShape.circle),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 14),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.rosePink),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Azura is reflecting...',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.mutedText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptSuggestionsBar() {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AzuraController.defaultPromptSuggestions.length,
        itemBuilder: (context, index) {
          final item = AzuraController.defaultPromptSuggestions[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _controller.sendMessage(item.prompt),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon, size: 14, color: AppColors.primaryBurgundy),
                      const SizedBox(width: 6),
                      Text(
                        item.title,
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.darkText),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.warmCream,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: TextField(
                  controller: _textController,
                  onSubmitted: (_) => _handleSend(),
                  style: GoogleFonts.inter(fontSize: 14, color: AppColors.darkText),
                  decoration: InputDecoration(
                    hintText: 'Ask Azura about compatibility, adab, or Nikah...',
                    hintStyle: GoogleFonts.inter(fontSize: 13, color: AppColors.mutedText.withOpacity(0.8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.pinkAccentGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: AppColors.rosePink.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white),
                onPressed: _handleSend,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutAzuraDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.primaryBurgundy),
            const SizedBox(width: 8),
            Text(
              'About Azura AI',
              style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.darkText),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Azura is HalalSwipe\'s neutral premarital advisor and compatibility companion.',
              style: GoogleFonts.inter(fontSize: 13, color: AppColors.darkText, height: 1.4),
            ),
            const SizedBox(height: 12),
            _buildDialogBullet(
              'Objective Compatibility',
              'Assesses alignments in Deen, lifestyle, and values without bias.',
            ),
            const SizedBox(height: 8),
            _buildDialogBullet(
              'Respectful Conversation',
              'Provides high-adab icebreakers and Stage 4 premarital discussion topics.',
            ),
            const SizedBox(height: 8),
            _buildDialogBullet(
              'Halal Safe Guard',
              'Never issues religious rulings (fatwa) or pressures matches to proceed.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Understood',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppColors.primaryBurgundy),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogBullet(String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '• ',
          style: TextStyle(color: AppColors.rosePink, fontWeight: FontWeight.bold),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.darkText),
              children: [
                TextSpan(
                  text: '$title: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: desc,
                  style: const TextStyle(color: AppColors.mutedText),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

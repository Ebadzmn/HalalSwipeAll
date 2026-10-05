import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/service_locator.dart';
import '../../home/controller/home_controller.dart';
import '../models/azura_model.dart';

class AzuraController extends ChangeNotifier {
  final List<AzuraMessage> _messages = [];
  bool _isTyping = false;
  String? _currentSessionId;
  MatchProfile? _selectedProfileForAnalysis;

  List<AzuraMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;
  String? get currentSessionId => _currentSessionId;
  MatchProfile? get selectedProfileForAnalysis => _selectedProfileForAnalysis;

  static const List<AzuraPromptSuggestion> defaultPromptSuggestions = [
    AzuraPromptSuggestion(
      title: 'Analyze Match Fit',
      prompt: 'Can you analyze my compatibility with my current matches based on Deen and lifestyle values?',
      icon: Icons.auto_awesome,
      category: AzuraCategory.compatibility,
    ),
    AzuraPromptSuggestion(
      title: 'Premarital Topics',
      prompt: 'What are the most crucial spiritual and financial questions to ask before involving our Walis?',
      icon: Icons.menu_book_rounded,
      category: AzuraCategory.deenAlignment,
    ),
    AzuraPromptSuggestion(
      title: 'Respectful Icebreakers',
      prompt: 'Suggest 3 polite, Islamic conversation starters for our first chat.',
      icon: Icons.chat_bubble_outline_rounded,
      category: AzuraCategory.icebreakers,
    ),
    AzuraPromptSuggestion(
      title: 'Involving the Wali',
      prompt: 'How do I politely suggest bringing her/his Wali into our conversation without rushing?',
      icon: Icons.supervisor_account_rounded,
      category: AzuraCategory.waliAdvice,
    ),
  ];

  AzuraController() {
    _initWelcome();
  }

  void _initWelcome() {
    _messages.add(
      AzuraMessage(
        id: 'welcome_msg',
        text: 'Assalamu Alaikum wa Rahmatullah! 🕊️\n\nI am **Azura**, your neutral premarital advisor and halal compatibility companion.\n\nI am here to help you reflect with wisdom, formulate respectful conversation starters, and navigate your Nikah Roadmap with adab.\n\n*Please remember: I offer supportive guidance and objective reflection, but I never make decisions for you or issue religious rulings (fatwas).*',
        role: AzuraRole.azura,
        timestamp: DateTime.now(),
        actionSuggestions: const [
          'Analyze Match Fit',
          'Respectful Icebreakers',
          'Involving the Wali',
        ],
      ),
    );
  }

  void selectProfile(MatchProfile profile) {
    _selectedProfileForAnalysis = profile;
    notifyListeners();
  }

  void clearSelectedProfile() {
    _selectedProfileForAnalysis = null;
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = AzuraMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text.trim(),
      role: AzuraRole.user,
      timestamp: DateTime.now(),
    );

    _messages.add(userMsg);
    _isTyping = true;
    notifyListeners();

    try {
      // 1. Try real backend API call
      final response = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.azuraAsk,
        body: {
          'prompt': text.trim(),
          if (_currentSessionId != null) 'sessionId': _currentSessionId,
          if (_selectedProfileForAnalysis != null) 'targetProfileId': _selectedProfileForAnalysis!.id,
        },
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        _currentSessionId = data['sessionId'] as String?;
        final replyText = data['response'] as String? ?? 'Assalamu Alaikum. How can I assist you further?';
        final suggestions = (data['actionSuggestions'] as List<dynamic>?)?.map((e) => e.toString()).toList();

        final botMsg = AzuraMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: replyText,
          role: AzuraRole.azura,
          timestamp: DateTime.now(),
          actionSuggestions: suggestions,
        );
        _messages.add(botMsg);
      } else {
        // Fallback to local generator
        final reply = _generateFallbackResponse(text.trim());
        _messages.add(reply);
      }
    } catch (_) {
      // Fallback in case of network unavailability
      final reply = _generateFallbackResponse(text.trim());
      _messages.add(reply);
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }

  AzuraMessage _generateFallbackResponse(String input) {
    final lower = input.toLowerCase();

    if (lower.contains('analyze') || lower.contains('fit') || lower.contains('compatibility')) {
      final p = _selectedProfileForAnalysis;
      if (p != null) {
        return AzuraMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: '✨ **Compatibility Reflection with ${p.name} (${p.matchPercentage}% Match)**\n\n'
              '• **Deen & Salah**: Both of you value daily prayers (${p.prayerHabit}). This offers a strong foundation for spiritual barakah.\n'
              '• **Timeline**: ${p.name}\'s expected timeline is *"${p.marriageTimeline}"*. Aligning your personal readiness early ensures no false expectations.\n'
              '• **Living & Relocation**: ${p.livingPreference}, and ${p.relocation}.\n\n'
              '**Azura\'s Neutral Recommendation:**\n'
              'Consider opening your next discussion around long-term career aspirations and family values to see if your day-to-day visions complement each other.',
          role: AzuraRole.azura,
          timestamp: DateTime.now(),
          actionSuggestions: [
            'Suggest questions for ${p.name}',
            'How to involve Wali early?',
          ],
        );
      } else {
        return AzuraMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: '✨ **Halal Match Compatibility Analysis**\n\n'
              'When looking for a life partner in Islam, the Prophet (ﷺ) reminded us to prioritize **Deen and good character**.\n\n'
              'Key alignment pillars to evaluate:\n'
              '1. **Core Deen**: Consistency in daily Fardh Salah, Quran recitation, and Halal livelihood.\n'
              '2. **Life Visions**: Expectations around in-laws, living arrangements, and children\'s upbringing.\n'
              '3. **Communication**: Mutual gentleness (rifq) and ability to navigate differences with adab.\n\n'
              'Tap any profile from the header chip above to analyze specific compatibility!',
          role: AzuraRole.azura,
          timestamp: DateTime.now(),
          actionSuggestions: const [
            'Premarital financial questions',
            'Family involvement advice',
          ],
        );
      }
    } else if (lower.contains('icebreaker') || lower.contains('starter') || lower.contains('first chat') || lower.contains('hello')) {
      return AzuraMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '🌱 **3 Respectful Conversation Starters with High Adab:**\n\n'
            '1. *"Assalamu Alaikum! I noticed your commitment to daily prayer and family in your bio. What habits bring you the most peace during a busy week?"*\n\n'
            '2. *"Assalamu Alaikum! May I ask what virtues and values you are most keen to build a home upon?"*\n\n'
            '3. *"Assalamu Alaikum! I found your perspective on relocation and career very thoughtful. How do you see those balancing after marriage?"*\n\n'
            'These prompts are gentle, purpose-driven, and protect the modesty and seriousness of both sides.',
        role: AzuraRole.azura,
        timestamp: DateTime.now(),
        actionSuggestions: const [
          'Copy prompt 1',
          'Stage 4 premarital pillars',
        ],
      );
    } else if (lower.contains('wali') || lower.contains('family') || lower.contains('father') || lower.contains('guardian')) {
      return AzuraMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '🤝 **Involving the Wali with Grace and Confidence:**\n\n'
            'Involving family early brings barakah and transparent protection to both parties:\n\n'
            '• **For Brothers**: Frame it as respect: *"I want to ensure this connection is blessed and respectful to your family. Whenever you feel comfortable, I would be honored to speak with your Wali or father."*\n\n'
            '• **For Sisters**: Set your boundary with warmth: *"My family and Wali are deeply supportive of my marriage journey. I prefer that they are involved early to keep everything blessed."*\n\n'
            'In HalalSwipe, you can also schedule a supervised call inside the **Barakah Room** (Stage 6 of the Roadmap)!',
        role: AzuraRole.azura,
        timestamp: DateTime.now(),
        actionSuggestions: const [
          'Barakah Room schedule guide',
          'Dealbreakers discussion tips',
        ],
      );
    } else {
      return AzuraMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '💡 **Azura\'s Premarital Reflection:**\n\n'
            'Thank you for sharing this thought. An honorable marriage is built on mutual mercy (*Mawaddah wa Rahmah*), realistic expectations, and clear boundaries.\n\n'
            '• Take things one step at a time without feeling pressured.\n'
            '• Make Istikhara whenever you are weighing major feelings or decisions.\n'
            '• Do not hesitate to discuss potential dealbreakers openly before emotions become entangled.\n\n'
            'What specific area would you like us to explore further?',
        role: AzuraRole.azura,
        timestamp: DateTime.now(),
        actionSuggestions: const [
          'Analyze Match Fit',
          'Premarital Topics',
          'Respectful Icebreakers',
        ],
      );
    }
  }

  void clearChat() {
    _messages.clear();
    _currentSessionId = null;
    _initWelcome();
    notifyListeners();
  }
}


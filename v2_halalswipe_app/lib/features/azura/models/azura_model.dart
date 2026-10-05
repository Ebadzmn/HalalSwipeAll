import 'package:flutter/material.dart';

enum AzuraRole {
  user,
  azura,
}

enum AzuraCategory {
  compatibility,
  icebreakers,
  deenAlignment,
  waliAdvice,
  general,
}

class AzuraMessage {
  final String id;
  final String text;
  final AzuraRole role;
  final DateTime timestamp;
  final List<String>? actionSuggestions;
  final bool isDisclaimer;

  const AzuraMessage({
    required this.id,
    required this.text,
    required this.role,
    required this.timestamp,
    this.actionSuggestions,
    this.isDisclaimer = false,
  });
}

class AzuraPromptSuggestion {
  final String title;
  final String prompt;
  final IconData icon;
  final AzuraCategory category;

  const AzuraPromptSuggestion({
    required this.title,
    required this.prompt,
    required this.icon,
    required this.category,
  });
}

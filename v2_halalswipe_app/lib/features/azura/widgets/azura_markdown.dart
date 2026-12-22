import 'package:flutter/material.dart';

final _bullet = RegExp(r'^(\s*)[*-]\s+', multiLine: true);
final _marks = RegExp(r'\*\*(.+?)\*\*|\*(?!\s)([^*\n]+?)(?<!\s)\*', dotAll: true);

/// Renders the light markdown Azura uses: **bold**, *italic* and bullets.
TextSpan azuraMarkdown(String source) => TextSpan(
      children: _spans(source.replaceAllMapped(_bullet, (m) => '${m[1]}• ')),
    );

List<InlineSpan> _spans(String text) {
  final spans = <InlineSpan>[];
  var last = 0;
  for (final m in _marks.allMatches(text)) {
    if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start)));
    spans.add(m[1] != null
        ? TextSpan(style: const TextStyle(fontWeight: FontWeight.w700), children: _spans(m[1]!))
        : TextSpan(style: const TextStyle(fontStyle: FontStyle.italic), children: _spans(m[2]!)));
    last = m.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
  return spans;
}

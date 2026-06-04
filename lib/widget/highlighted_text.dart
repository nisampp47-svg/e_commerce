import 'package:flutter/material.dart';

class HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle style;
  final Color highlightColor;

  const HighlightedText({
    super.key,
    required this.text,
    required this.query,
    required this.style,
    required this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return Text(text, style: style);

    final lower = text.toLowerCase();
    final start = lower.indexOf(trimmedQuery.toLowerCase());
    if (start == -1) return Text(text, style: style);

    final end = start + trimmedQuery.length;

    return Text.rich(
      TextSpan(
        children: [
          if (start > 0)
            TextSpan(text: text.substring(0, start), style: style),
          TextSpan(
            text: text.substring(start, end),
            style: style.copyWith(
              color: highlightColor,
              backgroundColor: highlightColor.withValues(alpha: 0.12),
            ),
          ),
          if (end < text.length)
            TextSpan(text: text.substring(end), style: style),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

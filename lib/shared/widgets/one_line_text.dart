import 'package:flutter/material.dart';

/// Text that always stays on one line: if it is too long for the space, it
/// gets smaller instead of wrapping or being cut off (RULE.md MOBILE-1).
class OneLineText extends StatelessWidget {
  const OneLineText(
    this.text, {
    super.key,
    required this.style,
    this.alignment = Alignment.centerLeft,
  });

  final String text;
  final TextStyle style;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Text(text, maxLines: 1, softWrap: false, style: style),
    );
  }
}

/// [OneLineText] for rich text (for example a sentence with links in it).
class OneLineRichText extends StatelessWidget {
  const OneLineRichText(
    this.span, {
    super.key,
    this.alignment = Alignment.center,
  });

  final InlineSpan span;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Text.rich(span, maxLines: 1, softWrap: false),
    );
  }
}

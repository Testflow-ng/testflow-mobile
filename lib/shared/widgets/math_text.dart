import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// Text that may contain TeX, rendered as maths rather than printed raw.
///
/// Questions arrive from the server with inline TeX in them:
///
/// ```
/// What is the average rate of change of \(y = x^3\) as \(x\) changes from
/// \(x_1\) to \(x_2\)?
/// ```
///
/// Every screen was printing that verbatim, backslashes and all, which makes a
/// maths paper unreadable — and MTH is one of the busiest subjects in the app.
///
/// ## What counts as maths
///
/// Three delimiters, because the question bank uses all three:
///
/// * `\( ... \)` — the LaTeX inline form, and the one the seeded questions use
/// * `$ ... $` — the common shorthand
/// * `\[ ... \]` and `$$ ... $$` — display form, rendered inline here anyway,
///   since a phone column has no room for a centred display block
///
/// ## Why a WidgetSpan and not a Column
///
/// Maths inside a sentence has to *wrap with* the sentence. Splitting the stem
/// into text-block / maths-block / text-block stacks them vertically and turns
/// one sentence into three paragraphs. Each fragment becomes a span in a single
/// [RichText], so the line breaks fall where they should.
///
/// ## When TeX will not parse
///
/// The raw source is shown instead of an error. A student reading `x_2^3` can
/// still work out what was meant; a red exception box tells them nothing and
/// makes the app look broken over one malformed question.
class MathText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;

  const MathText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
  });

  /// Matches the four delimiter pairs, non-greedily, in one pass.
  static final _pattern = RegExp(
    r'\$\$(.+?)\$\$|\\\[(.+?)\\\]|\\\((.+?)\\\)|\$(.+?)\$',
    dotAll: true,
  );

  /// True when there is anything worth handing to the maths renderer. Callers
  /// use it to skip the extra work on the majority of questions that are prose.
  static bool hasMath(String text) => _pattern.hasMatch(text);

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    if (!hasMath(text)) {
      return Text(text, style: base, textAlign: textAlign, maxLines: maxLines);
    }

    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final match in _pattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      // Whichever group matched is the expression; the others are null.
      final tex = match.group(1) ??
          match.group(2) ??
          match.group(3) ??
          match.group(4) ??
          '';
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Math.tex(
            tex.trim(),
            textStyle: base,
            mathStyle: MathStyle.text,
            onErrorFallback: (_) => Text(tex.trim(), style: base),
          ),
        ),
      );
      cursor = match.end;
    }

    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return Text.rich(
      TextSpan(style: base, children: spans),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
    );
  }
}

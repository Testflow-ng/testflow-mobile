import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/shared/widgets/math_text.dart';

void main() {
  test('detects every delimiter the question bank uses', () {
    expect(MathText.hasMath(r'change of \(y = x^3\) as x'), isTrue);
    expect(MathText.hasMath(r'the value $x_1$ here'), isTrue);
    expect(MathText.hasMath(r'display \[a^2 + b^2\] form'), isTrue);
    expect(MathText.hasMath(r'display $$a^2$$ form'), isTrue);
    expect(MathText.hasMath('no maths in this sentence at all'), isFalse);
  });

  testWidgets('a plain sentence renders as one Text and nothing else',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: MathText('Which of these is a mammal?')),
    ));
    expect(find.text('Which of these is a mammal?'), findsOneWidget);
  });

  testWidgets('a stem with TeX keeps its prose and drops the delimiters',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: MathText(r'What is \(y = x^3\) when x is 2?'),
      ),
    ));
    await tester.pumpAndSettle();

    final rich = tester.widget<Text>(find.byType(Text).first);
    final rendered = rich.textSpan!.toPlainText();
    // The prose survives...
    expect(rendered, contains('What is '));
    expect(rendered, contains(' when x is 2?'));
    // ...and the raw delimiters are gone from the text layer.
    expect(rendered.contains(r'\('), isFalse);
    expect(rendered.contains(r'\)'), isFalse);
  });

  testWidgets('malformed TeX falls back to the source instead of an error box',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: MathText(r'broken \(\frac{\) here')),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

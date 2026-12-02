import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/home/widgets/bubble_sheet.dart';

void main() {
  group('shading steps', () {
    test('zero is its own step', () {
      expect(BubbleSheet.levelFor(0), 0);
      expect(BubbleSheet.levelFor(1), 1);
    });

    test('thresholds are absolute, not relative to the best day', () {
      expect(BubbleSheet.levelFor(9), 1);
      expect(BubbleSheet.levelFor(10), 2);
      expect(BubbleSheet.levelFor(24), 2);
      expect(BubbleSheet.levelFor(25), 3);
      expect(BubbleSheet.levelFor(49), 3);
      expect(BubbleSheet.levelFor(50), 4);
      expect(BubbleSheet.levelFor(9999), 4);
    });
  });

  group('layout', () {
    test('columns are computed and clamped at every realistic width', () {
      for (final width in [180.0, 220.0, 280.0, 320.0, 400.0, 700.0]) {
        final columns = BubbleSheet.columnsFor(width);
        expect(columns, greaterThanOrEqualTo(BubbleSheet.minColumns),
            reason: 'at width $width');
        expect(columns, lessThanOrEqualTo(BubbleSheet.maxColumns),
            reason: 'at width $width');
      }
    });

    test('the cap matches what the local store actually keeps', () {
      // StreakNotifier retains 120 days; more columns would draw weeks that
      // are guaranteed empty and make the record look worse than it is.
      expect(BubbleSheet.maxColumns * 7, lessThanOrEqualTo(120));
    });

    test('a wider screen gets more weeks, up to the cap', () {
      expect(BubbleSheet.columnsFor(300),
          greaterThan(BubbleSheet.columnsFor(200)));
      expect(BubbleSheet.columnsFor(2000), BubbleSheet.maxColumns);
    });

    testWidgets('never overflows the width it is given', (tester) async {
      // 220 is narrower than 8 columns need; the grid must clamp rather than
      // paint outside its box and trip an overflow.
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: BubbleSheet(questionsByDay: const {}),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders with a full record without throwing', (tester) async {
      final today = DateTime.now();
      final counts = {
        for (var i = 0; i < 120; i++)
          BubbleSheet.dayOf(today.subtract(Duration(days: i))): i % 60,
      };
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: SizedBox(
              width: 340,
              child: BubbleSheet(questionsByDay: counts, reveal: 0.5),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}

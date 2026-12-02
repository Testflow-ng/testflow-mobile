import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/subject.dart';
import 'package:flutter/material.dart';
import 'package:testflow/core/theme/app_colors.dart';
import 'package:testflow/core/theme/subject_palette.dart';

void main() {
  Subject make(String code, String title) =>
      Subject(id: '1', code: code, title: title, questionCount: 10);

  group('displayTitle', () {
    test('a real title is kept', () {
      expect(make('ACC102', 'Principles of Accounting II').displayTitle,
          'Principles of Accounting II');
    });

    test('a title that is only the code is dropped', () {
      expect(make('AGG102', 'AGG102').displayTitle, isNull);
    });

    test('spacing and case differences still count as the code', () {
      expect(make('CHM102', 'CHM 102').displayTitle, isNull);
      expect(make('BIO102', 'bio102').displayTitle, isNull);
    });

    test('an empty title is dropped', () {
      expect(make('MTH102', '   ').displayTitle, isNull);
    });
  });

  group('subjectPrefix', () {
    test('strips the number', () {
      expect(subjectPrefix('MTH102'), 'MTH');
      expect(subjectPrefix('CHM 102'), 'CHM');
      expect(subjectPrefix('eco102'), 'ECO');
    });
  });

  group('subjectTint', () {
    // The departments actually in the catalogue. The distribution is only
    // meaningful against real inputs: three-letter codes have little entropy
    // in their low bits, which is what broke the first two attempts.
    const realPrefixes = [
      'ACC',
      'AGG',
      'BIO',
      'CHM',
      'CYB',
      'ECO',
      'ENG',
      'GST',
      'LIB',
      'MTH',
      'PHY',
      'SEN',
      'STA',
      'CSC',
      'BUS',
      'POL',
      'HIS',
      'GEO',
      'FRN',
      'MCB',
    ];

    test('one department is one colour, whatever the course number', () {
      expect(subjectTint('MTH101'), subjectTint('MTH102'));
      expect(subjectTint('CHM 102'), subjectTint('CHM208'));
    });

    test('the same code is the same colour every time', () {
      expect(subjectTint('MTH102'), subjectTint('MTH102'));
    });

    test('the pairs that collided on screen no longer do', () {
      // Seen in the running app: MTH and PHY both pink, SEN and STA both
      // purple. Both were mod-8 collisions on the low bits.
      for (final (a, b) in const [
        ('MTH', 'PHY'),
        ('SEN', 'STA'),
        ('ACC', 'AGG'),
        ('BIO', 'CHM'),
      ]) {
        expect(subjectTint(a), isNot(subjectTint(b)), reason: '\$a vs \$b');
      }
    });

    test('every colour in the palette gets used', () {
      final used = realPrefixes.map(subjectTint).toSet();
      expect(used.length, 8, reason: 'a colour nobody ever gets is dead code');
    });

    test('no colour carries more than a fifth of the catalogue', () {
      final counts = <Color, int>{};
      for (final p in realPrefixes) {
        final tint = subjectTint(p);
        counts[tint] = (counts[tint] ?? 0) + 1;
      }
      final worst = counts.values.reduce((a, b) => a > b ? a : b);
      // The old hash put 8 of these 20 on one colour.
      expect(worst, lessThanOrEqualTo(4),
          reason: 'clustered: \${counts.values.toList()}');
    });

    test('the brand blue is actually in play', () {
      final used = realPrefixes.map(subjectTint).toSet();
      expect(used, contains(AppColors.primary),
          reason: 'a blue app whose subjects are never blue');
    });

    test('dark mode lifts the colour without changing which one it is', () {
      for (final p in realPrefixes.take(5)) {
        expect(subjectTint(p, isDark: true), isNot(subjectTint(p)));
      }
    });
  });

  group('SubjectTints', () {
    // The five on the screenshot that started this. A pure hash put GST, MTH
    // and STA on the same blue.
    const enrolled = ['GST112', 'MTH102', 'PHY102', 'SEN104', 'STA112'];

    test('no two of the student\'s own subjects share a colour', () {
      final tints = SubjectTints.forCodes(enrolled);
      final used = enrolled.map((c) => tints(c)).toSet();
      expect(used.length, enrolled.length);
    });

    test('a full set of eight is still all distinct', () {
      const eight = ['ACC', 'AGG', 'BIO', 'CHM', 'CYB', 'ECO', 'ENG', 'GST'];
      final tints = SubjectTints.forCodes(eight);
      expect(eight.map((c) => tints(c)).toSet().length, 8);
    });

    test('the order the subjects arrive in does not change the colours', () {
      final forward = SubjectTints.forCodes(enrolled);
      final reversed = SubjectTints.forCodes(enrolled.reversed);
      for (final code in enrolled) {
        expect(reversed(code), forward(code), reason: code);
      }
    });

    test('the course number is still ignored', () {
      final tints = SubjectTints.forCodes(enrolled);
      expect(tints('MTH205'), tints('MTH102'));
    });

    test('a code outside the set falls back to the plain hash', () {
      final tints = SubjectTints.forCodes(enrolled);
      // A dropped subject showing up in old history.
      expect(tints('LIB101'), subjectTint('LIB101'));
      expect(SubjectTints.unresolved('MTH102'), subjectTint('MTH102'));
    });

    test('past eight departments it degrades rather than looping', () {
      const catalogue = [
        'ACC',
        'AGG',
        'BIO',
        'CHM',
        'CYB',
        'ECO',
        'ENG',
        'GST',
        'LIB',
        'MTH',
        'PHY',
        'SEN',
        'STA',
        'CSC',
        'BUS',
        'POL',
        'HIS',
        'GEO',
        'FRN',
        'MCB',
      ];
      final tints = SubjectTints.forCodes(catalogue);
      // Every colour in play, and nothing crashed on the ninth prefix.
      expect(catalogue.map((c) => tints(c)).toSet().length, 8);
    });

    test('dark mode lifts without changing which colour it is', () {
      final tints = SubjectTints.forCodes(enrolled);
      for (final code in enrolled) {
        expect(tints(code, isDark: true), isNot(tints(code)), reason: code);
      }
      expect(
        tints('MTH102', isDark: true),
        isNot(tints('PHY102', isDark: true)),
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/offline/bank.dart';
import 'package:testflow/core/offline/offline_exam.dart';

/// The offline marking chain, which is the part of this feature that cannot be
/// allowed to be subtly wrong.
///
/// Options are shuffled for display, so "the student tapped B" has to survive
/// two translations: into the bank's own numbering to be sent to the server,
/// and against the bank's `correctIndex` to be marked on the phone. Get either
/// backwards and every mark is plausible and wrong - the score comes out as a
/// number, just not the student's number.
void main() {
  const question = BankQuestion(
    id: '507f1f77bcf86cd799439011',
    stem: 'Which is a noble gas?',
    // correctIndex 2 - "Argon" in the bank's order.
    options: ['Oxygen', 'Nitrogen', 'Argon', 'Chlorine'],
    correctIndex: 2,
  );

  /// Every display order the shuffle could produce, checked exhaustively
  /// rather than hoping one random draw covers the interesting case.
  List<List<int>> permutationsOfFour() {
    final out = <List<int>>[];
    for (var a = 0; a < 4; a++) {
      for (var b = 0; b < 4; b++) {
        for (var c = 0; c < 4; c++) {
          for (var d = 0; d < 4; d++) {
            final order = [a, b, c, d];
            if (order.toSet().length == 4) out.add(order);
          }
        }
      }
    }
    return out;
  }

  test('the right answer is marked right whatever order it is shown in', () {
    for (final order in permutationsOfFour()) {
      final local = LocalQuestion(
        questionId: question.id,
        stem: question.stem,
        options: [for (final i in order) question.options[i]],
        optionOrder: order,
        correctOption: order.indexOf(question.correctIndex),
      );

      // The slot showing "Argon" is the one that must be correct.
      final argonSlot = local.options.indexOf('Argon');
      expect(local.copyWith(selectedOption: argonSlot).isCorrect, isTrue,
          reason: 'order $order');

      for (var slot = 0; slot < 4; slot++) {
        if (slot == argonSlot) continue;
        expect(local.copyWith(selectedOption: slot).isCorrect, isFalse,
            reason: 'order $order, slot $slot');
      }
    }
  });

  test('the answer sent to the server is in the bank\'s numbering', () {
    for (final order in permutationsOfFour()) {
      final local = LocalQuestion(
        questionId: question.id,
        stem: question.stem,
        options: [for (final i in order) question.options[i]],
        optionOrder: order,
        correctOption: order.indexOf(question.correctIndex),
      );

      for (var slot = 0; slot < 4; slot++) {
        final sent = local.copyWith(selectedOption: slot).selectedInBank;
        // Whatever the shuffle, the index sent back must point at the option
        // the student actually read.
        expect(question.options[sent!], local.options[slot],
            reason: 'order $order, slot $slot');
      }
    }
  });

  test('an unanswered question sends null rather than a guess', () {
    const local = LocalQuestion(
      questionId: 'x',
      stem: 'stem',
      options: ['a', 'b'],
      optionOrder: [1, 0],
      correctOption: 0,
    );
    expect(local.selectedInBank, isNull);
    expect(local.isCorrect, isFalse);
  });

  test('a live session round-trips through disk unchanged', () {
    final session = LocalSession(
      id: OfflineExam.newClientId(),
      subjectId: '507f1f77bcf86cd799439012',
      subjectCode: 'CHM102',
      durationMinutes: 20,
      startedAt: DateTime(2026, 8, 19, 9, 30),
      questions: [
        LocalQuestion(
          questionId: question.id,
          stem: question.stem,
          options: const ['Argon', 'Oxygen', 'Chlorine', 'Nitrogen'],
          optionOrder: const [2, 0, 3, 1],
          correctOption: 0,
          selectedOption: 3,
        ),
      ],
      strikes: 1,
    );

    final restored = LocalSession.fromJson(session.toJson());

    expect(restored.id, session.id);
    expect(restored.subjectCode, 'CHM102');
    expect(restored.strikes, 1);
    expect(restored.questions.single.selectedOption, 3);
    expect(restored.questions.single.optionOrder, const [2, 0, 3, 1]);
    // The bank index behind the student's pick has to survive the round trip,
    // because that is the only thing the server is told.
    expect(restored.questions.single.selectedInBank, 1);
  });

  test('client ids are prefixed, unique, and inside the server length limit',
      () {
    final ids = {for (var i = 0; i < 500; i++) OfflineExam.newClientId()};
    expect(ids.length, 500);
    for (final id in ids) {
      expect(OfflineExam.owns(id), isTrue);
      // The endpoint validates clientId as 8..64 characters.
      expect(id.length, inInclusiveRange(8, 64));
    }
  });
}

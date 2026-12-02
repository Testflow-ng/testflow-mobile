import 'dart:math';

import '../models/exam.dart';
import '../models/subject.dart';
import 'bank.dart';
import 'offline_store.dart';

/// A paper being sat with no connection.
///
/// ## Why the option order is tracked rather than baked in
///
/// The server shuffles a question's options per attempt, so two students never
/// see the same answer in slot C. Offline has to do the same or the exam stops
/// resembling the real one - but the sync protocol identifies an answer by its
/// index in the bank as downloaded, which is the only order the server also
/// knows. So the shuffle is recorded: [optionOrder] maps display slot to bank
/// slot, and the answer is translated back at submit time. Without it the
/// student's C would arrive at the server as whatever C happens to be there.
class LocalQuestion {
  final String questionId;
  final String stem;

  /// Options in the order shown to the student.
  final List<String> options;

  /// `optionOrder[displayIndex] == bankIndex`.
  final List<int> optionOrder;

  /// The right answer, as a display slot.
  final int correctOption;

  final String? explanation;
  final int? selectedOption;
  final bool markedForReview;

  const LocalQuestion({
    required this.questionId,
    required this.stem,
    required this.options,
    required this.optionOrder,
    required this.correctOption,
    this.explanation,
    this.selectedOption,
    this.markedForReview = false,
  });

  /// What the student picked, expressed in the bank's own numbering - the one
  /// thing the server is sent.
  int? get selectedInBank =>
      selectedOption == null ? null : optionOrder[selectedOption!];

  bool get isCorrect =>
      selectedOption != null && selectedOption == correctOption;

  LocalQuestion copyWith({
    Object? selectedOption = _sentinel,
    bool? markedForReview,
  }) =>
      LocalQuestion(
        questionId: questionId,
        stem: stem,
        options: options,
        optionOrder: optionOrder,
        correctOption: correctOption,
        explanation: explanation,
        selectedOption: selectedOption == _sentinel
            ? this.selectedOption
            : selectedOption as int?,
        markedForReview: markedForReview ?? this.markedForReview,
      );

  static const _sentinel = Object();

  factory LocalQuestion.fromJson(Map<String, dynamic> json) => LocalQuestion(
        questionId: json['questionId'] as String,
        stem: json['stem'] as String,
        options: (json['options'] as List<dynamic>)
            .map((e) => e.toString())
            .toList(),
        optionOrder: (json['optionOrder'] as List<dynamic>)
            .map((e) => (e as num).toInt())
            .toList(),
        correctOption: (json['correctOption'] as num).toInt(),
        explanation: json['explanation'] as String?,
        selectedOption: (json['selectedOption'] as num?)?.toInt(),
        markedForReview: json['markedForReview'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'stem': stem,
        'options': options,
        'optionOrder': optionOrder,
        'correctOption': correctOption,
        'explanation': explanation,
        'selectedOption': selectedOption,
        'markedForReview': markedForReview,
      };
}

/// The offline equivalent of a server exam session.
///
/// Self-contained on purpose: it carries its own copy of the questions and the
/// answer key rather than pointing back at the bank, so deleting a download
/// mid-paper cannot strand a student halfway through an exam.
class LocalSession {
  /// Prefixed so every screen can tell a local paper from a server one by
  /// looking at the id alone. Also the client id the sync is keyed on.
  final String id;

  final String subjectId;
  final String subjectCode;
  final int durationMinutes;
  final DateTime startedAt;
  final List<LocalQuestion> questions;
  final int strikes;

  const LocalSession({
    required this.id,
    required this.subjectId,
    required this.subjectCode,
    required this.durationMinutes,
    required this.startedAt,
    required this.questions,
    this.strikes = 0,
  });

  DateTime get expiresAt => startedAt.add(Duration(minutes: durationMinutes));

  int get remainingSeconds {
    final left = expiresAt.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  LocalSession copyWith({List<LocalQuestion>? questions, int? strikes}) =>
      LocalSession(
        id: id,
        subjectId: subjectId,
        subjectCode: subjectCode,
        durationMinutes: durationMinutes,
        startedAt: startedAt,
        questions: questions ?? this.questions,
        strikes: strikes ?? this.strikes,
      );

  /// The shape the exam screen already knows how to render.
  ExamSession toExamSession() => ExamSession(
        id: id,
        subjectCode: subjectCode,
        status: 'in_progress',
        durationMinutes: durationMinutes,
        remainingSeconds: remainingSeconds,
        totalQuestions: questions.length,
        questions: [
          for (var i = 0; i < questions.length; i++)
            ExamQuestion(
              index: i,
              stem: questions[i].stem,
              options: questions[i].options,
              selectedOption: questions[i].selectedOption,
              markedForReview: questions[i].markedForReview,
            ),
        ],
      );

  factory LocalSession.fromJson(Map<String, dynamic> json) => LocalSession(
        id: json['id'] as String,
        subjectId: json['subjectId'] as String,
        subjectCode: json['subjectCode'] as String,
        durationMinutes: (json['durationMinutes'] as num).toInt(),
        startedAt: DateTime.parse(json['startedAt'] as String),
        questions: (json['questions'] as List<dynamic>)
            .map((q) => LocalQuestion.fromJson(q as Map<String, dynamic>))
            .toList(),
        strikes: (json['strikes'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'subjectCode': subjectCode,
        'durationMinutes': durationMinutes,
        'startedAt': startedAt.toIso8601String(),
        'questions': questions.map((q) => q.toJson()).toList(),
        'strikes': strikes,
      };
}

/// Sits, marks and files a paper without a network.
///
/// Every method mirrors one on [ExamRepository], so the exam and result screens
/// can be pointed at either without knowing which they have.
class OfflineExam {
  final OfflineStore _store;
  final String _userId;

  const OfflineExam(this._store, this._userId);

  static const idPrefix = 'local-';

  /// True for ids this engine owns. The routes take a plain string, so the id
  /// is the only thing that distinguishes a local paper from a server one.
  static bool owns(String id) => id.startsWith(idPrefix);

  bool get hasAnyBank => _store.banks().isNotEmpty;

  bool canSit(String subjectId) {
    final bank = _store.bankMeta(subjectId);
    return bank != null && bank.questionCount > 0;
  }

  int questionsAvailable(String subjectId) =>
      _store.bankMeta(subjectId)?.questionCount ?? 0;

  /// Start a paper from a downloaded bank.
  ///
  /// Resumes rather than restarts if one is already open for the subject -
  /// the same rule the server applies, so leaving the app mid-exam behaves the
  /// same whether or not there is a connection.
  Future<LocalSession> start({
    required Subject subject,
    required int questionCount,
    required int durationMinutes,
    String? topicId,
  }) async {
    final open = _openSessionFor(subject.id);
    if (open != null && open.remainingSeconds > 0) return open;

    final bank = await _store.readBank(subject.id);
    if (bank == null || bank.questions.isEmpty) {
      throw const OfflineExamException(
        'This subject is not downloaded. Get it from Settings while you have a '
        'connection.',
      );
    }

    var pool = bank.questions;
    if (topicId != null) {
      final filtered = pool.where((q) => q.topicId == topicId).toList();
      if (filtered.isNotEmpty) pool = filtered;
    }

    final random = Random();
    final shuffled = [...pool]..shuffle(random);
    final chosen = shuffled.take(questionCount.clamp(1, pool.length)).toList();

    final questions = [
      for (final question in chosen) _prepare(question, random),
    ];

    final session = LocalSession(
      id: newClientId(),
      subjectId: subject.id,
      subjectCode: subject.code,
      durationMinutes: durationMinutes,
      startedAt: DateTime.now(),
      questions: questions,
    );
    await _store.writeLive(_userId, session.id, session.toJson());
    return session;
  }

  /// Shuffle one question's options and keep the map back to the bank's order.
  LocalQuestion _prepare(BankQuestion question, Random random) {
    final order = List.generate(question.options.length, (i) => i)
      ..shuffle(random);
    return LocalQuestion(
      questionId: question.id,
      stem: question.stem,
      options: [for (final i in order) question.options[i]],
      optionOrder: order,
      correctOption: order.indexOf(question.correctIndex),
      explanation: question.explanation,
    );
  }

  LocalSession? _openSessionFor(String subjectId) {
    for (final raw in _store.liveSessions(_userId)) {
      try {
        final session = LocalSession.fromJson(raw);
        if (session.subjectId == subjectId) return session;
      } catch (_) {
        // A corrupt live file just means no paper to resume.
      }
    }
    return null;
  }

  /// Every unfinished offline paper, for the resume card on home.
  List<LocalSession> openSessions() {
    final sessions = <LocalSession>[];
    for (final raw in _store.liveSessions(_userId)) {
      try {
        sessions.add(LocalSession.fromJson(raw));
      } catch (_) {
        // Skip; see above.
      }
    }
    return sessions;
  }

  LocalSession? _load(String id) {
    final raw = _store.readLive(_userId, id);
    if (raw == null) return null;
    try {
      return LocalSession.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  Future<ExamSession> getSession(String id) async {
    final session = _load(id);
    if (session == null) {
      // Already sat and filed: the screen is being reopened from history.
      // Report it as closed so the caller redirects to the result rather than
      // showing an error for a paper that is perfectly fine.
      final filed = _store.attempt(_userId, id);
      if (filed != null) return _submittedView(filed.result, id);
      throw const OfflineExamException(
        'This offline exam is no longer on this phone.',
      );
    }
    // Time ran out while the app was closed. Mark it and hand back a submitted
    // session, so the exam screen sends the student straight to the result
    // instead of opening a paper with nothing left on the clock.
    if (session.remainingSeconds <= 0) {
      final result = await _submit(session);
      return _submittedView(result, id);
    }
    return session.toExamSession();
  }

  ExamSession _submittedView(ExamResult result, String id) => ExamSession(
        id: id,
        subjectCode: result.subjectCode,
        status: 'submitted',
        durationMinutes: result.durationMinutes,
        remainingSeconds: 0,
        totalQuestions: result.totalQuestions,
        questions: const [],
      );

  Future<void> saveAnswer(
    String id, {
    required int questionIndex,
    int? selectedOption,
    bool clearSelection = false,
    bool? markedForReview,
  }) async {
    final session = _load(id);
    if (session == null) return;
    if (questionIndex < 0 || questionIndex >= session.questions.length) return;

    final questions = [...session.questions];
    questions[questionIndex] = questions[questionIndex].copyWith(
      selectedOption: clearSelection
          ? null
          : (selectedOption ?? questions[questionIndex].selectedOption),
      markedForReview: markedForReview,
    );
    await _store.writeLive(
      _userId,
      id,
      session.copyWith(questions: questions).toJson(),
    );
  }

  /// Leaving the app mid-paper, counted the same way the server counts it:
  /// three strikes submits.
  Future<({int strikes, String status})> recordStrike(String id) async {
    final session = _load(id);
    if (session == null) return (strikes: 0, status: 'submitted');

    final strikes = session.strikes + 1;
    if (strikes >= 3) {
      await _submit(session.copyWith(strikes: strikes));
      return (strikes: strikes, status: 'submitted');
    }
    await _store.writeLive(
      _userId,
      id,
      session.copyWith(strikes: strikes).toJson(),
    );
    return (strikes: strikes, status: 'in_progress');
  }

  Future<ExamResult> submit(String id) async {
    // Already submitted - the timer fired while the screen was closing, or the
    // student hit submit twice. Hand back what was filed.
    final filed = _store.attempt(_userId, id);
    if (filed != null) return filed.result;

    final session = _load(id);
    if (session == null) {
      throw const OfflineExamException(
          'This offline exam is no longer on this phone.');
    }
    return _submit(session);
  }

  Future<ExamResult> _submit(LocalSession session) async {
    final existing = _store.attempt(_userId, session.id);
    if (existing != null) return existing.result;

    final submittedAt = DateTime.now();
    final correct = session.questions.where((q) => q.isCorrect).length;

    final result = ExamResult(
      id: session.id,
      subjectCode: session.subjectCode,
      score: session.questions.isEmpty
          ? 0
          : ((correct / session.questions.length) * 100).round(),
      correctCount: correct,
      totalQuestions: session.questions.length,
      durationMinutes: session.durationMinutes,
      submittedAt: submittedAt,
      questions: [
        for (var i = 0; i < session.questions.length; i++)
          ResultQuestion(
            index: i,
            stem: session.questions[i].stem,
            options: session.questions[i].options,
            selectedOption: session.questions[i].selectedOption,
            correctOption: session.questions[i].correctOption,
            explanation: session.questions[i].explanation,
            isCorrect: session.questions[i].isCorrect,
          ),
      ],
    );

    await _store.enqueue(
      _userId,
      OfflineAttempt(
        clientId: session.id,
        subjectCode: session.subjectCode,
        startedAt: session.startedAt,
        submittedAt: submittedAt,
        durationMinutes: session.durationMinutes,
        answers: [
          for (final question in session.questions)
            OfflineAnswer(
              questionId: question.questionId,
              selectedOption: question.selectedInBank,
            ),
        ],
        result: result,
      ),
    );
    await _store.removeLive(_userId, session.id);
    return result;
  }

  Future<ExamResult> getResult(String id) async {
    final attempt = _store.attempt(_userId, id);
    if (attempt != null) return attempt.result;

    // Not filed yet: the paper is still open. Marking it now is the right
    // answer - this is only reachable by navigating to a result directly.
    final session = _load(id);
    if (session != null) return _submit(session);

    throw const OfflineExamException(
      'That paper is no longer on this phone. If it synced, pull to refresh '
      'your history.',
    );
  }

  /// A client id that is unique on this phone without pulling in a uuid
  /// package for one call: the clock plus 64 secure random bits.
  static String newClientId() {
    final random = Random.secure();
    final suffix = List.generate(
      8,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return '$idPrefix${DateTime.now().millisecondsSinceEpoch}-$suffix';
  }
}

class OfflineExamException implements Exception {
  final String message;

  const OfflineExamException(this.message);

  @override
  String toString() => message;
}

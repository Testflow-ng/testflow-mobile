import '../models/exam.dart';

/// One question as it sits in a downloaded bank: the answer key included,
/// because a phone with no connection has nothing else to mark against.
class BankQuestion {
  final String id;
  final String stem;
  final List<String> options;

  /// Index into [options] as downloaded. Never re-ordered on disk - the whole
  /// sync protocol is built on this index meaning the same thing on both ends.
  final int correctIndex;

  final String? explanation;
  final String? topicId;
  final String? topic;

  const BankQuestion({
    required this.id,
    required this.stem,
    required this.options,
    required this.correctIndex,
    this.explanation,
    this.topicId,
    this.topic,
  });

  factory BankQuestion.fromJson(Map<String, dynamic> json) => BankQuestion(
        id: json['id'] as String,
        stem: json['stem'] as String,
        options: (json['options'] as List<dynamic>)
            .map((e) => e.toString())
            .toList(),
        correctIndex: (json['correctIndex'] as num).toInt(),
        explanation: json['explanation'] as String?,
        topicId: json['topicId'] as String?,
        topic: json['topic'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'stem': stem,
        'options': options,
        'correctIndex': correctIndex,
        'explanation': explanation,
        'topicId': topicId,
        'topic': topic,
      };
}

/// Every question in one subject, on the phone.
class QuestionBank {
  final String subjectId;
  final String subjectCode;
  final String subjectTitle;

  /// The server's stamp for this copy. Sent back on the next check so an
  /// unchanged bank costs one small response instead of a re-download.
  final String version;

  final List<BankQuestion> questions;

  const QuestionBank({
    required this.subjectId,
    required this.subjectCode,
    required this.subjectTitle,
    required this.version,
    required this.questions,
  });

  factory QuestionBank.fromJson(Map<String, dynamic> json) => QuestionBank(
        subjectId: json['subjectId'] as String,
        subjectCode: json['subjectCode'] as String,
        subjectTitle: json['subjectTitle'] as String? ?? '',
        version: json['version'] as String? ?? '0.0',
        questions: (json['questions'] as List<dynamic>)
            .map((q) => BankQuestion.fromJson(q as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'subjectId': subjectId,
        'subjectCode': subjectCode,
        'subjectTitle': subjectTitle,
        'version': version,
        'questions': questions.map((q) => q.toJson()).toList(),
      };
}

/// What the downloads screen needs to know about a bank without reading the
/// whole thing off disk - which for a 500-question subject is a megabyte of
/// JSON the list would parse on every rebuild.
class BankMeta {
  final String subjectId;
  final String subjectCode;
  final String subjectTitle;
  final String version;
  final int questionCount;
  final int bytes;
  final DateTime downloadedAt;

  const BankMeta({
    required this.subjectId,
    required this.subjectCode,
    required this.subjectTitle,
    required this.version,
    required this.questionCount,
    required this.bytes,
    required this.downloadedAt,
  });

  factory BankMeta.fromJson(Map<String, dynamic> json) => BankMeta(
        subjectId: json['subjectId'] as String,
        subjectCode: json['subjectCode'] as String,
        subjectTitle: json['subjectTitle'] as String? ?? '',
        version: json['version'] as String? ?? '0.0',
        questionCount: (json['questionCount'] as num?)?.toInt() ?? 0,
        bytes: (json['bytes'] as num?)?.toInt() ?? 0,
        downloadedAt:
            DateTime.tryParse(json['downloadedAt'] as String? ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0),
      );

  Map<String, dynamic> toJson() => {
        'subjectId': subjectId,
        'subjectCode': subjectCode,
        'subjectTitle': subjectTitle,
        'version': version,
        'questionCount': questionCount,
        'bytes': bytes,
        'downloadedAt': downloadedAt.toIso8601String(),
      };

  /// Rounded the way a phone's storage screen would say it, because that is
  /// what the student is deciding against.
  String get sizeLabel {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).round()} KB';
  }
}

/// The version stamp alone, from `?meta=true`.
class BankStamp {
  final String version;
  final int count;

  const BankStamp({required this.version, required this.count});

  factory BankStamp.fromJson(Map<String, dynamic> json) => BankStamp(
        version: json['version'] as String? ?? '0.0',
        count: (json['count'] as num?)?.toInt() ?? 0,
      );
}

/// A paper sat with no connection, waiting for one.
///
/// It carries the marked result as well as the answers, so the student can
/// reopen it from their history before it has synced. Only the answers are
/// ever sent: the server marks it again from its own copy of the questions.
class OfflineAttempt {
  /// Generated on the phone and reused on every retry, which is what makes the
  /// flush idempotent. Doubles as the session id the exam and result screens
  /// route on, prefixed so the engine can tell local from server ids.
  final String clientId;

  final String subjectCode;
  final DateTime startedAt;
  final DateTime submittedAt;
  final int durationMinutes;

  /// Question id to the index the student picked, in the bank's own option
  /// order. Null means they left it blank.
  final List<OfflineAnswer> answers;

  final ExamResult result;

  /// How many flushes have failed. Only used to keep the outbox honest in the
  /// UI; retries are not capped, because the whole point is that the paper
  /// eventually lands.
  final int attempts;

  const OfflineAttempt({
    required this.clientId,
    required this.subjectCode,
    required this.startedAt,
    required this.submittedAt,
    required this.durationMinutes,
    required this.answers,
    required this.result,
    this.attempts = 0,
  });

  OfflineAttempt copyWith({int? attempts}) => OfflineAttempt(
        clientId: clientId,
        subjectCode: subjectCode,
        startedAt: startedAt,
        submittedAt: submittedAt,
        durationMinutes: durationMinutes,
        answers: answers,
        result: result,
        attempts: attempts ?? this.attempts,
      );

  factory OfflineAttempt.fromJson(Map<String, dynamic> json) => OfflineAttempt(
        clientId: json['clientId'] as String,
        subjectCode: json['subjectCode'] as String,
        startedAt: DateTime.parse(json['startedAt'] as String),
        submittedAt: DateTime.parse(json['submittedAt'] as String),
        durationMinutes: (json['durationMinutes'] as num).toInt(),
        answers: (json['answers'] as List<dynamic>)
            .map((a) => OfflineAnswer.fromJson(a as Map<String, dynamic>))
            .toList(),
        result: ExamResult.fromJson(json['result'] as Map<String, dynamic>),
        attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'clientId': clientId,
        'subjectCode': subjectCode,
        'startedAt': startedAt.toIso8601String(),
        'submittedAt': submittedAt.toIso8601String(),
        'durationMinutes': durationMinutes,
        'answers': answers.map((a) => a.toJson()).toList(),
        'result': _resultToJson(result),
        'attempts': attempts,
      };

  /// The wire body for `POST /api/exam-sessions/offline`. Answers and
  /// timestamps only - the mark is deliberately left out, because the server
  /// works it out again rather than taking the phone's word for it.
  Map<String, dynamic> toSyncBody() => {
        'clientId': clientId,
        'subject': subjectCode,
        'startedAt': startedAt.toUtc().toIso8601String(),
        'submittedAt': submittedAt.toUtc().toIso8601String(),
        'durationMinutes': durationMinutes,
        'answers': answers.map((a) => a.toJson()).toList(),
      };

  /// How it appears in the history list while it waits.
  SessionSummary get summary => SessionSummary(
        id: clientId,
        subjectCode: subjectCode,
        status: 'submitted',
        score: result.score,
        correctCount: result.correctCount,
        totalQuestions: result.totalQuestions,
        startedAt: startedAt,
        submittedAt: submittedAt,
      );
}

class OfflineAnswer {
  final String questionId;
  final int? selectedOption;

  const OfflineAnswer({required this.questionId, this.selectedOption});

  factory OfflineAnswer.fromJson(Map<String, dynamic> json) => OfflineAnswer(
        questionId: json['questionId'] as String,
        selectedOption: (json['selectedOption'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'selectedOption': selectedOption,
      };
}

/// [ExamResult] has no `toJson` of its own - nothing else ever needed to write
/// one back. The outbox does, so it lives here rather than widening the model
/// for one caller.
Map<String, dynamic> _resultToJson(ExamResult result) => {
      'id': result.id,
      'subjectCode': result.subjectCode,
      'score': result.score,
      'correctCount': result.correctCount,
      'totalQuestions': result.totalQuestions,
      'durationMinutes': result.durationMinutes,
      'submittedAt': result.submittedAt?.toIso8601String(),
      'questions': [
        for (final q in result.questions)
          {
            'index': q.index,
            'stem': q.stem,
            'options': q.options,
            'selectedOption': q.selectedOption,
            'correctOption': q.correctOption,
            'explanation': q.explanation,
            'isCorrect': q.isCorrect,
          },
      ],
    };

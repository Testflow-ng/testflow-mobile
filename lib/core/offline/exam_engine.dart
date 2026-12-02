import '../api/api_exception.dart';
import '../models/exam.dart';
import '../repositories/exam_repository.dart';
import 'offline_exam.dart';

/// One door to an exam, whether it is being sat against the server or against a
/// downloaded bank.
///
/// ## Why a dispatcher rather than two screens
///
/// The exam screen is the most carefully built thing in the app - the timer,
/// the strike rule, the palette, the calculator, the text-size control. Adding
/// an offline variant of it would mean two copies drifting apart, and the one
/// that drifted would be the one only reachable with no connection, so nobody
/// would notice. Instead the session id says which engine owns the paper
/// (`local-...` or a server ObjectId) and the screen never has to ask.
///
/// Offline failures are re-thrown as [ApiException] so the screens keep one
/// error type to handle. The code is `OFFLINE`, which nothing branches on
/// today; the message is what the student reads.
class ExamEngine {
  final ExamRepository _remote;
  final OfflineExam _local;

  const ExamEngine(this._remote, this._local);

  bool isLocal(String id) => OfflineExam.owns(id);

  OfflineExam get local => _local;

  Future<ExamSession> getSession(String id) => _run(
        id,
        online: () => _remote.getSession(id),
        offline: () => _local.getSession(id),
      );

  Future<void> saveAnswer(
    String id, {
    required int questionIndex,
    int? selectedOption,
    bool clearSelection = false,
    bool? markedForReview,
  }) =>
      _run(
        id,
        online: () => _remote.saveAnswer(
          id,
          questionIndex: questionIndex,
          selectedOption: selectedOption,
          clearSelection: clearSelection,
          markedForReview: markedForReview,
        ),
        offline: () => _local.saveAnswer(
          id,
          questionIndex: questionIndex,
          selectedOption: selectedOption,
          clearSelection: clearSelection,
          markedForReview: markedForReview,
        ),
      );

  Future<({int strikes, String status})> recordStrike(String id) => _run(
        id,
        online: () => _remote.recordStrike(id),
        offline: () => _local.recordStrike(id),
      );

  Future<ExamResult> submit(String id) => _run(
        id,
        online: () => _remote.submit(id),
        offline: () => _local.submit(id),
      );

  Future<ExamResult> getResult(String id) => _run(
        id,
        online: () => _remote.getResult(id),
        offline: () => _local.getResult(id),
      );

  Future<T> _run<T>(
    String id, {
    required Future<T> Function() online,
    required Future<T> Function() offline,
  }) async {
    if (!isLocal(id)) return online();
    try {
      return await offline();
    } on OfflineExamException catch (error) {
      throw ApiException(status: 0, code: 'OFFLINE', message: error.message);
    }
  }
}

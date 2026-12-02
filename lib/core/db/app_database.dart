import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// The phone's own database: the offline-first store every screen can read
/// from with no connection.
///
/// - **Banks / BankQuestions**: downloaded subjects, answer key included,
///   shared by every account on the phone.
/// - **Attempts**: papers sat offline. `pending` ones are the outbox, waiting
///   to upload; sent ones are kept a while so their result still opens.
/// - **LiveSessions**: an offline paper in progress, saved on every answer.
/// - **Sessions**: this phone's copy of the student's exam history, pulled
///   from the server. History and stats read from here.
/// - **SyncCursors**: where each pull left off, per user.
@DataClassName('DbBank')
class Banks extends Table {
  TextColumn get subjectId => text()();
  TextColumn get subjectCode => text()();
  TextColumn get subjectTitle => text()();
  TextColumn get version => text()();
  IntColumn get questionCount => integer()();
  IntColumn get bytes => integer()();
  DateTimeColumn get downloadedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {subjectId};
}

@DataClassName('DbBankQuestion')
class BankQuestions extends Table {
  TextColumn get subjectId => text()();
  TextColumn get questionId => text()();
  IntColumn get position => integer()();

  /// The question as JSON (stem, options, answer, explanation, topic).
  TextColumn get data => text()();

  @override
  Set<Column> get primaryKey => {subjectId, questionId};
}

@DataClassName('DbAttempt')
class Attempts extends Table {
  TextColumn get clientId => text()();
  TextColumn get userId => text()();
  TextColumn get data => text()();
  BoolColumn get pending => boolean()();
  IntColumn get tries => integer().withDefault(const Constant(0))();
  DateTimeColumn get submittedAt => dateTime()();
  DateTimeColumn get sentAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {clientId};
}

@DataClassName('DbLiveSession')
class LiveSessions extends Table {
  TextColumn get userId => text()();
  TextColumn get id => text()();
  TextColumn get data => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId, id};
}

@DataClassName('DbSession')
class Sessions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get subjectCode => text()();
  TextColumn get status => text()();
  IntColumn get score => integer().nullable()();
  IntColumn get correctCount => integer().nullable()();
  IntColumn get totalQuestions => integer()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get submittedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get clientId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DbSyncCursor')
class SyncCursors extends Table {
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {userId, name};
}

@DriftDatabase(
  tables: [Banks, BankQuestions, Attempts, LiveSessions, Sessions, SyncCursors],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// The real file on the phone.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'testflow'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS sessions_user_time '
            'ON sessions (user_id, started_at DESC)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS attempts_user_pending '
            'ON attempts (user_id, pending, submitted_at)',
          );
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

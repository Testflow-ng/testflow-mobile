// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BanksTable extends Banks with TableInfo<$BanksTable, DbBank> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BanksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _subjectIdMeta =
      const VerificationMeta('subjectId');
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
      'subject_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subjectCodeMeta =
      const VerificationMeta('subjectCode');
  @override
  late final GeneratedColumn<String> subjectCode = GeneratedColumn<String>(
      'subject_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subjectTitleMeta =
      const VerificationMeta('subjectTitle');
  @override
  late final GeneratedColumn<String> subjectTitle = GeneratedColumn<String>(
      'subject_title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
      'version', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _questionCountMeta =
      const VerificationMeta('questionCount');
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
      'question_count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
      'bytes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _downloadedAtMeta =
      const VerificationMeta('downloadedAt');
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
      'downloaded_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        subjectId,
        subjectCode,
        subjectTitle,
        version,
        questionCount,
        bytes,
        downloadedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'banks';
  @override
  VerificationContext validateIntegrity(Insertable<DbBank> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('subject_id')) {
      context.handle(_subjectIdMeta,
          subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta));
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('subject_code')) {
      context.handle(
          _subjectCodeMeta,
          subjectCode.isAcceptableOrUnknown(
              data['subject_code']!, _subjectCodeMeta));
    } else if (isInserting) {
      context.missing(_subjectCodeMeta);
    }
    if (data.containsKey('subject_title')) {
      context.handle(
          _subjectTitleMeta,
          subjectTitle.isAcceptableOrUnknown(
              data['subject_title']!, _subjectTitleMeta));
    } else if (isInserting) {
      context.missing(_subjectTitleMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('question_count')) {
      context.handle(
          _questionCountMeta,
          questionCount.isAcceptableOrUnknown(
              data['question_count']!, _questionCountMeta));
    } else if (isInserting) {
      context.missing(_questionCountMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
          _bytesMeta, bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta));
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
          _downloadedAtMeta,
          downloadedAt.isAcceptableOrUnknown(
              data['downloaded_at']!, _downloadedAtMeta));
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {subjectId};
  @override
  DbBank map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbBank(
      subjectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject_id'])!,
      subjectCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject_code'])!,
      subjectTitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject_title'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}version'])!,
      questionCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}question_count'])!,
      bytes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}bytes'])!,
      downloadedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}downloaded_at'])!,
    );
  }

  @override
  $BanksTable createAlias(String alias) {
    return $BanksTable(attachedDatabase, alias);
  }
}

class DbBank extends DataClass implements Insertable<DbBank> {
  final String subjectId;
  final String subjectCode;
  final String subjectTitle;
  final String version;
  final int questionCount;
  final int bytes;
  final DateTime downloadedAt;
  const DbBank(
      {required this.subjectId,
      required this.subjectCode,
      required this.subjectTitle,
      required this.version,
      required this.questionCount,
      required this.bytes,
      required this.downloadedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['subject_id'] = Variable<String>(subjectId);
    map['subject_code'] = Variable<String>(subjectCode);
    map['subject_title'] = Variable<String>(subjectTitle);
    map['version'] = Variable<String>(version);
    map['question_count'] = Variable<int>(questionCount);
    map['bytes'] = Variable<int>(bytes);
    map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    return map;
  }

  BanksCompanion toCompanion(bool nullToAbsent) {
    return BanksCompanion(
      subjectId: Value(subjectId),
      subjectCode: Value(subjectCode),
      subjectTitle: Value(subjectTitle),
      version: Value(version),
      questionCount: Value(questionCount),
      bytes: Value(bytes),
      downloadedAt: Value(downloadedAt),
    );
  }

  factory DbBank.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbBank(
      subjectId: serializer.fromJson<String>(json['subjectId']),
      subjectCode: serializer.fromJson<String>(json['subjectCode']),
      subjectTitle: serializer.fromJson<String>(json['subjectTitle']),
      version: serializer.fromJson<String>(json['version']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      bytes: serializer.fromJson<int>(json['bytes']),
      downloadedAt: serializer.fromJson<DateTime>(json['downloadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'subjectId': serializer.toJson<String>(subjectId),
      'subjectCode': serializer.toJson<String>(subjectCode),
      'subjectTitle': serializer.toJson<String>(subjectTitle),
      'version': serializer.toJson<String>(version),
      'questionCount': serializer.toJson<int>(questionCount),
      'bytes': serializer.toJson<int>(bytes),
      'downloadedAt': serializer.toJson<DateTime>(downloadedAt),
    };
  }

  DbBank copyWith(
          {String? subjectId,
          String? subjectCode,
          String? subjectTitle,
          String? version,
          int? questionCount,
          int? bytes,
          DateTime? downloadedAt}) =>
      DbBank(
        subjectId: subjectId ?? this.subjectId,
        subjectCode: subjectCode ?? this.subjectCode,
        subjectTitle: subjectTitle ?? this.subjectTitle,
        version: version ?? this.version,
        questionCount: questionCount ?? this.questionCount,
        bytes: bytes ?? this.bytes,
        downloadedAt: downloadedAt ?? this.downloadedAt,
      );
  DbBank copyWithCompanion(BanksCompanion data) {
    return DbBank(
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      subjectCode:
          data.subjectCode.present ? data.subjectCode.value : this.subjectCode,
      subjectTitle: data.subjectTitle.present
          ? data.subjectTitle.value
          : this.subjectTitle,
      version: data.version.present ? data.version.value : this.version,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbBank(')
          ..write('subjectId: $subjectId, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('subjectTitle: $subjectTitle, ')
          ..write('version: $version, ')
          ..write('questionCount: $questionCount, ')
          ..write('bytes: $bytes, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(subjectId, subjectCode, subjectTitle, version,
      questionCount, bytes, downloadedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbBank &&
          other.subjectId == this.subjectId &&
          other.subjectCode == this.subjectCode &&
          other.subjectTitle == this.subjectTitle &&
          other.version == this.version &&
          other.questionCount == this.questionCount &&
          other.bytes == this.bytes &&
          other.downloadedAt == this.downloadedAt);
}

class BanksCompanion extends UpdateCompanion<DbBank> {
  final Value<String> subjectId;
  final Value<String> subjectCode;
  final Value<String> subjectTitle;
  final Value<String> version;
  final Value<int> questionCount;
  final Value<int> bytes;
  final Value<DateTime> downloadedAt;
  final Value<int> rowid;
  const BanksCompanion({
    this.subjectId = const Value.absent(),
    this.subjectCode = const Value.absent(),
    this.subjectTitle = const Value.absent(),
    this.version = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.bytes = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BanksCompanion.insert({
    required String subjectId,
    required String subjectCode,
    required String subjectTitle,
    required String version,
    required int questionCount,
    required int bytes,
    required DateTime downloadedAt,
    this.rowid = const Value.absent(),
  })  : subjectId = Value(subjectId),
        subjectCode = Value(subjectCode),
        subjectTitle = Value(subjectTitle),
        version = Value(version),
        questionCount = Value(questionCount),
        bytes = Value(bytes),
        downloadedAt = Value(downloadedAt);
  static Insertable<DbBank> custom({
    Expression<String>? subjectId,
    Expression<String>? subjectCode,
    Expression<String>? subjectTitle,
    Expression<String>? version,
    Expression<int>? questionCount,
    Expression<int>? bytes,
    Expression<DateTime>? downloadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (subjectId != null) 'subject_id': subjectId,
      if (subjectCode != null) 'subject_code': subjectCode,
      if (subjectTitle != null) 'subject_title': subjectTitle,
      if (version != null) 'version': version,
      if (questionCount != null) 'question_count': questionCount,
      if (bytes != null) 'bytes': bytes,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BanksCompanion copyWith(
      {Value<String>? subjectId,
      Value<String>? subjectCode,
      Value<String>? subjectTitle,
      Value<String>? version,
      Value<int>? questionCount,
      Value<int>? bytes,
      Value<DateTime>? downloadedAt,
      Value<int>? rowid}) {
    return BanksCompanion(
      subjectId: subjectId ?? this.subjectId,
      subjectCode: subjectCode ?? this.subjectCode,
      subjectTitle: subjectTitle ?? this.subjectTitle,
      version: version ?? this.version,
      questionCount: questionCount ?? this.questionCount,
      bytes: bytes ?? this.bytes,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (subjectCode.present) {
      map['subject_code'] = Variable<String>(subjectCode.value);
    }
    if (subjectTitle.present) {
      map['subject_title'] = Variable<String>(subjectTitle.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BanksCompanion(')
          ..write('subjectId: $subjectId, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('subjectTitle: $subjectTitle, ')
          ..write('version: $version, ')
          ..write('questionCount: $questionCount, ')
          ..write('bytes: $bytes, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BankQuestionsTable extends BankQuestions
    with TableInfo<$BankQuestionsTable, DbBankQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _subjectIdMeta =
      const VerificationMeta('subjectId');
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
      'subject_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _questionIdMeta =
      const VerificationMeta('questionId');
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
      'question_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
      'data', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [subjectId, questionId, position, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_questions';
  @override
  VerificationContext validateIntegrity(Insertable<DbBankQuestion> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('subject_id')) {
      context.handle(_subjectIdMeta,
          subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta));
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
          _questionIdMeta,
          questionId.isAcceptableOrUnknown(
              data['question_id']!, _questionIdMeta));
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
          _dataMeta, this.data.isAcceptableOrUnknown(data['data']!, _dataMeta));
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {subjectId, questionId};
  @override
  DbBankQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbBankQuestion(
      subjectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject_id'])!,
      questionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}question_id'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      data: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data'])!,
    );
  }

  @override
  $BankQuestionsTable createAlias(String alias) {
    return $BankQuestionsTable(attachedDatabase, alias);
  }
}

class DbBankQuestion extends DataClass implements Insertable<DbBankQuestion> {
  final String subjectId;
  final String questionId;
  final int position;

  /// The question as JSON (stem, options, answer, explanation, topic).
  final String data;
  const DbBankQuestion(
      {required this.subjectId,
      required this.questionId,
      required this.position,
      required this.data});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['subject_id'] = Variable<String>(subjectId);
    map['question_id'] = Variable<String>(questionId);
    map['position'] = Variable<int>(position);
    map['data'] = Variable<String>(data);
    return map;
  }

  BankQuestionsCompanion toCompanion(bool nullToAbsent) {
    return BankQuestionsCompanion(
      subjectId: Value(subjectId),
      questionId: Value(questionId),
      position: Value(position),
      data: Value(data),
    );
  }

  factory DbBankQuestion.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbBankQuestion(
      subjectId: serializer.fromJson<String>(json['subjectId']),
      questionId: serializer.fromJson<String>(json['questionId']),
      position: serializer.fromJson<int>(json['position']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'subjectId': serializer.toJson<String>(subjectId),
      'questionId': serializer.toJson<String>(questionId),
      'position': serializer.toJson<int>(position),
      'data': serializer.toJson<String>(data),
    };
  }

  DbBankQuestion copyWith(
          {String? subjectId,
          String? questionId,
          int? position,
          String? data}) =>
      DbBankQuestion(
        subjectId: subjectId ?? this.subjectId,
        questionId: questionId ?? this.questionId,
        position: position ?? this.position,
        data: data ?? this.data,
      );
  DbBankQuestion copyWithCompanion(BankQuestionsCompanion data) {
    return DbBankQuestion(
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      questionId:
          data.questionId.present ? data.questionId.value : this.questionId,
      position: data.position.present ? data.position.value : this.position,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbBankQuestion(')
          ..write('subjectId: $subjectId, ')
          ..write('questionId: $questionId, ')
          ..write('position: $position, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(subjectId, questionId, position, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbBankQuestion &&
          other.subjectId == this.subjectId &&
          other.questionId == this.questionId &&
          other.position == this.position &&
          other.data == this.data);
}

class BankQuestionsCompanion extends UpdateCompanion<DbBankQuestion> {
  final Value<String> subjectId;
  final Value<String> questionId;
  final Value<int> position;
  final Value<String> data;
  final Value<int> rowid;
  const BankQuestionsCompanion({
    this.subjectId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.position = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BankQuestionsCompanion.insert({
    required String subjectId,
    required String questionId,
    required int position,
    required String data,
    this.rowid = const Value.absent(),
  })  : subjectId = Value(subjectId),
        questionId = Value(questionId),
        position = Value(position),
        data = Value(data);
  static Insertable<DbBankQuestion> custom({
    Expression<String>? subjectId,
    Expression<String>? questionId,
    Expression<int>? position,
    Expression<String>? data,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (subjectId != null) 'subject_id': subjectId,
      if (questionId != null) 'question_id': questionId,
      if (position != null) 'position': position,
      if (data != null) 'data': data,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BankQuestionsCompanion copyWith(
      {Value<String>? subjectId,
      Value<String>? questionId,
      Value<int>? position,
      Value<String>? data,
      Value<int>? rowid}) {
    return BankQuestionsCompanion(
      subjectId: subjectId ?? this.subjectId,
      questionId: questionId ?? this.questionId,
      position: position ?? this.position,
      data: data ?? this.data,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankQuestionsCompanion(')
          ..write('subjectId: $subjectId, ')
          ..write('questionId: $questionId, ')
          ..write('position: $position, ')
          ..write('data: $data, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttemptsTable extends Attempts
    with TableInfo<$AttemptsTable, DbAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientIdMeta =
      const VerificationMeta('clientId');
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
      'client_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
      'data', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pendingMeta =
      const VerificationMeta('pending');
  @override
  late final GeneratedColumn<bool> pending = GeneratedColumn<bool>(
      'pending', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("pending" IN (0, 1))'));
  static const VerificationMeta _triesMeta = const VerificationMeta('tries');
  @override
  late final GeneratedColumn<int> tries = GeneratedColumn<int>(
      'tries', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _submittedAtMeta =
      const VerificationMeta('submittedAt');
  @override
  late final GeneratedColumn<DateTime> submittedAt = GeneratedColumn<DateTime>(
      'submitted_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<DateTime> sentAt = GeneratedColumn<DateTime>(
      'sent_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [clientId, userId, data, pending, tries, submittedAt, sentAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempts';
  @override
  VerificationContext validateIntegrity(Insertable<DbAttempt> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_id')) {
      context.handle(_clientIdMeta,
          clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta));
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
          _dataMeta, this.data.isAcceptableOrUnknown(data['data']!, _dataMeta));
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('pending')) {
      context.handle(_pendingMeta,
          pending.isAcceptableOrUnknown(data['pending']!, _pendingMeta));
    } else if (isInserting) {
      context.missing(_pendingMeta);
    }
    if (data.containsKey('tries')) {
      context.handle(
          _triesMeta, tries.isAcceptableOrUnknown(data['tries']!, _triesMeta));
    }
    if (data.containsKey('submitted_at')) {
      context.handle(
          _submittedAtMeta,
          submittedAt.isAcceptableOrUnknown(
              data['submitted_at']!, _submittedAtMeta));
    } else if (isInserting) {
      context.missing(_submittedAtMeta);
    }
    if (data.containsKey('sent_at')) {
      context.handle(_sentAtMeta,
          sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientId};
  @override
  DbAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbAttempt(
      clientId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}client_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      data: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data'])!,
      pending: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}pending'])!,
      tries: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tries'])!,
      submittedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}submitted_at'])!,
      sentAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}sent_at']),
    );
  }

  @override
  $AttemptsTable createAlias(String alias) {
    return $AttemptsTable(attachedDatabase, alias);
  }
}

class DbAttempt extends DataClass implements Insertable<DbAttempt> {
  final String clientId;
  final String userId;
  final String data;
  final bool pending;
  final int tries;
  final DateTime submittedAt;
  final DateTime? sentAt;
  const DbAttempt(
      {required this.clientId,
      required this.userId,
      required this.data,
      required this.pending,
      required this.tries,
      required this.submittedAt,
      this.sentAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_id'] = Variable<String>(clientId);
    map['user_id'] = Variable<String>(userId);
    map['data'] = Variable<String>(data);
    map['pending'] = Variable<bool>(pending);
    map['tries'] = Variable<int>(tries);
    map['submitted_at'] = Variable<DateTime>(submittedAt);
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<DateTime>(sentAt);
    }
    return map;
  }

  AttemptsCompanion toCompanion(bool nullToAbsent) {
    return AttemptsCompanion(
      clientId: Value(clientId),
      userId: Value(userId),
      data: Value(data),
      pending: Value(pending),
      tries: Value(tries),
      submittedAt: Value(submittedAt),
      sentAt:
          sentAt == null && nullToAbsent ? const Value.absent() : Value(sentAt),
    );
  }

  factory DbAttempt.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbAttempt(
      clientId: serializer.fromJson<String>(json['clientId']),
      userId: serializer.fromJson<String>(json['userId']),
      data: serializer.fromJson<String>(json['data']),
      pending: serializer.fromJson<bool>(json['pending']),
      tries: serializer.fromJson<int>(json['tries']),
      submittedAt: serializer.fromJson<DateTime>(json['submittedAt']),
      sentAt: serializer.fromJson<DateTime?>(json['sentAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientId': serializer.toJson<String>(clientId),
      'userId': serializer.toJson<String>(userId),
      'data': serializer.toJson<String>(data),
      'pending': serializer.toJson<bool>(pending),
      'tries': serializer.toJson<int>(tries),
      'submittedAt': serializer.toJson<DateTime>(submittedAt),
      'sentAt': serializer.toJson<DateTime?>(sentAt),
    };
  }

  DbAttempt copyWith(
          {String? clientId,
          String? userId,
          String? data,
          bool? pending,
          int? tries,
          DateTime? submittedAt,
          Value<DateTime?> sentAt = const Value.absent()}) =>
      DbAttempt(
        clientId: clientId ?? this.clientId,
        userId: userId ?? this.userId,
        data: data ?? this.data,
        pending: pending ?? this.pending,
        tries: tries ?? this.tries,
        submittedAt: submittedAt ?? this.submittedAt,
        sentAt: sentAt.present ? sentAt.value : this.sentAt,
      );
  DbAttempt copyWithCompanion(AttemptsCompanion data) {
    return DbAttempt(
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      userId: data.userId.present ? data.userId.value : this.userId,
      data: data.data.present ? data.data.value : this.data,
      pending: data.pending.present ? data.pending.value : this.pending,
      tries: data.tries.present ? data.tries.value : this.tries,
      submittedAt:
          data.submittedAt.present ? data.submittedAt.value : this.submittedAt,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbAttempt(')
          ..write('clientId: $clientId, ')
          ..write('userId: $userId, ')
          ..write('data: $data, ')
          ..write('pending: $pending, ')
          ..write('tries: $tries, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('sentAt: $sentAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(clientId, userId, data, pending, tries, submittedAt, sentAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbAttempt &&
          other.clientId == this.clientId &&
          other.userId == this.userId &&
          other.data == this.data &&
          other.pending == this.pending &&
          other.tries == this.tries &&
          other.submittedAt == this.submittedAt &&
          other.sentAt == this.sentAt);
}

class AttemptsCompanion extends UpdateCompanion<DbAttempt> {
  final Value<String> clientId;
  final Value<String> userId;
  final Value<String> data;
  final Value<bool> pending;
  final Value<int> tries;
  final Value<DateTime> submittedAt;
  final Value<DateTime?> sentAt;
  final Value<int> rowid;
  const AttemptsCompanion({
    this.clientId = const Value.absent(),
    this.userId = const Value.absent(),
    this.data = const Value.absent(),
    this.pending = const Value.absent(),
    this.tries = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttemptsCompanion.insert({
    required String clientId,
    required String userId,
    required String data,
    required bool pending,
    this.tries = const Value.absent(),
    required DateTime submittedAt,
    this.sentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : clientId = Value(clientId),
        userId = Value(userId),
        data = Value(data),
        pending = Value(pending),
        submittedAt = Value(submittedAt);
  static Insertable<DbAttempt> custom({
    Expression<String>? clientId,
    Expression<String>? userId,
    Expression<String>? data,
    Expression<bool>? pending,
    Expression<int>? tries,
    Expression<DateTime>? submittedAt,
    Expression<DateTime>? sentAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientId != null) 'client_id': clientId,
      if (userId != null) 'user_id': userId,
      if (data != null) 'data': data,
      if (pending != null) 'pending': pending,
      if (tries != null) 'tries': tries,
      if (submittedAt != null) 'submitted_at': submittedAt,
      if (sentAt != null) 'sent_at': sentAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttemptsCompanion copyWith(
      {Value<String>? clientId,
      Value<String>? userId,
      Value<String>? data,
      Value<bool>? pending,
      Value<int>? tries,
      Value<DateTime>? submittedAt,
      Value<DateTime?>? sentAt,
      Value<int>? rowid}) {
    return AttemptsCompanion(
      clientId: clientId ?? this.clientId,
      userId: userId ?? this.userId,
      data: data ?? this.data,
      pending: pending ?? this.pending,
      tries: tries ?? this.tries,
      submittedAt: submittedAt ?? this.submittedAt,
      sentAt: sentAt ?? this.sentAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (pending.present) {
      map['pending'] = Variable<bool>(pending.value);
    }
    if (tries.present) {
      map['tries'] = Variable<int>(tries.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<DateTime>(submittedAt.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<DateTime>(sentAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptsCompanion(')
          ..write('clientId: $clientId, ')
          ..write('userId: $userId, ')
          ..write('data: $data, ')
          ..write('pending: $pending, ')
          ..write('tries: $tries, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('sentAt: $sentAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LiveSessionsTable extends LiveSessions
    with TableInfo<$LiveSessionsTable, DbLiveSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LiveSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
      'data', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [userId, id, data, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'live_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<DbLiveSession> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
          _dataMeta, this.data.isAcceptableOrUnknown(data['data']!, _dataMeta));
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, id};
  @override
  DbLiveSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbLiveSession(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      data: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LiveSessionsTable createAlias(String alias) {
    return $LiveSessionsTable(attachedDatabase, alias);
  }
}

class DbLiveSession extends DataClass implements Insertable<DbLiveSession> {
  final String userId;
  final String id;
  final String data;
  final DateTime updatedAt;
  const DbLiveSession(
      {required this.userId,
      required this.id,
      required this.data,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['id'] = Variable<String>(id);
    map['data'] = Variable<String>(data);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LiveSessionsCompanion toCompanion(bool nullToAbsent) {
    return LiveSessionsCompanion(
      userId: Value(userId),
      id: Value(id),
      data: Value(data),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbLiveSession.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbLiveSession(
      userId: serializer.fromJson<String>(json['userId']),
      id: serializer.fromJson<String>(json['id']),
      data: serializer.fromJson<String>(json['data']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'id': serializer.toJson<String>(id),
      'data': serializer.toJson<String>(data),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DbLiveSession copyWith(
          {String? userId, String? id, String? data, DateTime? updatedAt}) =>
      DbLiveSession(
        userId: userId ?? this.userId,
        id: id ?? this.id,
        data: data ?? this.data,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  DbLiveSession copyWithCompanion(LiveSessionsCompanion data) {
    return DbLiveSession(
      userId: data.userId.present ? data.userId.value : this.userId,
      id: data.id.present ? data.id.value : this.id,
      data: data.data.present ? data.data.value : this.data,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbLiveSession(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('data: $data, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, id, data, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbLiveSession &&
          other.userId == this.userId &&
          other.id == this.id &&
          other.data == this.data &&
          other.updatedAt == this.updatedAt);
}

class LiveSessionsCompanion extends UpdateCompanion<DbLiveSession> {
  final Value<String> userId;
  final Value<String> id;
  final Value<String> data;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LiveSessionsCompanion({
    this.userId = const Value.absent(),
    this.id = const Value.absent(),
    this.data = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LiveSessionsCompanion.insert({
    required String userId,
    required String id,
    required String data,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        id = Value(id),
        data = Value(data),
        updatedAt = Value(updatedAt);
  static Insertable<DbLiveSession> custom({
    Expression<String>? userId,
    Expression<String>? id,
    Expression<String>? data,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (id != null) 'id': id,
      if (data != null) 'data': data,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LiveSessionsCompanion copyWith(
      {Value<String>? userId,
      Value<String>? id,
      Value<String>? data,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LiveSessionsCompanion(
      userId: userId ?? this.userId,
      id: id ?? this.id,
      data: data ?? this.data,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LiveSessionsCompanion(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('data: $data, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, DbSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subjectCodeMeta =
      const VerificationMeta('subjectCode');
  @override
  late final GeneratedColumn<String> subjectCode = GeneratedColumn<String>(
      'subject_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
      'score', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _correctCountMeta =
      const VerificationMeta('correctCount');
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
      'correct_count', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _totalQuestionsMeta =
      const VerificationMeta('totalQuestions');
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
      'total_questions', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
      'started_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _submittedAtMeta =
      const VerificationMeta('submittedAt');
  @override
  late final GeneratedColumn<DateTime> submittedAt = GeneratedColumn<DateTime>(
      'submitted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _clientIdMeta =
      const VerificationMeta('clientId');
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
      'client_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        subjectCode,
        status,
        score,
        correctCount,
        totalQuestions,
        startedAt,
        submittedAt,
        updatedAt,
        clientId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(Insertable<DbSession> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('subject_code')) {
      context.handle(
          _subjectCodeMeta,
          subjectCode.isAcceptableOrUnknown(
              data['subject_code']!, _subjectCodeMeta));
    } else if (isInserting) {
      context.missing(_subjectCodeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
          _scoreMeta, score.isAcceptableOrUnknown(data['score']!, _scoreMeta));
    }
    if (data.containsKey('correct_count')) {
      context.handle(
          _correctCountMeta,
          correctCount.isAcceptableOrUnknown(
              data['correct_count']!, _correctCountMeta));
    }
    if (data.containsKey('total_questions')) {
      context.handle(
          _totalQuestionsMeta,
          totalQuestions.isAcceptableOrUnknown(
              data['total_questions']!, _totalQuestionsMeta));
    } else if (isInserting) {
      context.missing(_totalQuestionsMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    }
    if (data.containsKey('submitted_at')) {
      context.handle(
          _submittedAtMeta,
          submittedAt.isAcceptableOrUnknown(
              data['submitted_at']!, _submittedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('client_id')) {
      context.handle(_clientIdMeta,
          clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbSession(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      subjectCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject_code'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}score']),
      correctCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}correct_count']),
      totalQuestions: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_questions'])!,
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}started_at']),
      submittedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}submitted_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
      clientId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}client_id']),
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class DbSession extends DataClass implements Insertable<DbSession> {
  final String id;
  final String userId;
  final String subjectCode;
  final String status;
  final int? score;
  final int? correctCount;
  final int totalQuestions;
  final DateTime? startedAt;
  final DateTime? submittedAt;
  final DateTime? updatedAt;
  final String? clientId;
  const DbSession(
      {required this.id,
      required this.userId,
      required this.subjectCode,
      required this.status,
      this.score,
      this.correctCount,
      required this.totalQuestions,
      this.startedAt,
      this.submittedAt,
      this.updatedAt,
      this.clientId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['subject_code'] = Variable<String>(subjectCode);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<int>(score);
    }
    if (!nullToAbsent || correctCount != null) {
      map['correct_count'] = Variable<int>(correctCount);
    }
    map['total_questions'] = Variable<int>(totalQuestions);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || submittedAt != null) {
      map['submitted_at'] = Variable<DateTime>(submittedAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    if (!nullToAbsent || clientId != null) {
      map['client_id'] = Variable<String>(clientId);
    }
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      userId: Value(userId),
      subjectCode: Value(subjectCode),
      status: Value(status),
      score:
          score == null && nullToAbsent ? const Value.absent() : Value(score),
      correctCount: correctCount == null && nullToAbsent
          ? const Value.absent()
          : Value(correctCount),
      totalQuestions: Value(totalQuestions),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      submittedAt: submittedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(submittedAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      clientId: clientId == null && nullToAbsent
          ? const Value.absent()
          : Value(clientId),
    );
  }

  factory DbSession.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbSession(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      subjectCode: serializer.fromJson<String>(json['subjectCode']),
      status: serializer.fromJson<String>(json['status']),
      score: serializer.fromJson<int?>(json['score']),
      correctCount: serializer.fromJson<int?>(json['correctCount']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      submittedAt: serializer.fromJson<DateTime?>(json['submittedAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      clientId: serializer.fromJson<String?>(json['clientId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'subjectCode': serializer.toJson<String>(subjectCode),
      'status': serializer.toJson<String>(status),
      'score': serializer.toJson<int?>(score),
      'correctCount': serializer.toJson<int?>(correctCount),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'submittedAt': serializer.toJson<DateTime?>(submittedAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'clientId': serializer.toJson<String?>(clientId),
    };
  }

  DbSession copyWith(
          {String? id,
          String? userId,
          String? subjectCode,
          String? status,
          Value<int?> score = const Value.absent(),
          Value<int?> correctCount = const Value.absent(),
          int? totalQuestions,
          Value<DateTime?> startedAt = const Value.absent(),
          Value<DateTime?> submittedAt = const Value.absent(),
          Value<DateTime?> updatedAt = const Value.absent(),
          Value<String?> clientId = const Value.absent()}) =>
      DbSession(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        subjectCode: subjectCode ?? this.subjectCode,
        status: status ?? this.status,
        score: score.present ? score.value : this.score,
        correctCount:
            correctCount.present ? correctCount.value : this.correctCount,
        totalQuestions: totalQuestions ?? this.totalQuestions,
        startedAt: startedAt.present ? startedAt.value : this.startedAt,
        submittedAt: submittedAt.present ? submittedAt.value : this.submittedAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
        clientId: clientId.present ? clientId.value : this.clientId,
      );
  DbSession copyWithCompanion(SessionsCompanion data) {
    return DbSession(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      subjectCode:
          data.subjectCode.present ? data.subjectCode.value : this.subjectCode,
      status: data.status.present ? data.status.value : this.status,
      score: data.score.present ? data.score.value : this.score,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      submittedAt:
          data.submittedAt.present ? data.submittedAt.value : this.submittedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbSession(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('status: $status, ')
          ..write('score: $score, ')
          ..write('correctCount: $correctCount, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('startedAt: $startedAt, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('clientId: $clientId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      subjectCode,
      status,
      score,
      correctCount,
      totalQuestions,
      startedAt,
      submittedAt,
      updatedAt,
      clientId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbSession &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.subjectCode == this.subjectCode &&
          other.status == this.status &&
          other.score == this.score &&
          other.correctCount == this.correctCount &&
          other.totalQuestions == this.totalQuestions &&
          other.startedAt == this.startedAt &&
          other.submittedAt == this.submittedAt &&
          other.updatedAt == this.updatedAt &&
          other.clientId == this.clientId);
}

class SessionsCompanion extends UpdateCompanion<DbSession> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> subjectCode;
  final Value<String> status;
  final Value<int?> score;
  final Value<int?> correctCount;
  final Value<int> totalQuestions;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> submittedAt;
  final Value<DateTime?> updatedAt;
  final Value<String?> clientId;
  final Value<int> rowid;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.subjectCode = const Value.absent(),
    this.status = const Value.absent(),
    this.score = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.clientId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    required String id,
    required String userId,
    required String subjectCode,
    required String status,
    this.score = const Value.absent(),
    this.correctCount = const Value.absent(),
    required int totalQuestions,
    this.startedAt = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.clientId = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        subjectCode = Value(subjectCode),
        status = Value(status),
        totalQuestions = Value(totalQuestions);
  static Insertable<DbSession> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? subjectCode,
    Expression<String>? status,
    Expression<int>? score,
    Expression<int>? correctCount,
    Expression<int>? totalQuestions,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? submittedAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? clientId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (subjectCode != null) 'subject_code': subjectCode,
      if (status != null) 'status': status,
      if (score != null) 'score': score,
      if (correctCount != null) 'correct_count': correctCount,
      if (totalQuestions != null) 'total_questions': totalQuestions,
      if (startedAt != null) 'started_at': startedAt,
      if (submittedAt != null) 'submitted_at': submittedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (clientId != null) 'client_id': clientId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? subjectCode,
      Value<String>? status,
      Value<int?>? score,
      Value<int?>? correctCount,
      Value<int>? totalQuestions,
      Value<DateTime?>? startedAt,
      Value<DateTime?>? submittedAt,
      Value<DateTime?>? updatedAt,
      Value<String?>? clientId,
      Value<int>? rowid}) {
    return SessionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      subjectCode: subjectCode ?? this.subjectCode,
      status: status ?? this.status,
      score: score ?? this.score,
      correctCount: correctCount ?? this.correctCount,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      startedAt: startedAt ?? this.startedAt,
      submittedAt: submittedAt ?? this.submittedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      clientId: clientId ?? this.clientId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (subjectCode.present) {
      map['subject_code'] = Variable<String>(subjectCode.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<DateTime>(submittedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('status: $status, ')
          ..write('score: $score, ')
          ..write('correctCount: $correctCount, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('startedAt: $startedAt, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('clientId: $clientId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncCursorsTable extends SyncCursors
    with TableInfo<$SyncCursorsTable, DbSyncCursor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [userId, name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_cursors';
  @override
  VerificationContext validateIntegrity(Insertable<DbSyncCursor> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, name};
  @override
  DbSyncCursor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbSyncCursor(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SyncCursorsTable createAlias(String alias) {
    return $SyncCursorsTable(attachedDatabase, alias);
  }
}

class DbSyncCursor extends DataClass implements Insertable<DbSyncCursor> {
  final String userId;
  final String name;
  final String value;
  const DbSyncCursor(
      {required this.userId, required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncCursorsCompanion toCompanion(bool nullToAbsent) {
    return SyncCursorsCompanion(
      userId: Value(userId),
      name: Value(name),
      value: Value(value),
    );
  }

  factory DbSyncCursor.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbSyncCursor(
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  DbSyncCursor copyWith({String? userId, String? name, String? value}) =>
      DbSyncCursor(
        userId: userId ?? this.userId,
        name: name ?? this.name,
        value: value ?? this.value,
      );
  DbSyncCursor copyWithCompanion(SyncCursorsCompanion data) {
    return DbSyncCursor(
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbSyncCursor(')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbSyncCursor &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.value == this.value);
}

class SyncCursorsCompanion extends UpdateCompanion<DbSyncCursor> {
  final Value<String> userId;
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SyncCursorsCompanion({
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCursorsCompanion.insert({
    required String userId,
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        name = Value(name),
        value = Value(value);
  static Insertable<DbSyncCursor> custom({
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCursorsCompanion copyWith(
      {Value<String>? userId,
      Value<String>? name,
      Value<String>? value,
      Value<int>? rowid}) {
    return SyncCursorsCompanion(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorsCompanion(')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BanksTable banks = $BanksTable(this);
  late final $BankQuestionsTable bankQuestions = $BankQuestionsTable(this);
  late final $AttemptsTable attempts = $AttemptsTable(this);
  late final $LiveSessionsTable liveSessions = $LiveSessionsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $SyncCursorsTable syncCursors = $SyncCursorsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [banks, bankQuestions, attempts, liveSessions, sessions, syncCursors];
}

typedef $$BanksTableCreateCompanionBuilder = BanksCompanion Function({
  required String subjectId,
  required String subjectCode,
  required String subjectTitle,
  required String version,
  required int questionCount,
  required int bytes,
  required DateTime downloadedAt,
  Value<int> rowid,
});
typedef $$BanksTableUpdateCompanionBuilder = BanksCompanion Function({
  Value<String> subjectId,
  Value<String> subjectCode,
  Value<String> subjectTitle,
  Value<String> version,
  Value<int> questionCount,
  Value<int> bytes,
  Value<DateTime> downloadedAt,
  Value<int> rowid,
});

class $$BanksTableFilterComposer extends Composer<_$AppDatabase, $BanksTable> {
  $$BanksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get subjectId => $composableBuilder(
      column: $table.subjectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subjectCode => $composableBuilder(
      column: $table.subjectCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subjectTitle => $composableBuilder(
      column: $table.subjectTitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get questionCount => $composableBuilder(
      column: $table.questionCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bytes => $composableBuilder(
      column: $table.bytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
      column: $table.downloadedAt, builder: (column) => ColumnFilters(column));
}

class $$BanksTableOrderingComposer
    extends Composer<_$AppDatabase, $BanksTable> {
  $$BanksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get subjectId => $composableBuilder(
      column: $table.subjectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subjectCode => $composableBuilder(
      column: $table.subjectCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subjectTitle => $composableBuilder(
      column: $table.subjectTitle,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get questionCount => $composableBuilder(
      column: $table.questionCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bytes => $composableBuilder(
      column: $table.bytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
      column: $table.downloadedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$BanksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BanksTable> {
  $$BanksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get subjectCode => $composableBuilder(
      column: $table.subjectCode, builder: (column) => column);

  GeneratedColumn<String> get subjectTitle => $composableBuilder(
      column: $table.subjectTitle, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get questionCount => $composableBuilder(
      column: $table.questionCount, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
      column: $table.downloadedAt, builder: (column) => column);
}

class $$BanksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BanksTable,
    DbBank,
    $$BanksTableFilterComposer,
    $$BanksTableOrderingComposer,
    $$BanksTableAnnotationComposer,
    $$BanksTableCreateCompanionBuilder,
    $$BanksTableUpdateCompanionBuilder,
    (DbBank, BaseReferences<_$AppDatabase, $BanksTable, DbBank>),
    DbBank,
    PrefetchHooks Function()> {
  $$BanksTableTableManager(_$AppDatabase db, $BanksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BanksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BanksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BanksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> subjectId = const Value.absent(),
            Value<String> subjectCode = const Value.absent(),
            Value<String> subjectTitle = const Value.absent(),
            Value<String> version = const Value.absent(),
            Value<int> questionCount = const Value.absent(),
            Value<int> bytes = const Value.absent(),
            Value<DateTime> downloadedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BanksCompanion(
            subjectId: subjectId,
            subjectCode: subjectCode,
            subjectTitle: subjectTitle,
            version: version,
            questionCount: questionCount,
            bytes: bytes,
            downloadedAt: downloadedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String subjectId,
            required String subjectCode,
            required String subjectTitle,
            required String version,
            required int questionCount,
            required int bytes,
            required DateTime downloadedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BanksCompanion.insert(
            subjectId: subjectId,
            subjectCode: subjectCode,
            subjectTitle: subjectTitle,
            version: version,
            questionCount: questionCount,
            bytes: bytes,
            downloadedAt: downloadedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BanksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BanksTable,
    DbBank,
    $$BanksTableFilterComposer,
    $$BanksTableOrderingComposer,
    $$BanksTableAnnotationComposer,
    $$BanksTableCreateCompanionBuilder,
    $$BanksTableUpdateCompanionBuilder,
    (DbBank, BaseReferences<_$AppDatabase, $BanksTable, DbBank>),
    DbBank,
    PrefetchHooks Function()>;
typedef $$BankQuestionsTableCreateCompanionBuilder = BankQuestionsCompanion
    Function({
  required String subjectId,
  required String questionId,
  required int position,
  required String data,
  Value<int> rowid,
});
typedef $$BankQuestionsTableUpdateCompanionBuilder = BankQuestionsCompanion
    Function({
  Value<String> subjectId,
  Value<String> questionId,
  Value<int> position,
  Value<String> data,
  Value<int> rowid,
});

class $$BankQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $BankQuestionsTable> {
  $$BankQuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get subjectId => $composableBuilder(
      column: $table.subjectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get questionId => $composableBuilder(
      column: $table.questionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get data => $composableBuilder(
      column: $table.data, builder: (column) => ColumnFilters(column));
}

class $$BankQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $BankQuestionsTable> {
  $$BankQuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get subjectId => $composableBuilder(
      column: $table.subjectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get questionId => $composableBuilder(
      column: $table.questionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get data => $composableBuilder(
      column: $table.data, builder: (column) => ColumnOrderings(column));
}

class $$BankQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankQuestionsTable> {
  $$BankQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
      column: $table.questionId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$BankQuestionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BankQuestionsTable,
    DbBankQuestion,
    $$BankQuestionsTableFilterComposer,
    $$BankQuestionsTableOrderingComposer,
    $$BankQuestionsTableAnnotationComposer,
    $$BankQuestionsTableCreateCompanionBuilder,
    $$BankQuestionsTableUpdateCompanionBuilder,
    (
      DbBankQuestion,
      BaseReferences<_$AppDatabase, $BankQuestionsTable, DbBankQuestion>
    ),
    DbBankQuestion,
    PrefetchHooks Function()> {
  $$BankQuestionsTableTableManager(_$AppDatabase db, $BankQuestionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> subjectId = const Value.absent(),
            Value<String> questionId = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String> data = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BankQuestionsCompanion(
            subjectId: subjectId,
            questionId: questionId,
            position: position,
            data: data,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String subjectId,
            required String questionId,
            required int position,
            required String data,
            Value<int> rowid = const Value.absent(),
          }) =>
              BankQuestionsCompanion.insert(
            subjectId: subjectId,
            questionId: questionId,
            position: position,
            data: data,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BankQuestionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BankQuestionsTable,
    DbBankQuestion,
    $$BankQuestionsTableFilterComposer,
    $$BankQuestionsTableOrderingComposer,
    $$BankQuestionsTableAnnotationComposer,
    $$BankQuestionsTableCreateCompanionBuilder,
    $$BankQuestionsTableUpdateCompanionBuilder,
    (
      DbBankQuestion,
      BaseReferences<_$AppDatabase, $BankQuestionsTable, DbBankQuestion>
    ),
    DbBankQuestion,
    PrefetchHooks Function()>;
typedef $$AttemptsTableCreateCompanionBuilder = AttemptsCompanion Function({
  required String clientId,
  required String userId,
  required String data,
  required bool pending,
  Value<int> tries,
  required DateTime submittedAt,
  Value<DateTime?> sentAt,
  Value<int> rowid,
});
typedef $$AttemptsTableUpdateCompanionBuilder = AttemptsCompanion Function({
  Value<String> clientId,
  Value<String> userId,
  Value<String> data,
  Value<bool> pending,
  Value<int> tries,
  Value<DateTime> submittedAt,
  Value<DateTime?> sentAt,
  Value<int> rowid,
});

class $$AttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientId => $composableBuilder(
      column: $table.clientId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get data => $composableBuilder(
      column: $table.data, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pending => $composableBuilder(
      column: $table.pending, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tries => $composableBuilder(
      column: $table.tries, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get submittedAt => $composableBuilder(
      column: $table.submittedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get sentAt => $composableBuilder(
      column: $table.sentAt, builder: (column) => ColumnFilters(column));
}

class $$AttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientId => $composableBuilder(
      column: $table.clientId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get data => $composableBuilder(
      column: $table.data, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pending => $composableBuilder(
      column: $table.pending, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tries => $composableBuilder(
      column: $table.tries, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get submittedAt => $composableBuilder(
      column: $table.submittedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get sentAt => $composableBuilder(
      column: $table.sentAt, builder: (column) => ColumnOrderings(column));
}

class $$AttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<bool> get pending =>
      $composableBuilder(column: $table.pending, builder: (column) => column);

  GeneratedColumn<int> get tries =>
      $composableBuilder(column: $table.tries, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedAt => $composableBuilder(
      column: $table.submittedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);
}

class $$AttemptsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttemptsTable,
    DbAttempt,
    $$AttemptsTableFilterComposer,
    $$AttemptsTableOrderingComposer,
    $$AttemptsTableAnnotationComposer,
    $$AttemptsTableCreateCompanionBuilder,
    $$AttemptsTableUpdateCompanionBuilder,
    (DbAttempt, BaseReferences<_$AppDatabase, $AttemptsTable, DbAttempt>),
    DbAttempt,
    PrefetchHooks Function()> {
  $$AttemptsTableTableManager(_$AppDatabase db, $AttemptsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clientId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> data = const Value.absent(),
            Value<bool> pending = const Value.absent(),
            Value<int> tries = const Value.absent(),
            Value<DateTime> submittedAt = const Value.absent(),
            Value<DateTime?> sentAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttemptsCompanion(
            clientId: clientId,
            userId: userId,
            data: data,
            pending: pending,
            tries: tries,
            submittedAt: submittedAt,
            sentAt: sentAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String clientId,
            required String userId,
            required String data,
            required bool pending,
            Value<int> tries = const Value.absent(),
            required DateTime submittedAt,
            Value<DateTime?> sentAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttemptsCompanion.insert(
            clientId: clientId,
            userId: userId,
            data: data,
            pending: pending,
            tries: tries,
            submittedAt: submittedAt,
            sentAt: sentAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AttemptsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AttemptsTable,
    DbAttempt,
    $$AttemptsTableFilterComposer,
    $$AttemptsTableOrderingComposer,
    $$AttemptsTableAnnotationComposer,
    $$AttemptsTableCreateCompanionBuilder,
    $$AttemptsTableUpdateCompanionBuilder,
    (DbAttempt, BaseReferences<_$AppDatabase, $AttemptsTable, DbAttempt>),
    DbAttempt,
    PrefetchHooks Function()>;
typedef $$LiveSessionsTableCreateCompanionBuilder = LiveSessionsCompanion
    Function({
  required String userId,
  required String id,
  required String data,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$LiveSessionsTableUpdateCompanionBuilder = LiveSessionsCompanion
    Function({
  Value<String> userId,
  Value<String> id,
  Value<String> data,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$LiveSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $LiveSessionsTable> {
  $$LiveSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get data => $composableBuilder(
      column: $table.data, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LiveSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LiveSessionsTable> {
  $$LiveSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get data => $composableBuilder(
      column: $table.data, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LiveSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LiveSessionsTable> {
  $$LiveSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LiveSessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LiveSessionsTable,
    DbLiveSession,
    $$LiveSessionsTableFilterComposer,
    $$LiveSessionsTableOrderingComposer,
    $$LiveSessionsTableAnnotationComposer,
    $$LiveSessionsTableCreateCompanionBuilder,
    $$LiveSessionsTableUpdateCompanionBuilder,
    (
      DbLiveSession,
      BaseReferences<_$AppDatabase, $LiveSessionsTable, DbLiveSession>
    ),
    DbLiveSession,
    PrefetchHooks Function()> {
  $$LiveSessionsTableTableManager(_$AppDatabase db, $LiveSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LiveSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LiveSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LiveSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> data = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LiveSessionsCompanion(
            userId: userId,
            id: id,
            data: data,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            required String id,
            required String data,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LiveSessionsCompanion.insert(
            userId: userId,
            id: id,
            data: data,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LiveSessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LiveSessionsTable,
    DbLiveSession,
    $$LiveSessionsTableFilterComposer,
    $$LiveSessionsTableOrderingComposer,
    $$LiveSessionsTableAnnotationComposer,
    $$LiveSessionsTableCreateCompanionBuilder,
    $$LiveSessionsTableUpdateCompanionBuilder,
    (
      DbLiveSession,
      BaseReferences<_$AppDatabase, $LiveSessionsTable, DbLiveSession>
    ),
    DbLiveSession,
    PrefetchHooks Function()>;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  required String id,
  required String userId,
  required String subjectCode,
  required String status,
  Value<int?> score,
  Value<int?> correctCount,
  required int totalQuestions,
  Value<DateTime?> startedAt,
  Value<DateTime?> submittedAt,
  Value<DateTime?> updatedAt,
  Value<String?> clientId,
  Value<int> rowid,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> subjectCode,
  Value<String> status,
  Value<int?> score,
  Value<int?> correctCount,
  Value<int> totalQuestions,
  Value<DateTime?> startedAt,
  Value<DateTime?> submittedAt,
  Value<DateTime?> updatedAt,
  Value<String?> clientId,
  Value<int> rowid,
});

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subjectCode => $composableBuilder(
      column: $table.subjectCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get correctCount => $composableBuilder(
      column: $table.correctCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalQuestions => $composableBuilder(
      column: $table.totalQuestions,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get submittedAt => $composableBuilder(
      column: $table.submittedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientId => $composableBuilder(
      column: $table.clientId, builder: (column) => ColumnFilters(column));
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subjectCode => $composableBuilder(
      column: $table.subjectCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get correctCount => $composableBuilder(
      column: $table.correctCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
      column: $table.totalQuestions,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get submittedAt => $composableBuilder(
      column: $table.submittedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientId => $composableBuilder(
      column: $table.clientId, builder: (column) => ColumnOrderings(column));
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get subjectCode => $composableBuilder(
      column: $table.subjectCode, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get correctCount => $composableBuilder(
      column: $table.correctCount, builder: (column) => column);

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
      column: $table.totalQuestions, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedAt => $composableBuilder(
      column: $table.submittedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);
}

class $$SessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SessionsTable,
    DbSession,
    $$SessionsTableFilterComposer,
    $$SessionsTableOrderingComposer,
    $$SessionsTableAnnotationComposer,
    $$SessionsTableCreateCompanionBuilder,
    $$SessionsTableUpdateCompanionBuilder,
    (DbSession, BaseReferences<_$AppDatabase, $SessionsTable, DbSession>),
    DbSession,
    PrefetchHooks Function()> {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> subjectCode = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> score = const Value.absent(),
            Value<int?> correctCount = const Value.absent(),
            Value<int> totalQuestions = const Value.absent(),
            Value<DateTime?> startedAt = const Value.absent(),
            Value<DateTime?> submittedAt = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<String?> clientId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SessionsCompanion(
            id: id,
            userId: userId,
            subjectCode: subjectCode,
            status: status,
            score: score,
            correctCount: correctCount,
            totalQuestions: totalQuestions,
            startedAt: startedAt,
            submittedAt: submittedAt,
            updatedAt: updatedAt,
            clientId: clientId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String subjectCode,
            required String status,
            Value<int?> score = const Value.absent(),
            Value<int?> correctCount = const Value.absent(),
            required int totalQuestions,
            Value<DateTime?> startedAt = const Value.absent(),
            Value<DateTime?> submittedAt = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<String?> clientId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SessionsCompanion.insert(
            id: id,
            userId: userId,
            subjectCode: subjectCode,
            status: status,
            score: score,
            correctCount: correctCount,
            totalQuestions: totalQuestions,
            startedAt: startedAt,
            submittedAt: submittedAt,
            updatedAt: updatedAt,
            clientId: clientId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SessionsTable,
    DbSession,
    $$SessionsTableFilterComposer,
    $$SessionsTableOrderingComposer,
    $$SessionsTableAnnotationComposer,
    $$SessionsTableCreateCompanionBuilder,
    $$SessionsTableUpdateCompanionBuilder,
    (DbSession, BaseReferences<_$AppDatabase, $SessionsTable, DbSession>),
    DbSession,
    PrefetchHooks Function()>;
typedef $$SyncCursorsTableCreateCompanionBuilder = SyncCursorsCompanion
    Function({
  required String userId,
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $$SyncCursorsTableUpdateCompanionBuilder = SyncCursorsCompanion
    Function({
  Value<String> userId,
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncCursorsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SyncCursorsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SyncCursorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncCursorsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncCursorsTable,
    DbSyncCursor,
    $$SyncCursorsTableFilterComposer,
    $$SyncCursorsTableOrderingComposer,
    $$SyncCursorsTableAnnotationComposer,
    $$SyncCursorsTableCreateCompanionBuilder,
    $$SyncCursorsTableUpdateCompanionBuilder,
    (
      DbSyncCursor,
      BaseReferences<_$AppDatabase, $SyncCursorsTable, DbSyncCursor>
    ),
    DbSyncCursor,
    PrefetchHooks Function()> {
  $$SyncCursorsTableTableManager(_$AppDatabase db, $SyncCursorsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCursorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCursorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCursorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncCursorsCompanion(
            userId: userId,
            name: name,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            required String name,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncCursorsCompanion.insert(
            userId: userId,
            name: name,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncCursorsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncCursorsTable,
    DbSyncCursor,
    $$SyncCursorsTableFilterComposer,
    $$SyncCursorsTableOrderingComposer,
    $$SyncCursorsTableAnnotationComposer,
    $$SyncCursorsTableCreateCompanionBuilder,
    $$SyncCursorsTableUpdateCompanionBuilder,
    (
      DbSyncCursor,
      BaseReferences<_$AppDatabase, $SyncCursorsTable, DbSyncCursor>
    ),
    DbSyncCursor,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BanksTableTableManager get banks =>
      $$BanksTableTableManager(_db, _db.banks);
  $$BankQuestionsTableTableManager get bankQuestions =>
      $$BankQuestionsTableTableManager(_db, _db.bankQuestions);
  $$AttemptsTableTableManager get attempts =>
      $$AttemptsTableTableManager(_db, _db.attempts);
  $$LiveSessionsTableTableManager get liveSessions =>
      $$LiveSessionsTableTableManager(_db, _db.liveSessions);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$SyncCursorsTableTableManager get syncCursors =>
      $$SyncCursorsTableTableManager(_db, _db.syncCursors);
}

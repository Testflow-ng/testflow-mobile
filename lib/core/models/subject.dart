class Subject {
  final String id;
  final String code;
  final String title;
  final String? description;
  final String? level;
  final int questionCount;

  const Subject({
    required this.id,
    required this.code,
    required this.title,
    this.description,
    this.level,
    required this.questionCount,
  });

  /// The title, unless it is just the code again.
  ///
  /// Plenty of rows in the question bank have no real title, so `title` comes
  /// back as the code — and the UI printed "AGG102" as the badge and "AGG102"
  /// again as the name directly under it. Null here means "there is no title
  /// worth showing", and the callers lay out accordingly.
  String? get displayTitle {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return null;
    String squash(String v) =>
        v.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return squash(trimmed) == squash(code) ? null : trimmed;
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      code: json['code'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      level: json['level'] as String?,
      questionCount: (json['questionCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// The inverse of [Subject.fromJson], for the response cache.
  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'title': title,
        'description': description,
        'level': level,
        'questionCount': questionCount,
      };
}

/// A topic within a subject, as the server aggregates them from the question
/// bank. `id` may be null for questions filed with no topic at all.
class SubjectTopic {
  final String? id;
  final String name;
  final int totalQuestions;

  const SubjectTopic({
    this.id,
    required this.name,
    required this.totalQuestions,
  });

  factory SubjectTopic.fromJson(Map<String, dynamic> json) => SubjectTopic(
        id: json['id'] as String?,
        name: json['name'] as String? ?? 'General',
        totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      );
}

class LeaderboardEntry {
  final String? username;
  final String fullName;
  final int score;
  final int totalQuestions;
  final int timeTaken;

  const LeaderboardEntry({
    this.username,
    required this.fullName,
    required this.score,
    required this.totalQuestions,
    required this.timeTaken,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      username: json['username'] as String?,
      fullName: json['fullName'] as String? ?? 'Student',
      score: (json['score'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      timeTaken: (json['timeTaken'] as num?)?.toInt() ?? 0,
    );
  }
}

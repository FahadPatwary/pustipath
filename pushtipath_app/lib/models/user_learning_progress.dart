enum CompletionStatus { notStarted, inProgress, completed }

class UserLearningProgress {
  final String id;
  final String userId;
  final String videoId;
  final CompletionStatus completionStatus;
  final int currentPositionSeconds;
  final double? quizScore;
  final int quizAttempts;
  final int xpEarned;
  final List<String> badgesEarned;
  final DateTime? lastWatchedAt;
  final DateTime? completedAt;

  const UserLearningProgress({
    required this.id,
    required this.userId,
    required this.videoId,
    this.completionStatus = CompletionStatus.notStarted,
    this.currentPositionSeconds = 0,
    this.quizScore,
    this.quizAttempts = 0,
    this.xpEarned = 0,
    this.badgesEarned = const [],
    this.lastWatchedAt,
    this.completedAt,
  });

  bool get isCompleted => completionStatus == CompletionStatus.completed;
  bool get quizPassed => (quizScore ?? 0) >= 0.60;

  factory UserLearningProgress.fromJson(Map<String, dynamic> json) =>
      UserLearningProgress(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        videoId: json['video_id'] as String,
        completionStatus: _parseStatus(json['completion_status']),
        currentPositionSeconds:
            json['current_position_seconds'] as int? ?? 0,
        quizScore: (json['quiz_score'] as num?)?.toDouble(),
        quizAttempts: json['quiz_attempts'] as int? ?? 0,
        xpEarned: json['xp_earned'] as int? ?? 0,
        badgesEarned:
            (json['badges_earned'] as List<dynamic>?)?.cast<String>() ?? [],
        lastWatchedAt: json['last_watched_at'] != null
            ? DateTime.parse(json['last_watched_at'] as String)
            : null,
        completedAt: json['completed_at'] != null
            ? DateTime.parse(json['completed_at'] as String)
            : null,
      );

  static CompletionStatus _parseStatus(dynamic v) =>
      switch (v as String?) {
        'in_progress' => CompletionStatus.inProgress,
        'completed' => CompletionStatus.completed,
        _ => CompletionStatus.notStarted,
      };

  Map<String, dynamic> toUpsertJson() => {
        'user_id': userId,
        'video_id': videoId,
        'completion_status': completionStatus.name,
        'current_position_seconds': currentPositionSeconds,
        'quiz_score': quizScore,
        'quiz_attempts': quizAttempts,
        'xp_earned': xpEarned,
        'badges_earned': badgesEarned,
        'last_watched_at': lastWatchedAt?.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
      }..removeWhere((_, v) => v == null);
}

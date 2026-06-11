import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/features/academy/data/learning_module_data.dart';
import 'package:pushtipath_app/models/badge_model.dart';
import 'package:pushtipath_app/models/educational_video.dart';
import 'package:pushtipath_app/models/quiz.dart';
import 'package:pushtipath_app/models/user_gamification.dart';
import 'package:pushtipath_app/models/user_learning_progress.dart';
import 'package:pushtipath_app/services/content_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pushtipath_app/core/firebase/doc_utils.dart';
import 'package:pushtipath_app/core/firebase/firestore.dart';

class AcademyService extends ChangeNotifier {
  /// Module set used for lesson→module attribution. Prefers the live
  /// Firestore-authored modules; falls back to the bundled set.
  List<ModuleData> get _modulesForLookup =>
      ContentService.latestModules.isNotEmpty
          ? ContentService.latestModules
          : kLearningModules;

  DocumentReference<Map<String, dynamic>> _gamificationRef(String userId) =>
      db.collection('users').doc(userId).collection('gamification').doc('state');

  List<EducationalVideo> _videos = [];
  List<Quiz> _quizzes = [];
  List<UserLearningProgress> _progress = [];
  List<BadgeModel> _badges = [];
  UserGamification? _gamification;
  bool _isLoading = false;
  String? _error;

  List<EducationalVideo> get videos => List.unmodifiable(_videos);
  List<Quiz> get quizzes => List.unmodifiable(_quizzes);
  List<UserLearningProgress> get progress => List.unmodifiable(_progress);
  List<BadgeModel> get badges => List.unmodifiable(_badges);
  UserGamification? get gamification => _gamification;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalXp => _gamification?.totalXp ??
      _progress.fold(0, (sum, p) => sum + p.xpEarned);

  int get completedCount =>
      _progress.where((p) => p.isCompleted).length;

  // Fetch published videos, optionally filtered by category
  Future<void> fetchVideos({VideoCategory? category}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      Query<Map<String, dynamic>> q = db
          .collection('educational_videos')
          .where('is_published', isEqualTo: true);
      if (category != null) {
        q = q.where('category', isEqualTo: category.name);
      }
      final snap = await q.get();
      _videos = snap.docs.map((d) => EducationalVideo.fromJson(docToJson(d))).toList();
    } catch (e) {
      _error = 'Failed to load videos: $e';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch quizzes for a specific video (subcollection)
  Future<List<Quiz>> fetchQuizzes(String videoId) async {
    try {
      final snap = await db
          .collection('educational_videos')
          .doc(videoId)
          .collection('quizzes')
          .get();
      _quizzes = snap.docs.map((d) => Quiz.fromJson(docToJson(d))).toList();
      notifyListeners();
      return _quizzes;
    } catch (e) {
      debugPrint('fetchQuizzes error: $e');
      return [];
    }
  }

  DocumentReference<Map<String, dynamic>> _progressRef(
          String userId, String videoId) =>
      db
          .collection('users')
          .doc(userId)
          .collection('learning_progress')
          .doc(videoId);

  // Fetch learning progress for a user
  Future<void> fetchProgress(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final snap = await db
          .collection('users')
          .doc(userId)
          .collection('learning_progress')
          .get();
      _progress = snap.docs
          .map((d) => UserLearningProgress.fromJson(docToJson(d)))
          .toList();
    } catch (e) {
      debugPrint('fetchProgress error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Record video progress
  Future<void> updateVideoProgress({
    required String userId,
    required String videoId,
    required int positionSeconds,
    required int totalDurationSeconds,
  }) async {
    final isComplete = positionSeconds >= totalDurationSeconds * 0.9;
    try {
      await _progressRef(userId, videoId).set({
        'user_id': userId,
        'video_id': videoId,
        'current_position_seconds': positionSeconds,
        'completion_status': isComplete ? 'completed' : 'in_progress',
        if (isComplete) 'completed_at': FieldValue.serverTimestamp(),
        'last_watched_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await fetchProgress(userId);
    } catch (e) {
      debugPrint('updateVideoProgress error: $e');
    }
  }

  // Submit quiz answers and award XP
  Future<Map<String, dynamic>> submitQuiz({
    required String userId,
    required String videoId,
    required List<int> selectedAnswers,
    required List<Quiz> questions,
  }) async {
    int correct = 0;
    for (int i = 0; i < questions.length; i++) {
      if (i < selectedAnswers.length &&
          questions[i].isCorrect(selectedAnswers[i])) {
        correct++;
      }
    }
    final score = questions.isEmpty ? 0.0 : correct / questions.length;
    final passed = score >= 0.60;
    final xpEarned =
        passed ? questions.fold(0, (s, q) => s + q.xpReward) : 0;

    try {
      final attempts = _progress
              .firstWhere(
                (p) => p.videoId == videoId,
                orElse: () => UserLearningProgress(
                  id: '',
                  userId: userId,
                  videoId: videoId,
                ),
              )
              .quizAttempts +
          1;
      await _progressRef(userId, videoId).set({
        'user_id': userId,
        'video_id': videoId,
        'quiz_score': score,
        'quiz_attempts': attempts,
        'xp_earned': xpEarned,
        'completion_status': passed ? 'completed' : 'in_progress',
        if (passed) 'completed_at': FieldValue.serverTimestamp(),
        'last_watched_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await fetchProgress(userId);
    } catch (e) {
      debugPrint('submitQuiz error: $e');
    }

    return {
      'correct': correct,
      'total': questions.length,
      'score': score,
      'passed': passed,
      'xp_earned': xpEarned,
    };
  }

  // Fetch all badges
  Future<void> fetchBadges() async {
    try {
      final snap = await db.collection('badges').get();
      _badges = snap.docs.map((d) => BadgeModel.fromJson(docToJson(d))).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('fetchBadges error: $e');
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ── Lesson MCQ Quiz (module-based) ────────────────────────────────────────

  /// Fetches MCQ questions from DB for [lessonId]; falls back to local data.
  Future<List<LessonQuestion>> fetchLessonQuestions(String lessonId) async {
    // Prefer questions authored on lessons (Firestore modules / bundled).
    final local = _localQuestions(lessonId);
    if (local.isNotEmpty) return local;
    try {
      final snap = await db
          .collection('lesson_quiz_questions')
          .where('lesson_id', isEqualTo: lessonId)
          .get();
      if (snap.docs.isNotEmpty) {
        final docs = snap.docs.map((d) => docToJson(d)).toList()
          ..sort((a, b) => ((a['sort_order'] ?? 0) as num)
              .compareTo((b['sort_order'] ?? 0) as num));
        return docs.map((r) => LessonQuestion.fromJson(r)).toList();
      }
    } catch (e) {
      debugPrint('fetchLessonQuestions: $e');
    }
    return local;
  }

  List<LessonQuestion> _localQuestions(String lessonId) {
    for (final m in _modulesForLookup) {
      for (final l in m.lessons) {
        if (l.id == lessonId) return l.questions;
      }
    }
    return [];
  }

  /// Saves a lesson quiz attempt and updates gamification XP/streak.
  Future<Map<String, dynamic>> submitLessonQuiz({
    required String userId,
    required String lessonId,
    required int moduleId,
    required List<int> selectedAnswers,
    required List<LessonQuestion> questions,
  }) async {
    int correct = 0;
    for (int i = 0; i < questions.length; i++) {
      if (i < selectedAnswers.length &&
          selectedAnswers[i] == questions[i].correctIndex) {
        correct++;
      }
    }
    final total = questions.length;
    final score = total > 0 ? correct / total : 0.0;
    final passed = score >= 0.6;
    final isPerfect = correct == total && total > 0;

    int xpEarned = correct * 10;
    if (passed) xpEarned += 20;
    if (isPerfect) xpEarned += 50;

    // ── Step 1: Optimistic in-memory update so the UI reflects XP immediately.
    // This runs BEFORE any DB call so the result screen never shows stale data.
    _gamification ??= UserGamification(userId: userId);
    _applyGamificationLocally(
      lessonId: lessonId,
      moduleId: moduleId,
      xpToAdd: xpEarned,
      isPerfect: isPerfect,
    );
    notifyListeners();

    // ── Step 2: Persist attempt record (non-critical) to Firestore.
    try {
      await db.collection('lesson_quiz_attempts').add({
        'user_id': userId,
        'lesson_id': lessonId,
        'module_id': moduleId,
        'score': score,
        'correct_count': correct,
        'total_count': total,
        'xp_earned': xpEarned,
        'passed': passed,
        'answers': selectedAnswers,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('submitLessonQuiz attempt insert: $e');
    }

    // ── Step 3: Persist gamification to DB, then refresh from DB to confirm.
    // If DB write succeeds we sync the authoritative value; if it fails we keep
    // the optimistic state from Step 1.
    try {
      await _applyGamification(
        userId: userId,
        xpToAdd: xpEarned,
        lessonId: lessonId,
        moduleId: moduleId,
        isPerfect: isPerfect,
      );
      // Only overwrite local state with DB value if the write succeeded.
      await fetchGamification(userId);
    } catch (e) {
      debugPrint('submitLessonQuiz gamification DB sync failed (using local): $e');
      // Local state from Step 1 is already correct — no further action needed.
    }

    return {
      'correct': correct,
      'total': total,
      'score': score,
      'passed': passed,
      'xpEarned': xpEarned,
      'isPerfect': isPerfect,
    };
  }

  // ── Gamification ──────────────────────────────────────────────────────────

  Future<void> fetchGamification(String userId) async {
    try {
      final doc = await _gamificationRef(userId).get();
      if (doc.exists && doc.data() != null) {
        _gamification =
            UserGamification.fromJson({...doc.data()!, 'user_id': userId});
      } else {
        _gamification = UserGamification(userId: userId);
      }
    } catch (e) {
      debugPrint('fetchGamification: $e');
      _gamification ??= UserGamification(userId: userId);
    }
    notifyListeners();
  }

  // Optimistic in-memory update — mirrors the same logic as _applyGamification.
  void _applyGamificationLocally({
    required String lessonId,
    required int moduleId,
    required int xpToAdd,
    required bool isPerfect,
  }) {
    final g = _gamification;
    if (g == null) return;

    final completedLessons = List<String>.from(g.completedLessons);
    if (!completedLessons.contains(lessonId)) completedLessons.add(lessonId);

    final completedModules = List<int>.from(g.completedModules);
    final moduleLessons = _modulesForLookup
        .firstWhere((m) => m.id == moduleId,
            orElse: () => _modulesForLookup.first)
        .lessons
        .map((l) => l.id)
        .toList();
    if (moduleLessons.every((lid) => completedLessons.contains(lid)) &&
        !completedModules.contains(moduleId)) {
      completedModules.add(moduleId);
    }

    // Streak: increment if last activity was yesterday or earlier, keep if same day
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last = g.lastActivityDate;
    int streak = g.currentStreak;
    if (last == null) {
      streak = 1;
    } else {
      final lastDay = DateTime(last.year, last.month, last.day);
      final diff = today.difference(lastDay).inDays;
      if (diff == 1) streak += 1; // consecutive day
      if (diff > 1) streak = 1;  // streak broken
      // diff == 0 means same day — keep streak unchanged
    }
    final longest = streak > g.longestStreak ? streak : g.longestStreak;

    final badges = List<String>.from(g.badgesEarned);
    if (!badges.contains('first_quiz')) badges.add('first_quiz');
    if (isPerfect && !badges.contains('perfect_score')) badges.add('perfect_score');
    if (streak >= 3 && !badges.contains('streak_3')) badges.add('streak_3');
    if (streak >= 7 && !badges.contains('streak_7')) badges.add('streak_7');

    _gamification = UserGamification(
      userId: g.userId,
      totalXp: g.totalXp + xpToAdd,
      currentStreak: streak,
      longestStreak: longest,
      lastActivityDate: now,
      completedLessons: completedLessons,
      completedModules: completedModules,
      badgesEarned: badges,
    );
  }

  Future<void> _applyGamification({
    required String userId,
    required int xpToAdd,
    required String lessonId,
    required int moduleId,
    required bool isPerfect,
  }) async {
    try {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final ref = _gamificationRef(userId);
      final snap = await ref.get();

      if (!snap.exists || snap.data() == null) {
        final badges = <String>['first_quiz'];
        if (isPerfect) badges.add('perfect_score');
        await ref.set({
          'user_id': userId,
          'total_xp': xpToAdd,
          'current_streak': 1,
          'longest_streak': 1,
          'last_activity_date': today,
          'completed_lessons': [lessonId],
          'completed_modules': <int>[],
          'badges_earned': badges,
          'updated_at': DateTime.now().toIso8601String(),
        });
        return;
      }

      final row = snap.data()!;
      final lastDateStr = row['last_activity_date'] as String?;
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);
      int streak = row['current_streak'] as int? ?? 0;
      int longest = row['longest_streak'] as int? ?? 0;

      if (lastDateStr != null) {
        final last = DateTime.tryParse(lastDateStr);
        if (last != null) {
          final lastDay = DateTime(last.year, last.month, last.day);
          final diff = todayDate.difference(lastDay).inDays;
          if (diff == 1) {
            streak += 1;
          } else if (diff > 1) {
            streak = 1;
          }
        }
      } else {
        streak = 1;
      }
      if (streak > longest) longest = streak;

      final completedLessons = List<String>.from(
        (row['completed_lessons'] as List<dynamic>?)?.cast<String>() ?? [],
      );
      if (!completedLessons.contains(lessonId)) completedLessons.add(lessonId);

      // Determine completed modules based on lesson completion
      final completedModules = List<int>.from(
        (row['completed_modules'] as List<dynamic>?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            [],
      );
      final moduleLessons = _modulesForLookup
          .firstWhere((m) => m.id == moduleId,
              orElse: () => _modulesForLookup.first)
          .lessons
          .map((l) => l.id)
          .toList();
      final allModuleLessonsDone =
          moduleLessons.every((lid) => completedLessons.contains(lid));
      if (allModuleLessonsDone && !completedModules.contains(moduleId)) {
        completedModules.add(moduleId);
      }

      final totalXp = (row['total_xp'] as int? ?? 0) + xpToAdd;
      final badges = List<String>.from(
        (row['badges_earned'] as List<dynamic>?)?.cast<String>() ?? [],
      );
      if (isPerfect && !badges.contains('perfect_score')) {
        badges.add('perfect_score');
      }
      if (streak >= 3 && !badges.contains('streak_3')) badges.add('streak_3');
      if (streak >= 7 && !badges.contains('streak_7')) badges.add('streak_7');
      if (allModuleLessonsDone) {
        final moduleKey = 'module_$moduleId';
        if (!badges.contains(moduleKey)) badges.add(moduleKey);
      }

      await ref.set({
        'user_id': userId,
        'total_xp': totalXp,
        'current_streak': streak,
        'longest_streak': longest,
        'last_activity_date': today,
        'completed_lessons': completedLessons,
        'completed_modules': completedModules,
        'badges_earned': badges,
        'updated_at': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('_applyGamification: $e');
    }
  }
}

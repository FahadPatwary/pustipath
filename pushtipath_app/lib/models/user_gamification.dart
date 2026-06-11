import 'package:flutter/material.dart';

class UserGamification {
  final String userId;
  final int totalXp;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActivityDate;
  final List<String> completedLessons;
  final List<int> completedModules;
  final List<String> badgesEarned;

  const UserGamification({
    required this.userId,
    this.totalXp = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActivityDate,
    this.completedLessons = const [],
    this.completedModules = const [],
    this.badgesEarned = const [],
  });

  int get level {
    if (totalXp >= 1000) return 5;
    if (totalXp >= 500) return 4;
    if (totalXp >= 250) return 3;
    if (totalXp >= 100) return 2;
    return 1;
  }

  String get levelName => switch (level) {
        5 => 'সুপার মম',
        4 => 'পুষ্টি বিশেষজ্ঞ',
        3 => 'স্বাস্থ্য সচেতন',
        2 => 'উৎসাহী মা',
        _ => 'নতুন শিক্ষার্থী',
      };

  Color get levelColor => switch (level) {
        5 => const Color(0xFFF97316),
        4 => const Color(0xFF8B5CF6),
        3 => const Color(0xFF3B82F6),
        2 => const Color(0xFF16A34A),
        _ => const Color(0xFF94A3B8),
      };

  int get xpForNextLevel => switch (level) {
        1 => 100,
        2 => 250,
        3 => 500,
        4 => 1000,
        _ => 1000,
      };

  int get xpForCurrentLevel => switch (level) {
        5 => 1000,
        4 => 500,
        3 => 250,
        2 => 100,
        _ => 0,
      };

  double get levelProgress {
    if (level >= 5) return 1.0;
    final range = xpForNextLevel - xpForCurrentLevel;
    return ((totalXp - xpForCurrentLevel) / range).clamp(0.0, 1.0);
  }

  factory UserGamification.fromJson(Map<String, dynamic> json) =>
      UserGamification(
        userId: json['user_id'] as String,
        totalXp: json['total_xp'] as int? ?? 0,
        currentStreak: json['current_streak'] as int? ?? 0,
        longestStreak: json['longest_streak'] as int? ?? 0,
        lastActivityDate: json['last_activity_date'] != null
            ? DateTime.tryParse(json['last_activity_date'] as String)
            : null,
        completedLessons:
            (json['completed_lessons'] as List<dynamic>?)?.cast<String>() ?? [],
        completedModules: (json['completed_modules'] as List<dynamic>?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            [],
        badgesEarned:
            (json['badges_earned'] as List<dynamic>?)?.cast<String>() ?? [],
      );
}

// Badge metadata used purely in the UI
class GamificationBadge {
  final String id;
  final String label;
  final IconData icon;
  final Color color;
  const GamificationBadge({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });
}

const kBadges = [
  GamificationBadge(
    id: 'first_quiz',
    label: 'প্রথম কুইজ',
    icon: Icons.quiz,
    color: Color(0xFF16A34A),
  ),
  GamificationBadge(
    id: 'perfect_score',
    label: 'পারফেক্ট স্কোর',
    icon: Icons.star,
    color: Color(0xFFEAB308),
  ),
  GamificationBadge(
    id: 'streak_3',
    label: '৩ দিনের ধারা',
    icon: Icons.local_fire_department,
    color: Color(0xFFEF4444),
  ),
  GamificationBadge(
    id: 'streak_7',
    label: '৭ দিনের ধারা',
    icon: Icons.whatshot,
    color: Color(0xFFF97316),
  ),
  GamificationBadge(
    id: 'module_1',
    label: 'মডিউল ১ সম্পন্ন',
    icon: Icons.pregnant_woman,
    color: Color(0xFF8B5CF6),
  ),
  GamificationBadge(
    id: 'module_2',
    label: 'মডিউল ২ সম্পন্ন',
    icon: Icons.child_care,
    color: Color(0xFF3B82F6),
  ),
  GamificationBadge(
    id: 'module_3',
    label: 'মডিউল ৩ সম্পন্ন',
    icon: Icons.restaurant,
    color: Color(0xFF16A34A),
  ),
  GamificationBadge(
    id: 'module_4',
    label: 'মডিউল ৪ সম্পন্ন',
    icon: Icons.health_and_safety,
    color: Color(0xFFF97316),
  ),
];

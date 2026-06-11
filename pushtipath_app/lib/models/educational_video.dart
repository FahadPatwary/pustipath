enum VideoCategory {
  breastfeeding,
  complementaryFeeding,
  hygiene,
  maternalNutrition,
  vaccination,
}

enum DifficultyLevel { beginner, intermediate, advanced }

class EducationalVideo {
  final String id;
  final String titleBn;
  final String? titleEn;
  final String? descriptionBn;
  final String videoUrl;
  final String? thumbnailUrl;
  final int? durationSeconds;
  final VideoCategory category;
  final DifficultyLevel difficultyLevel;
  final int xpPoints;
  final List<String> badgesNeeded;
  final int viewCount;
  final double? avgRating;
  final bool isPublished;
  final DateTime? publishedAt;
  final DateTime createdAt;

  const EducationalVideo({
    required this.id,
    required this.titleBn,
    this.titleEn,
    this.descriptionBn,
    required this.videoUrl,
    this.thumbnailUrl,
    this.durationSeconds,
    required this.category,
    this.difficultyLevel = DifficultyLevel.beginner,
    this.xpPoints = 10,
    this.badgesNeeded = const [],
    this.viewCount = 0,
    this.avgRating,
    this.isPublished = true,
    this.publishedAt,
    required this.createdAt,
  });

  String get durationDisplay {
    if (durationSeconds == null) return '';
    final m = durationSeconds! ~/ 60;
    final s = durationSeconds! % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  factory EducationalVideo.fromJson(Map<String, dynamic> json) =>
      EducationalVideo(
        id: json['id'] as String,
        titleBn: json['title_bn'] as String,
        titleEn: json['title_en'] as String?,
        descriptionBn: json['description_bn'] as String?,
        videoUrl: json['video_url'] as String,
        thumbnailUrl: json['thumbnail_url'] as String?,
        durationSeconds: json['duration_seconds'] as int?,
        category: _parseCategory(json['category']),
        difficultyLevel: _parseDifficulty(json['difficulty_level']),
        xpPoints: json['xp_points'] as int? ?? 10,
        badgesNeeded:
            (json['badges_needed'] as List<dynamic>?)?.cast<String>() ?? [],
        viewCount: json['view_count'] as int? ?? 0,
        avgRating: (json['avg_rating'] as num?)?.toDouble(),
        isPublished: json['is_published'] as bool? ?? true,
        publishedAt: json['published_at'] != null
            ? DateTime.parse(json['published_at'] as String)
            : null,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  static VideoCategory _parseCategory(dynamic v) =>
      switch (v as String?) {
        'complementary_feeding' => VideoCategory.complementaryFeeding,
        'hygiene' => VideoCategory.hygiene,
        'maternal_nutrition' => VideoCategory.maternalNutrition,
        'vaccination' => VideoCategory.vaccination,
        _ => VideoCategory.breastfeeding,
      };

  static DifficultyLevel _parseDifficulty(dynamic v) =>
      switch (v as String?) {
        'intermediate' => DifficultyLevel.intermediate,
        'advanced' => DifficultyLevel.advanced,
        _ => DifficultyLevel.beginner,
      };
}

class Quiz {
  final String id;
  final String videoId;
  final String questionBn;
  final String? questionEn;
  final List<String> optionsBn;
  final List<String>? optionsEn;
  final int correctOptionIndex;
  final int xpReward;
  final DateTime createdAt;

  const Quiz({
    required this.id,
    required this.videoId,
    required this.questionBn,
    this.questionEn,
    required this.optionsBn,
    this.optionsEn,
    required this.correctOptionIndex,
    this.xpReward = 5,
    required this.createdAt,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) => Quiz(
        id: json['id'] as String,
        videoId: json['video_id'] as String,
        questionBn: json['question_bn'] as String,
        questionEn: json['question_en'] as String?,
        optionsBn: (json['options_bn'] as List<dynamic>).cast<String>(),
        optionsEn: json['options_en'] != null
            ? (json['options_en'] as List<dynamic>).cast<String>()
            : null,
        correctOptionIndex: json['correct_option_index'] as int,
        xpReward: json['xp_reward'] as int? ?? 5,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  bool isCorrect(int selectedIndex) => selectedIndex == correctOptionIndex;
}

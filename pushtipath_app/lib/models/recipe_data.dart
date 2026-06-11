import 'package:flutter/material.dart';
import 'package:pushtipath_app/models/ai_assessment_result.dart';

/// A nutrition recipe — authored on the web Control Center (`recipes`
/// collection) and shown in the app's Local Recipes module.
class RecipeData {
  final String title;
  final String emoji;
  final Color heroColor;
  final String cost;
  final String cookTime;
  final List<String> tags;
  final List<String> ingredients;
  final String? instructions;
  final String? youtubeVideoId;
  final List<RiskClass> suitableFor;

  const RecipeData({
    required this.title,
    required this.emoji,
    required this.heroColor,
    required this.cost,
    required this.cookTime,
    required this.tags,
    required this.ingredients,
    this.instructions,
    this.youtubeVideoId,
    this.suitableFor = const [],
  });

  bool get hasVideo =>
      youtubeVideoId != null && youtubeVideoId!.trim().isNotEmpty;

  List<IconData> get tagIcons => tags
      .map((t) => _tagIcon(t))
      .whereType<IconData>()
      .toList();

  factory RecipeData.fromMap(Map<String, dynamic> m) => RecipeData(
        title: (m['title'] ?? '') as String,
        emoji: (m['emoji'] ?? '🍽️') as String,
        heroColor: _hexToColor((m['hero_color'] ?? '#16A34A') as String),
        cost: (m['cost'] ?? '') as String,
        cookTime: (m['cook_time'] ?? '') as String,
        tags: (m['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
        ingredients:
            (m['ingredients'] as List?)?.map((e) => e.toString()).toList() ?? [],
        instructions: (m['instructions'] as String?)?.trim().isEmpty ?? true
            ? null
            : m['instructions'] as String?,
        youtubeVideoId: (m['youtube_video_id'] as String?)?.trim(),
        suitableFor: (m['suitable_for'] as List?)
                ?.map((e) => _strToRisk(e.toString()))
                .toList() ??
            const [],
      );
}

Color _hexToColor(String hex) {
  final clean = hex.replaceAll('#', '').trim();
  if (clean.length != 6) return const Color(0xFF16A34A);
  return Color(int.parse('FF$clean', radix: 16));
}

RiskClass _strToRisk(String s) {
  switch (s.toLowerCase()) {
    case 'red':
      return RiskClass.red;
    case 'yellow':
      return RiskClass.yellow;
    default:
      return RiskClass.green;
  }
}

IconData? _tagIcon(String tag) {
  const map = <String, IconData>{
    'প্রোটিন': Icons.bolt_rounded,
    'উচ্চ প্রোটিন': Icons.bolt_rounded,
    'নিরামিষ': Icons.eco_rounded,
    'ভিটামিন এ': Icons.wb_sunny_rounded,
  };
  return map[tag];
}

/// Bundled fallback recipes shown when the `recipes` collection is empty or
/// the device is offline.
const List<RecipeData> kFallbackRecipes = [
  RecipeData(
    title: 'মোরিঙ্গা ডাল খিচুড়ি',
    emoji: '🥘',
    heroColor: Color(0xFF2E7D32),
    cost: '৩৫ টাকা',
    cookTime: '২০ মিনিট',
    tags: ['প্রোটিন', 'নিরামিষ'],
    ingredients: ['১ কাপ চাল', '½ কাপ মসুর ডাল', 'সজিনা পাতা ১ মুঠো', 'হলুদ, লবণ, তেল'],
    instructions:
        'চাল ও ডাল ধুয়ে নিন। সজিনা পাতা পরিষ্কার করুন। সব উপকরণ একসাথে পরিমাণমতো পানি দিয়ে সিদ্ধ করুন। নরম হলে তেল ও লবণ মিশিয়ে গরম গরম পরিবেশন করুন।',
    suitableFor: [RiskClass.yellow, RiskClass.green],
  ),
  RecipeData(
    title: 'ডিম সবজি কারি',
    emoji: '🍳',
    heroColor: Color(0xFFF59E0B),
    cost: '৪০ টাকা',
    cookTime: '১৫ মিনিট',
    tags: ['প্রোটিন', 'ভিটামিন এ'],
    ingredients: ['৩টি ডিম', 'পেঁয়াজ, টমেটো', 'গাজর, পালং শাক', 'মশলা ও তেল'],
    instructions:
        'ডিম সিদ্ধ করে নিন। তেলে পেঁয়াজ ও টমেটো ভেজে মশলা দিন। গাজর ও শাক দিয়ে কষিয়ে ডিম মিশিয়ে দিন। অল্প পানি দিয়ে ঝোল করে নামিয়ে নিন।',
    suitableFor: [RiskClass.red, RiskClass.yellow],
  ),
  RecipeData(
    title: 'কুমড়া ডাল ঝোল',
    emoji: '🎃',
    heroColor: Color(0xFFE65100),
    cost: '৩০ টাকা',
    cookTime: '২৫ মিনিট',
    tags: ['নিরামিষ', 'ভিটামিন এ'],
    ingredients: ['মিষ্টি কুমড়া ২ কাপ', 'মুগ ডাল ½ কাপ', 'কাঁচা মরিচ', 'সরষে তেল'],
    instructions:
        'মুগ ডাল হালকা ভেজে নিন। কুমড়া কেটে ডালের সাথে সিদ্ধ করুন। সরষে তেল ও কাঁচা মরিচ দিয়ে ঝোল করে নামান।',
    suitableFor: [RiskClass.green],
  ),
  RecipeData(
    title: 'মুরগির স্যুপ',
    emoji: '🍲',
    heroColor: Color(0xFF0277BD),
    cost: '৬০ টাকা',
    cookTime: '৩০ মিনিট',
    tags: ['উচ্চ প্রোটিন'],
    ingredients: ['মুরগির মাংস ২০০ গ্রাম', 'গাজর, আলু', 'আদা-রসুন বাটা', 'লবণ ও ধনেপাতা'],
    instructions:
        'মুরগির মাংস ছোট টুকরো করে আদা-রসুন দিয়ে সিদ্ধ করুন। গাজর ও আলু দিন। সিদ্ধ হলে ধনেপাতা ছিটিয়ে গরম গরম পরিবেশন করুন।',
    suitableFor: [RiskClass.red],
  ),
  RecipeData(
    title: 'পালং শাকের ভর্তা',
    emoji: '🥬',
    heroColor: Color(0xFF558B2F),
    cost: '২০ টাকা',
    cookTime: '১০ মিনিট',
    tags: ['নিরামিষ', 'ভিটামিন এ'],
    ingredients: ['পালং শাক ১ আঁটি', 'রসুন ৪ কোয়া', 'শুকনো মরিচ', 'সরষে তেল ও লবণ'],
    instructions:
        'পালং শাক সিদ্ধ করে পানি ঝরিয়ে নিন। রসুন ও শুকনো মরিচ তেলে ভেজে শাকের সাথে ভর্তা করুন। লবণ দিয়ে মেখে পরিবেশন করুন।',
    suitableFor: [RiskClass.yellow, RiskClass.green],
  ),
  RecipeData(
    title: 'মিষ্টি আলু পুডিং',
    emoji: '🍠',
    heroColor: Color(0xFF6A1B9A),
    cost: '২৫ টাকা',
    cookTime: '২০ মিনিট',
    tags: ['নিরামিষ', 'ভিটামিন এ'],
    ingredients: ['মিষ্টি আলু ২টি', 'দুধ ½ কাপ', 'গুড় ২ চামচ', 'এলাচ ও দারুচিনি'],
    instructions:
        'মিষ্টি আলু সিদ্ধ করে চটকে নিন। দুধ ও গুড় মিশিয়ে অল্প আঁচে রান্না করুন। এলাচ-দারুচিনি দিয়ে ঘন হলে নামিয়ে ঠান্ডা করে পরিবেশন করুন।',
    suitableFor: [RiskClass.green],
  ),
];

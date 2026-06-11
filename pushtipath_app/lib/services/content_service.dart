import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pushtipath_app/features/academy/data/learning_module_data.dart';
import 'package:pushtipath_app/models/recipe_data.dart';

// ─── Hex → Color ──────────────────────────────────────────────────────────────
Color _hexToColor(String hex) {
  final clean = hex.replaceAll('#', '');
  return Color(int.parse('FF$clean', radix: 16));
}

// ─── Icon name → IconData ────────────────────────────────────────────────────
IconData _nameToIcon(String name) {
  const map = <String, IconData>{
    'pregnant_woman': Icons.pregnant_woman,
    'child_care': Icons.child_care,
    'restaurant': Icons.restaurant,
    'health_and_safety': Icons.health_and_safety,
    'book': Icons.book,
    'school': Icons.school,
    'favorite': Icons.favorite,
    'vaccines': Icons.vaccines,
    'bolt': Icons.bolt_rounded,
    'eco': Icons.eco_rounded,
    'wb_sunny': Icons.wb_sunny_rounded,
  };
  return map[name] ?? Icons.book;
}

/// Reads educational content authored on the web admin from Firestore.
class ContentService {
  static final _db = FirebaseFirestore.instance;

  /// Latest modules fetched from Firestore (updated by [modulesStream]).
  /// Used by [moduleIdForLesson] so lesson→module attribution works for
  /// DB-authored modules, not just the bundled [kLearningModules].
  static List<ModuleData> latestModules = const [];

  // ── Recipes stream (Local Recipes module ↔ web Control Center) ───────────────
  static Stream<List<RecipeData>> recipesStream() {
    return _db
        .collection('recipes')
        .where('is_active', isEqualTo: true)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => {...d.data(), '_sort': d.data()['sort_order'] ?? 0})
          .toList()
        ..sort((a, b) =>
            (a['_sort'] as num).compareTo(b['_sort'] as num));
      return list.map((m) => RecipeData.fromMap(m)).toList();
    });
  }

  // ── Modules stream ───────────────────────────────────────────────────────────
  static Stream<List<ModuleData>> modulesStream() {
    return _db
        .collection('educational_modules')
        .where('is_active', isEqualTo: true)
        .orderBy('sort_order')
        .snapshots()
        .map((snap) {
      final modules = snap.docs.map(_docToModule).toList();
      latestModules = modules;
      return modules;
    });
  }

  /// Resolves the module id for a lesson, checking DB modules first and
  /// falling back to the bundled modules.
  static int moduleIdForLesson(String lessonId) {
    for (final m in [...latestModules, ...kLearningModules]) {
      for (final l in m.lessons) {
        if (l.id == lessonId) return m.id;
      }
    }
    return 0;
  }

  static ModuleData _docToModule(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    final rawLessons = (d['lessons'] as List? ?? []);
    final lessons = rawLessons
        .map((l) => _mapToLesson(Map<String, dynamic>.from(l as Map)))
        .toList();

    return ModuleData(
      id: (d['module_number'] as num?)?.toInt() ?? 0,
      title: d['title'] as String? ?? '',
      subtitle: d['subtitle'] as String? ?? '',
      color: _hexToColor(d['icon_color'] as String? ?? '#16A34A'),
      icon: _nameToIcon(d['icon_name'] as String? ?? 'book'),
      lessons: lessons,
    );
  }

  static LessonData _mapToLesson(Map<String, dynamic> l) {
    final rawSections = (l['content_sections'] as List? ?? []);
    final sections = rawSections.map((s) {
      final m = Map<String, dynamic>.from(s as Map);
      return (
        m['heading'] as String? ?? '',
        m['body'] as String? ?? '',
      );
    }).toList();

    final rawQ = (l['questions'] as List? ?? []);
    final questions = rawQ.map((q) {
      final m = Map<String, dynamic>.from(q as Map);
      return LessonQuestion(
        question: m['question'] as String? ?? '',
        options: List<String>.from(m['options'] as List? ?? []),
        correctIndex: (m['correct_index'] as num?)?.toInt() ?? 0,
        explanation: m['explanation'] as String? ?? '',
        xpReward: (m['xp_reward'] as num?)?.toInt() ?? 10,
      );
    }).toList();

    return LessonData(
      id: l['lesson_id'] as String? ?? '',
      title: l['title'] as String? ?? '',
      contentSections: sections,
      questions: questions,
    );
  }
}

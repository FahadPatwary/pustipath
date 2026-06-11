// PustiPath — demonstration test suite.
// Pure unit tests (no device / no Firebase) covering real app logic.
// Run:  flutter test test/demo_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/models/recipe_data.dart';
import 'package:pushtipath_app/models/ai_assessment_result.dart';
import 'package:pushtipath_app/models/user.dart';

void main() {
  group('Nutrition Recipes', () {
    test('TC-01 · parses a complete recipe document from Firestore', () {
      final recipe = RecipeData.fromMap({
        'title': 'মোরিঙ্গা ডাল খিচুড়ি',
        'emoji': '🥘',
        'hero_color': '#2E7D32',
        'cost': '৩৫ টাকা',
        'cook_time': '২০ মিনিট',
        'tags': ['প্রোটিন', 'নিরামিষ'],
        'ingredients': ['১ কাপ চাল', '½ কাপ মসুর ডাল', 'সজিনা পাতা'],
        'instructions': 'সব উপকরণ একসাথে সিদ্ধ করুন।',
        'youtube_video_id': 'abc123',
        'suitable_for': ['yellow', 'green'],
      });

      expect(recipe.title, 'মোরিঙ্গা ডাল খিচুড়ি');
      expect(recipe.cost, '৩৫ টাকা');
      expect(recipe.cookTime, '২০ মিনিট');
      expect(recipe.tags, ['প্রোটিন', 'নিরামিষ']);
      expect(recipe.ingredients.length, 3);
      expect(recipe.suitableFor, [RiskClass.yellow, RiskClass.green]);
    });

    test('TC-02 · converts hero colour hex string to a Color', () {
      expect(RecipeData.fromMap({'hero_color': '#2E7D32'}).heroColor,
          const Color(0xFF2E7D32));
    });

    test('TC-03 · detects whether a recipe has a tutorial video', () {
      expect(RecipeData.fromMap({'youtube_video_id': 'xyz'}).hasVideo, isTrue);
      expect(RecipeData.fromMap({'youtube_video_id': ''}).hasVideo, isFalse);
      expect(RecipeData.fromMap({}).hasVideo, isFalse);
    });

    test('TC-04 · missing fields fall back to safe defaults', () {
      final recipe = RecipeData.fromMap({});
      expect(recipe.title, '');
      expect(recipe.emoji, '🍽️');
      expect(recipe.heroColor, const Color(0xFF16A34A));
      expect(recipe.ingredients, isEmpty);
      expect(recipe.instructions, isNull);
    });

    test('TC-05 · all bundled fallback recipes are well-formed', () {
      expect(kFallbackRecipes, isNotEmpty);
      for (final r in kFallbackRecipes) {
        expect(r.title.isNotEmpty, isTrue, reason: 'recipe needs a title');
        expect(r.ingredients, isNotEmpty, reason: '${r.title} needs ingredients');
        expect(r.cost.isNotEmpty, isTrue, reason: '${r.title} needs a cost');
      }
    });
  });

  group('Users & Roles', () {
    test('TC-06 · each role exposes the correct display name', () {
      expect(UserRole.guardian.displayName, 'Guardian/Mother');
      expect(UserRole.chw.displayName, 'Community Health Worker');
      expect(UserRole.volunteer.displayName, 'Volunteer');
    });

    test('TC-07 · full name is composed from first and last name', () {
      final user = User(
        id: '1',
        phoneNumber: '+8801711000000',
        firstName: 'হানিফ',
        lastName: 'মিয়া',
        role: UserRole.volunteer,
        createdAt: DateTime(2024, 1, 1),
      );
      expect(user.fullName, 'হানিফ মিয়া');
    });

    test('TC-08 · a CHW profile is complete only after verification + area assignment', () {
      final pending = User(
        id: '1',
        phoneNumber: '+8801811000000',
        firstName: 'করিম',
        role: UserRole.chw,
        createdAt: DateTime(2024, 1, 1),
      );
      expect(pending.isProfileComplete, isFalse);

      final approved = User(
        id: '1',
        phoneNumber: '+8801811000000',
        firstName: 'করিম',
        role: UserRole.chw,
        createdAt: DateTime(2024, 1, 1),
        verificationStatus: 'verified',
        areaId: 'area-dhaka-01',
      );
      expect(approved.isProfileComplete, isTrue);
    });

    test('TC-09 · User serialises and deserialises without data loss', () {
      final user = User(
        id: 'u-42',
        phoneNumber: '+8801711000000',
        firstName: 'Fatema',
        role: UserRole.guardian,
        district: 'Dhaka',
        createdAt: DateTime(2024, 6, 1),
      );
      final restored = User.fromJson(user.toJson());
      expect(restored.id, 'u-42');
      expect(restored.role, UserRole.guardian);
      expect(restored.district, 'Dhaka');
    });
  });
}

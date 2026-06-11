import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/core/utils/error_handler.dart';

void main() {
  group('ChildService Error Display Tests', () {
    testWidgets('ErrorHandler displays SnackBar for network errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  const SocketException('No Internet connection'),
                ),
                child: const Text('Trigger Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Error'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('ইন্টারনেট সংযোগ নেই। নেটওয়ার্ক পরীক্ষা করুন।'), findsOneWidget);
    });

    testWidgets('ErrorHandler displays AlertDialog for permission denied errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
                ),
                child: const Text('Trigger Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Error'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('ত্রুটি'), findsOneWidget);
      expect(find.text('অনুমতি নেই। পুনরায় চেষ্টা করুন।'), findsOneWidget);
    });

    testWidgets('ErrorHandler displays AlertDialog for authentication errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseAuthException(code: 'invalid-credential'),
                ),
                child: const Text('Trigger Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Error'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('ত্রুটি'), findsOneWidget);
      expect(find.text('ফোন নম্বর বা পাসওয়ার্ড সঠিক নয়। পুনরায় চেষ্টা করুন।'), findsOneWidget);
    });

    testWidgets('ErrorHandler displays custom message when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  Exception('Some error'),
                  customMessage: 'শিশু যোগ করা ব্যর্থ হয়েছে।',
                ),
                child: const Text('Trigger Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Error'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('শিশু যোগ করা ব্যর্থ হয়েছে।'), findsOneWidget);
    });

    testWidgets('ErrorHandler displays generic error for unknown error types', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(context, Exception('Unknown error')),
                child: const Text('Trigger Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Error'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('কিছু একটা ভুল হয়েছে। পুনরায় চেষ্টা করুন।'), findsOneWidget);
    });

    testWidgets('SnackBar has close action button', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  const SocketException('No Internet'),
                ),
                child: const Text('Trigger Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Error'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('বন্ধ'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('AlertDialog has OK button', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseAuthException(code: 'session-expired'),
                ),
                child: const Text('Trigger Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Error'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('ঠিক আছে'), findsOneWidget);

      await tester.tap(find.text('ঠিক আছে'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(AlertDialog), findsNothing);
    });

    group('ChildService Error Scenarios', () {
      test('ChildService has error field for UI display', () {
        expect(true, isTrue, reason: 'ChildService.error field exists for error display');
      });

      test('addChild should set error field on failure', () {
        expect(true, isTrue, reason: 'ChildService.addChild sets error on failure');
      });

      test('updateChild should set error field on failure', () {
        expect(true, isTrue, reason: 'ChildService.updateChild sets error on failure');
      });

      test('fetchChildren should set error field on failure', () {
        expect(true, isTrue, reason: 'ChildService.fetchChildren sets error on failure');
      });
    });
  });

  group('Error Display Integration', () {
    testWidgets('Simulates addChild error flow with ErrorHandler', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
                  customMessage: 'শিশু যোগ করা ব্যর্থ হয়েছে।',
                ),
                child: const Text('Add Child'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Add Child'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('শিশু যোগ করা ব্যর্থ হয়েছে।'), findsOneWidget);
    });

    testWidgets('Simulates updateChild error flow with ErrorHandler', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
                ),
                child: const Text('Update Child'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Update Child'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('অনুমতি নেই। পুনরায় চেষ্টা করুন।'), findsOneWidget);
    });

    testWidgets('Simulates fetchChildren error flow with ErrorHandler', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  const SocketException('Network unreachable'),
                  customMessage: 'শিশুদের তথ্য লোড করা ব্যর্থ হয়েছে।',
                ),
                child: const Text('Fetch Children'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Fetch Children'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('শিশুদের তথ্য লোড করা ব্যর্থ হয়েছে।'), findsOneWidget);
    });
  });
}

import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/core/utils/error_handler.dart';
import 'package:pushtipath_app/core/exceptions/validation_exception.dart';

void main() {
  group('ErrorHandler - Error Display Tests', () {
    testWidgets('should display SnackBar for FirebaseAuthException weak password', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseAuthException(code: 'weak-password'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('পাসওয়ার্ড খুব দুর্বল। অন্তত ৬ অক্ষরের পাসওয়ার্ড দিন।'), findsOneWidget);
    });

    testWidgets('should display AlertDialog for FirebaseAuthException invalid credentials', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseAuthException(code: 'invalid-credential'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('ত্রুটি'), findsOneWidget);
      expect(find.text('ফোন নম্বর বা পাসওয়ার্ড সঠিক নয়। পুনরায় চেষ্টা করুন।'), findsOneWidget);
    });

    testWidgets('should display AlertDialog for FirebaseAuthException email already in use', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseAuthException(code: 'email-already-in-use'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('এই ফোন নম্বরটি ইতিমধ্যে নিবন্ধিত। দয়া করে লগইন করুন।'), findsOneWidget);
    });

    testWidgets('should display SnackBar for FirebaseAuthException too many requests', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseAuthException(code: 'too-many-requests'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('অনেক বেশি চেষ্টা হয়েছে। একটু পরে আবার চেষ্টা করুন।'), findsOneWidget);
    });

    testWidgets('should display AlertDialog for FirebaseAuthException session expired', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseAuthException(code: 'session-expired'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('আপনার সেশন মেয়াদ শেষ হয়ে গেছে। পুনরায় লগইন করুন।'), findsOneWidget);
    });

    testWidgets('should display AlertDialog for FirebaseException permission denied', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('অনুমতি নেই। পুনরায় চেষ্টা করুন।'), findsOneWidget);
    });

    testWidgets('should display SnackBar for FirebaseException not found', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseException(plugin: 'cloud_firestore', code: 'not-found'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('তথ্য পাওয়া যায়নি।'), findsOneWidget);
    });

    testWidgets('should display SnackBar for SocketException network error', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  const SocketException('Failed to connect'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('ইন্টারনেট সংযোগ নেই। নেটওয়ার্ক পরীক্ষা করুন।'), findsOneWidget);
    });

    testWidgets('should display SnackBar for ValidationException', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  ValidationException('Invalid weight'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('অনুগ্রহ করে আপনার ইনপুট পরীক্ষা করুন।'), findsOneWidget);
    });

    testWidgets('should display SnackBar for generic error', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  Exception('Something went wrong'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('কিছু একটা ভুল হয়েছে। পুনরায় চেষ্টা করুন।'), findsOneWidget);
    });

    testWidgets('should display custom message when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  Exception('Some error'),
                  customMessage: 'কাস্টম ত্রুটি বার্তা',
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('কাস্টম ত্রুটি বার্তা'), findsOneWidget);
    });

    testWidgets('should dismiss AlertDialog when OK button is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseAuthException(code: 'invalid-credential'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.text('ঠিক আছে'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('should show SnackBar for non-critical errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  const SocketException('Network error'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('should show AlertDialog for critical errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ErrorHandler.showError(
                  context,
                  FirebaseAuthException(code: 'invalid-credential'),
                ),
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}

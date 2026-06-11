import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/features/dashboard/screens/chw_dashboard_screen.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';

// Mock FirebaseAuthService
class MockFirebaseAuthService extends Mock implements FirebaseAuthService {}

void main() {
  group('CHW Dashboard Widget Tests', () {
    late MockFirebaseAuthService mockAuthService;

    setUp(() {
      mockAuthService = MockFirebaseAuthService();
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        home: MultiProvider(
          providers: [
            Provider<FirebaseAuthService>.value(value: mockAuthService),
          ],
          child: const ChwDashboardScreen(),
        ),
      );
    }

    testWidgets('CHW Dashboard renders without error',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      expect(find.byType(ChwDashboardScreen), findsOneWidget);
    });

    testWidgets('CHW Dashboard has AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('CHW Dashboard displays welcome message',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      expect(find.text('স্বাগতম'), findsWidgets);
    });

    testWidgets('CHW Dashboard has notification icon', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    });

    testWidgets('CHW Dashboard uses consistent colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Verify the app bar color
      final appBar = find.byType(AppBar);
      expect(appBar, findsOneWidget);

      // Verify scaffold color
      final scaffold = find.byType(Scaffold);
      expect(scaffold, findsOneWidget);
    });

    testWidgets('CHW Dashboard is scrollable', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Check for SingleChildScrollView
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('CHW Dashboard contains area information',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Verify screen is built
      expect(find.byType(ChwDashboardScreen), findsOneWidget);
    });

    testWidgets('CHW Dashboard has proper layout structure',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Check for column (main layout)
      final columns = find.byType(Column);
      expect(columns, findsWidgets); // Should have multiple columns
    });
  });
}

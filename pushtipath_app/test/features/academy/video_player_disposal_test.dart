import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/features/academy/screens/video_player_screen.dart';
import 'package:pushtipath_app/models/educational_video.dart';

void main() {
  group('VideoPlayerScreen Disposal Tests', () {
    Widget createTestWidget(EducationalVideo video) {
      return MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const VideoPlayerScreen(),
                      settings: RouteSettings(
                        arguments: {'video': video},
                      ),
                    ),
                  );
                },
                child: const Text('Open Video'),
              ),
            );
          },
        ),
      );
    }

    testWidgets('should dispose controller when navigating back', (WidgetTester tester) async {
      final video = EducationalVideo(
        id: 'test-video-1',
        titleBn: 'Test Video',
        titleEn: 'Test Video',
        videoUrl: 'https://example.com/video.mp4',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        durationSeconds: 120,
        xpPoints: 10,
        category: VideoCategory.breastfeeding,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(createTestWidget(video));
      
      // Open video player
      await tester.tap(find.text('Open Video'));
      await tester.pumpAndSettle();
      
      // Wait for potential initialization
      await tester.pump(const Duration(milliseconds: 500));
      
      // Navigate back
      await tester.pageBack();
      await tester.pumpAndSettle();
      
      // If we get here without errors, disposal worked correctly
      expect(find.text('Open Video'), findsOneWidget);
    });

    testWidgets('should handle repeated open and close cycles', (WidgetTester tester) async {
      final video = EducationalVideo(
        id: 'test-video-2',
        titleBn: 'Test Video 2',
        titleEn: 'Test Video 2',
        videoUrl: 'https://example.com/video2.mp4',
        thumbnailUrl: 'https://example.com/thumb2.jpg',
        durationSeconds: 180,
        xpPoints: 15,
        category: VideoCategory.complementaryFeeding,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(createTestWidget(video));
      
      // Perform multiple open/close cycles
      for (int i = 0; i < 5; i++) {
        // Open video player
        await tester.tap(find.text('Open Video'));
        await tester.pumpAndSettle();
        
        // Wait a bit
        await tester.pump(const Duration(milliseconds: 200));
        
        // Navigate back
        await tester.pageBack();
        await tester.pumpAndSettle();
        
        // Verify we're back at the main screen
        expect(find.text('Open Video'), findsOneWidget);
      }
      
      // If we completed all cycles without memory leaks or errors, test passes
    });

    testWidgets('should handle YouTube videos without controller disposal issues', (WidgetTester tester) async {
      final youtubeVideo = EducationalVideo(
        id: 'test-video-youtube',
        titleBn: 'YouTube Video',
        titleEn: 'YouTube Video',
        videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        durationSeconds: 200,
        xpPoints: 20,
        category: VideoCategory.hygiene,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(createTestWidget(youtubeVideo));
      
      // Open video player
      await tester.tap(find.text('Open Video'));
      await tester.pumpAndSettle();
      
      // Should show YouTube placeholder (no controller created)
      expect(find.text('YouTube ভিডিও'), findsOneWidget);
      
      // Navigate back
      await tester.pageBack();
      await tester.pumpAndSettle();
      
      // Should return without errors
      expect(find.text('Open Video'), findsOneWidget);
    });

    testWidgets('should handle error state without disposal issues', (WidgetTester tester) async {
      final invalidVideo = EducationalVideo(
        id: 'test-video-invalid',
        titleBn: 'Invalid Video',
        titleEn: 'Invalid Video',
        videoUrl: 'invalid-url',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        durationSeconds: 100,
        xpPoints: 10,
        category: VideoCategory.vaccination,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(createTestWidget(invalidVideo));
      
      // Open video player
      await tester.tap(find.text('Open Video'));
      await tester.pumpAndSettle();
      
      // Wait for error state
      await tester.pump(const Duration(seconds: 2));
      
      // Navigate back from error state
      await tester.pageBack();
      await tester.pumpAndSettle();
      
      // Should return without errors
      expect(find.text('Open Video'), findsOneWidget);
    });
  });
}

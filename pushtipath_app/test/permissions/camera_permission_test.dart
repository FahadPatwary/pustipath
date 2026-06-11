import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// Test suite to verify camera permission configurations on both Android and iOS
/// 
/// This test verifies that:
/// 1. Android: CAMERA permission is declared in AndroidManifest.xml
/// 2. iOS: NSCameraUsageDescription is present in Info.plist
/// 
/// Note: These tests verify configuration files only. Manual testing on actual
/// devices is required to verify runtime permission behavior.
void main() {
  group('Camera Permission Configuration Tests', () {
    test('Android: CAMERA permission should be declared in AndroidManifest.xml', () {
      // Read the AndroidManifest.xml file
      final manifestFile = File('android/app/src/main/AndroidManifest.xml');
      
      // Verify file exists
      expect(manifestFile.existsSync(), isTrue, 
        reason: 'AndroidManifest.xml should exist at android/app/src/main/AndroidManifest.xml');
      
      // Read file content
      final manifestContent = manifestFile.readAsStringSync();
      
      // Verify CAMERA permission is declared
      expect(
        manifestContent.contains('<uses-permission android:name="android.permission.CAMERA"/>'),
        isTrue,
        reason: 'AndroidManifest.xml must contain CAMERA permission declaration'
      );
      
      // Verify INTERNET permission is also present (required for Supabase)
      expect(
        manifestContent.contains('<uses-permission android:name="android.permission.INTERNET"/>'),
        isTrue,
        reason: 'AndroidManifest.xml must contain INTERNET permission for image upload'
      );
    });

    test('iOS: NSCameraUsageDescription should be present in Info.plist', () {
      // Read the Info.plist file
      final infoPlistFile = File('ios/Runner/Info.plist');
      
      // Verify file exists
      expect(infoPlistFile.existsSync(), isTrue,
        reason: 'Info.plist should exist at ios/Runner/Info.plist');
      
      // Read file content
      final infoPlistContent = infoPlistFile.readAsStringSync();
      
      // Verify NSCameraUsageDescription key is present
      expect(
        infoPlistContent.contains('<key>NSCameraUsageDescription</key>'),
        isTrue,
        reason: 'Info.plist must contain NSCameraUsageDescription key'
      );
      
      // Verify there's a description string following the key
      final cameraKeyIndex = infoPlistContent.indexOf('<key>NSCameraUsageDescription</key>');
      final descriptionAfterKey = infoPlistContent.substring(cameraKeyIndex);
      
      expect(
        descriptionAfterKey.contains('<string>'),
        isTrue,
        reason: 'NSCameraUsageDescription must have a description string'
      );
      
      // Verify the description is meaningful (not empty)
      final stringStartIndex = descriptionAfterKey.indexOf('<string>') + 8;
      final stringEndIndex = descriptionAfterKey.indexOf('</string>');
      final description = descriptionAfterKey.substring(stringStartIndex, stringEndIndex);
      
      expect(
        description.isNotEmpty,
        isTrue,
        reason: 'Camera usage description should not be empty'
      );
      
      expect(
        description.length > 10,
        isTrue,
        reason: 'Camera usage description should be meaningful (more than 10 characters)'
      );
    });

    test('Verify image_picker package is in dependencies', () {
      // Read pubspec.yaml
      final pubspecFile = File('pubspec.yaml');
      
      expect(pubspecFile.existsSync(), isTrue,
        reason: 'pubspec.yaml should exist');
      
      final pubspecContent = pubspecFile.readAsStringSync();
      
      // Verify image_picker is in dependencies
      expect(
        pubspecContent.contains('image_picker:'),
        isTrue,
        reason: 'image_picker package must be in dependencies for camera functionality'
      );
    });
  });

  group('Permission Configuration Validation', () {
    test('Android manifest should be well-formed XML', () {
      final manifestFile = File('android/app/src/main/AndroidManifest.xml');
      final manifestContent = manifestFile.readAsStringSync();
      
      // Basic XML validation
      expect(
        manifestContent.contains('<manifest'),
        isTrue,
        reason: 'AndroidManifest.xml should have manifest root element'
      );
      
      expect(
        manifestContent.contains('</manifest>'),
        isTrue,
        reason: 'AndroidManifest.xml should have closing manifest tag'
      );
      
      expect(
        manifestContent.contains('<application'),
        isTrue,
        reason: 'AndroidManifest.xml should have application element'
      );
    });

    test('iOS Info.plist should be well-formed XML', () {
      final infoPlistFile = File('ios/Runner/Info.plist');
      final infoPlistContent = infoPlistFile.readAsStringSync();
      
      // Basic plist validation
      expect(
        infoPlistContent.contains('<?xml version="1.0" encoding="UTF-8"?>'),
        isTrue,
        reason: 'Info.plist should have XML declaration'
      );
      
      expect(
        infoPlistContent.contains('<!DOCTYPE plist'),
        isTrue,
        reason: 'Info.plist should have plist DOCTYPE'
      );
      
      expect(
        infoPlistContent.contains('<plist version="1.0">'),
        isTrue,
        reason: 'Info.plist should have plist root element'
      );
      
      expect(
        infoPlistContent.contains('</plist>'),
        isTrue,
        reason: 'Info.plist should have closing plist tag'
      );
    });
  });
}

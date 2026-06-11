import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/services/image_upload_service.dart';

void main() {
  group('ImageUploadService', () {
    test('generateFilename creates correct format', () {
      final filename = ImageUploadService.generateFilename(
        userId: 'user123',
        childId: 'child456',
        type: 'face',
      );

      expect(filename, contains('user123/child456/'));
      expect(filename, endsWith('_face.jpg'));
      expect(filename.split('/').length, equals(3));
    });

    test('generateFilename creates unique filenames', () async {
      final filename1 = ImageUploadService.generateFilename(
        userId: 'user123',
        childId: 'child456',
        type: 'face',
      );

      // Wait a bit to ensure different timestamp
      await Future.delayed(const Duration(milliseconds: 10));

      final filename2 = ImageUploadService.generateFilename(
        userId: 'user123',
        childId: 'child456',
        type: 'face',
      );

      // Filenames should be different due to timestamp
      expect(filename1, isNot(equals(filename2)));
    });

    test('generateFilename handles different types', () {
      final faceFilename = ImageUploadService.generateFilename(
        userId: 'user123',
        childId: 'child456',
        type: 'face',
      );

      final armFilename = ImageUploadService.generateFilename(
        userId: 'user123',
        childId: 'child456',
        type: 'arm',
      );

      expect(faceFilename, endsWith('_face.jpg'));
      expect(armFilename, endsWith('_arm.jpg'));
    });
  });
}

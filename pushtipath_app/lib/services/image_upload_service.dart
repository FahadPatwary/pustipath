import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImageUploadService {
  static const String _bucketName = 'scan-photos';
  static const int _maxRetries = 3;
  static const int _retryDelayMs = 1000;
  static const int _compressionQuality = 85;
  static const int _maxImageWidth = 1920;
  static const int _maxImageHeight = 1920;

  final _storage = FirebaseStorage.instance;

  Future<Uint8List> compressImage(File image) async {
    try {
      final bytes = await image.readAsBytes();
      img.Image? original = img.decodeImage(bytes);
      if (original == null) throw Exception('Failed to decode image');

      img.Image resized = original;
      if (original.width > _maxImageWidth || original.height > _maxImageHeight) {
        resized = img.copyResize(
          original,
          width: original.width > original.height ? _maxImageWidth : null,
          height: original.height > original.width ? _maxImageHeight : null,
        );
      }

      final compressed = img.encodeJpg(resized, quality: _compressionQuality);
      debugPrint('Image compressed: ${bytes.length} → ${compressed.length} bytes');
      return Uint8List.fromList(compressed);
    } catch (e) {
      debugPrint('Error compressing image: $e');
      rethrow;
    }
  }

  /// Uploads an image and returns the storage path, or null if Storage is
  /// unavailable (e.g. project not on Blaze plan yet).
  Future<String?> uploadImage(File image, String path) async {
    int retryCount = 0;

    while (retryCount < _maxRetries) {
      try {
        final compressed = await compressImage(image);
        final ref = _storage.ref('$_bucketName/$path');
        await ref.putData(
          compressed,
          SettableMetadata(contentType: 'image/jpeg'),
        );
        debugPrint('Image uploaded: $path');
        return path;
      } on FirebaseException catch (e) {
        // Storage not enabled / project not upgraded — skip silently.
        if (e.code == 'storage/unknown' ||
            e.code == 'unknown' ||
            e.code == 'unauthorized' ||
            e.code == 'permission-denied' ||
            (e.message?.contains('does not exist') ?? false) ||
            (e.message?.contains('not enabled') ?? false)) {
          debugPrint('Storage unavailable (${e.code}): skipping upload.');
          return null;
        }
        retryCount++;
        if (retryCount < _maxRetries) {
          await Future.delayed(Duration(milliseconds: _retryDelayMs * retryCount));
        }
      } on SocketException {
        retryCount++;
        if (retryCount < _maxRetries) {
          await Future.delayed(Duration(milliseconds: _retryDelayMs * retryCount));
        }
      } catch (e) {
        debugPrint('Image upload error: $e');
        return null;
      }
    }
    debugPrint('Upload failed after $_maxRetries attempts — skipping.');
    return null;
  }

  Future<String?> getDownloadUrl(String path) async {
    try {
      final url = await _storage.ref('$_bucketName/$path').getDownloadURL();
      debugPrint('Download URL: $url');
      return url;
    } catch (e) {
      debugPrint('getDownloadUrl failed (Storage may be unavailable): $e');
      return null;
    }
  }

  static String generateFilename({
    required String userId,
    required String childId,
    required String type,
  }) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '$userId/$childId/${timestamp}_$type.jpg';
  }

  Future<bool> deleteImage(String path) async {
    try {
      await _storage.ref('$_bucketName/$path').delete();
      debugPrint('Image deleted: $path');
      return true;
    } catch (e) {
      debugPrint('Error deleting image: $e');
      return false;
    }
  }

  Future<bool> checkBucketAccess() async {
    try {
      await _storage.ref(_bucketName).list(const ListOptions(maxResults: 1));
      return true;
    } catch (e) {
      debugPrint('Bucket access check failed: $e');
      return false;
    }
  }
}

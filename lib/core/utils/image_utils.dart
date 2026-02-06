import 'dart:io';
import 'app_logger.dart';

/// Utility class for image validation
class ImageUtils {
  static const double maxFileSizeBytes = 5 * 1024 * 1024; // 5MB

  /// Validate image file size
  /// 
  /// Returns the original file (optimization removed for now)
  static Future<File> optimizeImage(File file) async {
    try {
      AppLogger.debug('Validating image', {
        'path': file.path,
        'size': await _getFileSizeInKB(file),
      });

      final fileSize = await file.length();
      if (fileSize > maxFileSizeBytes) {
        AppLogger.warning('Image exceeds 5MB limit');
      }

      return file;
      
    } catch (e, stackTrace) {
      AppLogger.error('Image validation failed', e, stackTrace);
      return file;
    }
  }

  /// Get file size in KB for logging
  static Future<String> _getFileSizeInKB(File file) async {
    final bytes = await file.length();
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  /// Batch validate multiple images
  static Future<List<File>> optimizeImages(List<File> files) async {
    AppLogger.info('Validating ${files.length} images');
    
    final validatedFiles = <File>[];
    for (final file in files) {
      final validated = await optimizeImage(file);
      validatedFiles.add(validated);
    }
    
    return validatedFiles;
  }
}

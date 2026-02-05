import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'app_logger.dart';

/// Utility class for image optimization
/// 
/// Constraints:
/// - Max file size: 2MB
/// - Max resolution: 1920px (width or height)
class ImageUtils {
  static const double maxFileSizeBytes = 1 * 1024 * 1024; // 1.5MB
  static const int maxResolution = 1920;
  static const int defaultQuality = 85;

  /// Compress and optimize an image file
  /// 
  /// Returns the optimized image file or the original if optimization fails
  static Future<File> optimizeImage(File file) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      AppLogger.debug('Starting image optimization', {
        'path': file.path,
        'originalSize': await _getFileSizeInKB(file),
      });

      // Check if image needs optimization
      final fileSize = await file.length();
      if (fileSize <= maxFileSizeBytes) {
        AppLogger.debug('Image already under 1MB, skipping compression');
        return file;
      }

      // Get temporary directory for compressed file
      final dir = await getTemporaryDirectory();
      final targetPath = path.join(
        dir.path,
        '${DateTime.now().millisecondsSinceEpoch}_optimized.jpg',
      );

      // Compress image with quality adjustment
      File? result = await _compressWithQuality(
        file,
        targetPath,
        quality: defaultQuality,
      );

      // If still too large, reduce quality further
      int quality = defaultQuality;
      while (result != null && await result.length() > maxFileSizeBytes && quality > 50) {
        quality -= 10;
        AppLogger.debug('Image still too large, reducing quality to $quality');
        result = await _compressWithQuality(file, targetPath, quality: quality);
      }

      stopwatch.stop();

      if (result != null) {
        final originalSize = await file.length();
        final compressedSize = await result.length();
        final reduction = ((originalSize - compressedSize) / originalSize * 100).toStringAsFixed(1);
        
        AppLogger.performance('Image optimization', stopwatch.elapsed);
        AppLogger.info('Image optimized successfully', {
          'reduction': '$reduction%',
          'original': await _getFileSizeInKB(file),
          'compressed': await _getFileSizeInKB(result),
          'quality': quality,
        });
        
        return result;
      }

      AppLogger.warning('Image compression returned null, using original');
      return file;
      
    } catch (e, stackTrace) {
      stopwatch.stop();
      AppLogger.error('Image optimization failed', e, stackTrace);
      return file; // Return original on error
    }
  }

  /// Compress image with specified quality and resolution constraints
  static Future<File?> _compressWithQuality(
    File file,
    String targetPath,
    {required int quality}
  ) async {
    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: quality,
      minWidth: maxResolution,
      minHeight: maxResolution,
      format: CompressFormat.jpeg,
    );

    return result != null ? File(result.path) : null;
  }

  /// Get file size in KB for logging
  static Future<String> _getFileSizeInKB(File file) async {
    final bytes = await file.length();
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  /// Batch optimize multiple images
  static Future<List<File>> optimizeImages(List<File> files) async {
    AppLogger.info('Optimizing ${files.length} images');
    
    final optimizedFiles = <File>[];
    for (final file in files) {
      final optimized = await optimizeImage(file);
      optimizedFiles.add(optimized);
    }
    
    return optimizedFiles;
  }
}

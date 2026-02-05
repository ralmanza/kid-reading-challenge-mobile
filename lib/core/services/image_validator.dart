import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../utils/app_logger.dart';

/// Validador de imágenes para prevenir el envío de fotos inválidas
/// que no sean resúmenes escritos.
///
/// Validaciones implementadas:
/// - Aspect ratio (documentos suelen ser verticales)
/// - Tamaño mínimo de archivo
/// - Resolución mínima
/// - Formato de imagen válido
class ImageValidator {
  // Configuración de validaciones
  static const double minAspectRatio = 0.3; // Muy horizontal
  static const double maxAspectRatio = 1.5; // Muy cuadrado/horizontal
  static const int minFileSizeBytes = 30 * 1024; // 30KB
  static const int minWidth = 400;
  static const int minHeight = 400;

  /// Valida si una imagen parece ser un documento/resumen
  static Future<ImageValidationResult> validate(File imageFile) async {
    try {
      // 1. Validar que el archivo existe
      if (!await imageFile.exists()) {
        return ImageValidationResult.invalid(
          'El archivo de imagen no existe',
        );
      }

      // 2. Validar tamaño de archivo
      final fileSize = await imageFile.length();
      if (fileSize < minFileSizeBytes) {
        return ImageValidationResult.invalid(
          'La imagen es muy pequeña. Asegúrate de tomar una foto clara de tu resumen.',
        );
      }

      // 3. Decodificar imagen para análisis
      final Uint8List imageBytes = await imageFile.readAsBytes();
      final img.Image? decodedImage = img.decodeImage(imageBytes);

      if (decodedImage == null) {
        return ImageValidationResult.invalid(
          'No se pudo leer la imagen. Intenta con otra foto.',
        );
      }

      // 4. Validar resolución mínima
      if (decodedImage.width < minWidth || decodedImage.height < minHeight) {
        return ImageValidationResult.invalid(
          'La resolución de la imagen es muy baja. Toma una foto más clara.',
        );
      }

      // 5. Validar aspect ratio (documentos suelen ser verticales)
      final aspectRatio = decodedImage.width / decodedImage.height;

      if (aspectRatio < minAspectRatio) {
        return ImageValidationResult.invalid(
          'La imagen parece estar muy inclinada. Toma la foto desde arriba.',
        );
      }

      if (aspectRatio > maxAspectRatio) {
        return ImageValidationResult.invalid(
          'La imagen no parece ser un documento. Asegúrate de fotografiar tu resumen completo.',
        );
      }

      // 6. Validar brillo promedio (documentos suelen ser claros)
      final brightness = _calculateAverageBrightness(decodedImage);
      if (brightness < 30) {
        return ImageValidationResult.invalid(
          'La imagen está muy oscura. Toma la foto con mejor iluminación.',
        );
      }

      // Todas las validaciones pasaron
      return ImageValidationResult.valid();
    } catch (e, stackTrace) {
      AppLogger.error('Error validating image', e, stackTrace);
      return ImageValidationResult.invalid(
        'Error al validar la imagen. Intenta de nuevo.',
      );
    }
  }

  /// Valida múltiples imágenes
  static Future<ImageValidationResult> validateMultiple(
    List<File> images,
  ) async {
    for (int i = 0; i < images.length; i++) {
      final result = await validate(images[i]);
      if (!result.isValid) {
        return ImageValidationResult.invalid(
          'Foto ${i + 1}: ${result.message}',
        );
      }
    }
    return ImageValidationResult.valid();
  }

  /// Calcula el brillo promedio de una imagen (0-255)
  static double _calculateAverageBrightness(img.Image image) {
    int totalBrightness = 0;
    int pixelCount = 0;

    // Muestrear cada 10 píxeles para mejor rendimiento
    for (int y = 0; y < image.height; y += 10) {
      for (int x = 0; x < image.width; x += 10) {
        final pixel = image.getPixel(x, y);
        
        // Calcular luminosidad usando fórmula estándar
        final r = pixel.r;
        final g = pixel.g;
        final b = pixel.b;
        final brightness = (0.299 * r + 0.587 * g + 0.114 * b);
        
        totalBrightness += brightness.toInt();
        pixelCount++;
      }
    }

    return pixelCount > 0 ? totalBrightness / pixelCount : 0;
  }
}

/// Resultado de la validación de imagen
class ImageValidationResult {
  final bool isValid;
  final String message;

  ImageValidationResult.valid()
      : isValid = true,
        message = '';

  ImageValidationResult.invalid(this.message) : isValid = false;
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/photo_preview_grid.dart';
import '../widgets/tips_section.dart';

class ValidateSummary extends StatefulWidget {
  const ValidateSummary({super.key});

  @override
  State<ValidateSummary> createState() => _ValidateSummaryState();
}

class _ValidateSummaryState extends State<ValidateSummary> {
  final ImagePicker _picker = ImagePicker();
  final List<File> _selectedPhotos = [];
  final int _maxPhotos = 5;
  bool _isValidating = false;
  String? _validationMessage;
  
  // Text controllers for book info
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  // Localized strings (hardcoded for now, can be replaced with proper l10n)
  static const String _validateSummaryTitle = "Validar Resumen";
  static const String _photoLimitHint =
      "Puedes agregar hasta 5 fotos si tu resumen tiene varias páginas";
  static const String _takePhotoTitle = "Cámara";
  static const String _selectFromGalleryTitle = "Galería";
  static const String _bookTitleLabel = "Título del libro";
  static const String _bookTitleHint = "Escribe el título del libro";
  static const String _authorLabel = "Autor (opcional)";
  static const String _authorHint = "Escribe el nombre del autor";
  static const String _tipsTitle = "📝 Consejos para tu resumen:";
  static const List<String> _tips = [
    "Escribe con letra clara y legible",
    "Menciona los personajes principales",
    "Cuenta qué pasó en la historia",
    "Asegúrate de que las fotos estén bien iluminadas",
    "Si tu resumen tiene varias páginas, sube todas las fotos",
  ];
  static const String _validateButtonTitle = "Validar mi resumen";
  static const String _photoLimitReached = "Has alcanzado el límite de 5 fotos";
  static const String _noPhotosSelected =
      "Debes agregar al menos una foto de tu resumen";
  static const String _titleRequired = "El título del libro es requerido";
  static const String _validationSuccess =
      "¡Excelente! Tu resumen ha sido enviado para validación";

  Future<void> _takePhoto() async {
    if (_selectedPhotos.length >= _maxPhotos) {
      _showMessage(_photoLimitReached, isError: true);
      return;
    }

    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo != null) {
        setState(() {
          _selectedPhotos.add(File(photo.path));
        });
      }
    } catch (e) {
      _showMessage('Error al tomar la foto: $e', isError: true);
    }
  }

  Future<void> _pickFromGallery() async {
    if (_selectedPhotos.length >= _maxPhotos) {
      _showMessage(_photoLimitReached, isError: true);
      return;
    }

    try {
      final List<XFile> photos = await _picker.pickMultiImage(
        imageQuality: 85,
      );

      if (photos.isNotEmpty) {
        setState(() {
          final remainingSlots = _maxPhotos - _selectedPhotos.length;
          final photosToAdd = photos.take(remainingSlots);
          _selectedPhotos.addAll(photosToAdd.map((xFile) => File(xFile.path)));
        });

        if (photos.length > (_maxPhotos - _selectedPhotos.length)) {
          _showMessage(
            'Solo se agregaron $_maxPhotos fotos (límite alcanzado)',
            isError: true,
          );
        }
      }
    } catch (e) {
      _showMessage('Error al seleccionar fotos: $e', isError: true);
    }
  }

  void _deletePhoto(int index) {
    setState(() {
      _selectedPhotos.removeAt(index);
      _validationMessage = null;
    });
  }

  Future<void> _validateSummary() async {
    if (_selectedPhotos.isEmpty) {
      _showMessage(_noPhotosSelected, isError: true);
      return;
    }

    // Validate title is not empty
    if (_titleController.text.trim().isEmpty) {
      _showMessage(_titleRequired, isError: true);
      return;
    }

    setState(() {
      _isValidating = true;
      _validationMessage = null;
    });

    // Simulate validation process
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isValidating = false;
    });

    // Here you would typically send the photos to your backend for validation
    // For now, we'll just show a success message
    _showMessage(_validationSuccess, isError: false);
  }

  void _showMessage(String message, {required bool isError}) {
    setState(() {
      _validationMessage = message;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text(_validateSummaryTitle),
      ),
      body: Column(
        children: [
          // Scrollable content area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photo limit hint
                  Text(
                    _photoLimitHint,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textLight,
                        ),
                  ),
                  const SizedBox(height: 24),

                  // Photo Preview Grid
                  if (_selectedPhotos.isNotEmpty) ...[
                    PhotoPreviewGrid(
                      photos: _selectedPhotos,
                      onDeletePhoto: _deletePhoto,
                    ),
                    const SizedBox(height: 24),
                    
                    // Book Title Field (Required)
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: _bookTitleLabel,
                        hintText: _bookTitleHint,
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.lightGray),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.lightGray, width: 2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
                        ),
                        prefixIcon: const Icon(Icons.book, color: AppColors.primaryGreen),
                        suffixIcon: const Icon(Icons.star, color: AppColors.error, size: 12),
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Author Field (Optional)
                    TextField(
                      controller: _authorController,
                      decoration: InputDecoration(
                        labelText: _authorLabel,
                        hintText: _authorHint,
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.lightGray),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.lightGray, width: 2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.brightBlue, width: 2),
                        ),
                        prefixIcon: const Icon(Icons.person, color: AppColors.brightBlue),
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Tips Section - Only show when NO photos are selected
                  if (_selectedPhotos.isEmpty) ...[
                    const TipsSection(
                      title: _tipsTitle,
                      tips: _tips,
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Validation Message
                  if (_validationMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _validationMessage == _validationSuccess
                            ? AppColors.lightGreen
                            : AppColors.lightOrange,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _validationMessage == _validationSuccess
                              ? AppColors.success
                              : AppColors.warning,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _validationMessage == _validationSuccess
                                ? Icons.check_circle
                                : Icons.info,
                            color: _validationMessage == _validationSuccess
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _validationMessage!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          ),

          // Fixed bottom action buttons
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Camera and Gallery buttons row
                  Row(
                    children: [
                      // Camera Button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _takePhoto,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.purple,
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.camera_alt, size: 28),
                              const SizedBox(height: 6),
                              Text(
                                _takePhotoTitle,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Gallery Button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _pickFromGallery,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brightBlue,
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.photo_library, size: 28),
                              const SizedBox(height: 6),
                              Text(
                                _selectFromGalleryTitle,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Validate button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isValidating ? null : _validateSummary,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: AppColors.white,
                        disabledBackgroundColor: AppColors.lightGray,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isValidating
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(AppColors.white),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle_outline, size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  _validateButtonTitle,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

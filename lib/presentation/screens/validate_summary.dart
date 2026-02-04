import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_logger.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/image_utils.dart';
import '../providers/summary_provider.dart';
import '../widgets/photo_preview_grid.dart';
import '../widgets/tips_section.dart';
import 'summary_result_screen.dart';

class ValidateSummary extends ConsumerStatefulWidget {
  const ValidateSummary({super.key});

  @override
  ConsumerState<ValidateSummary> createState() => _ValidateSummaryState();
}

class _ValidateSummaryState extends ConsumerState<ValidateSummary> {
  final ImagePicker _picker = ImagePicker();
  final List<File> _selectedPhotos = [];
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final int _maxPhotos = 5;
  bool _hasNavigated = false;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  static const String _validateSummaryTitle = "Validar Resumen";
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
    "Si tu resumen tiene varias páginas, sube todas las fotos(Máximo 5 fotos)",
  ];
  static const String _validateButtonTitle = "Validar mi resumen";
  static const String _photoLimitReached = "Has alcanzado el límite de 5 fotos";
  static const String _noPhotosSelected =
      "Debes agregar al menos una foto de tu resumen";
  static const String _titleRequired = "El título del libro es requerido";

  Future<void> _takePhoto() async {
    if (_selectedPhotos.length >= _maxPhotos) {
      AppSnackBar.showWarning(context, _photoLimitReached);
      return;
    }

    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo != null) {
        final optimizedPhoto = await ImageUtils.optimizeImage(File(photo.path));

        setState(() {
          _selectedPhotos.add(optimizedPhoto);
        });
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error taking photo', e, stackTrace);
      if (mounted) {
        AppSnackBar.showError(context, 'Error al tomar la foto');
      }
    }
  }

  Future<void> _pickFromGallery() async {
    if (_selectedPhotos.length >= _maxPhotos) {
      AppSnackBar.showWarning(context, _photoLimitReached);
      return;
    }

    try {
      final List<XFile> photos = await _picker.pickMultiImage(imageQuality: 85);

      if (photos.isNotEmpty) {
        final remainingSlots = _maxPhotos - _selectedPhotos.length;
        final photosToAdd = photos.take(remainingSlots).toList();

        final optimizedPhotos = await ImageUtils.optimizeImages(
          photosToAdd.map((xFile) => File(xFile.path)).toList(),
        );

        setState(() {
          _selectedPhotos.addAll(optimizedPhotos);
        });
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error picking photos from gallery', e, stackTrace);
      if (mounted) {
        AppSnackBar.showError(context, 'Error al seleccionar fotos');
      }
    }
  }

  void _deletePhoto(int index) {
    setState(() {
      _selectedPhotos.removeAt(index);
    });
  }

  void _handleValidation() {
    if (_selectedPhotos.isEmpty) {
      AppSnackBar.showError(context, _noPhotosSelected);
      return;
    }

    if (_titleController.text.trim().isEmpty) {
      AppSnackBar.showError(context, _titleRequired);
      return;
    }

    ref.read(validationProvider.notifier).validateSummary(
          bookTitle: _titleController.text.trim(),
          author: _authorController.text.trim().isEmpty
              ? null
              : _authorController.text.trim(),
          photos: _selectedPhotos,
        );
  }



  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(validationProvider);

    ref.listen<ValidationState>(validationProvider, (previous, next) {
      if (next.result != null && !next.isLoading && !_hasNavigated) {
        _hasNavigated = true;

        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (context) => SummaryResultScreen(result: next.result!),
              ),
            )
            .then((_) {
              _hasNavigated = false;
              _selectedPhotos.clear();
              _titleController.clear();
              _authorController.clear();
              setState(() {});
            });
      }

      if (previous?.isLoading == true && !next.isLoading && next.result == null) {
        final error = ref.read(validationProvider.notifier).lastError;
        if (error != null) {
          AppSnackBar.showError(context, 'Error al validar el resumen. Intenta de nuevo.');
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text(_validateSummaryTitle)),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_selectedPhotos.isNotEmpty) ...[
                    PhotoPreviewGrid(
                      photos: _selectedPhotos,
                      onDeletePhoto: _deletePhoto,
                    ),
                    const SizedBox(height: 24),
                    _buildBookInfoForm(),
                    const SizedBox(height: 20),
                  ],

                  if (_selectedPhotos.isEmpty) ...[
                    const TipsSection(title: _tipsTitle, tips: _tips),
                  ],
                ],
              ),
            ),
          ),

          _buildBottomActions(validationState.isLoading),
        ],
      ),
    );
  }

  Widget _buildBookInfoForm() {
    return Column(
      children: [
        TextField(
          controller: _titleController,
          decoration: InputDecoration(
            labelText: _bookTitleLabel,
            hintText: _bookTitleHint,
            filled: true,
            fillColor: AppColors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.book, color: AppColors.primaryGreen),
            suffixIcon: const Icon(
              Icons.star,
              color: AppColors.error,
              size: 12,
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _authorController,
          decoration: InputDecoration(
            labelText: _authorLabel,
            hintText: _authorHint,
            filled: true,
            fillColor: AppColors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.person, color: AppColors.brightBlue),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions(bool isLoading) {
    return Container(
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
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _takePhoto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purple,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.camera_alt, size: 28),
                        SizedBox(height: 6),
                        Text(_takePhotoTitle, style: TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _pickFromGallery,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brightBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_library, size: 28),
                        SizedBox(height: 6),
                        Text(
                          _selectFromGalleryTitle,
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: isLoading ? null : _handleValidation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline),
                          SizedBox(width: 12),
                          Text(
                            _validateButtonTitle,
                            style: TextStyle(fontSize: 18),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_logger.dart';
import '../../core/services/analytics_service.dart';
import '../utils/app_snackbar.dart';
import '../../core/utils/image_utils.dart';
import '../providers/viewmodel_providers.dart';
import '../viewmodels/validation_state.dart';
import '../widgets/photo_carousel.dart';
import '../widgets/empty_photo_state.dart';
import '../widgets/fullscreen_photo_viewer.dart';
import '../widgets/validation_loading_overlay.dart';
import '../widgets/validation_error_overlay.dart';
import 'summary_result_screen.dart';
import 'quiz_screen.dart';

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
  static const String _bookTitleLabel = "Título del libro";
  static const String _bookTitleHint = "Escribe el título del libro";
  static const String _authorLabel = "Autor (opcional)";
  static const String _authorHint = "Escribe el nombre del autor";
  static const String _validateButtonTitle = "Validar mi resumen";
  static const String _photoLimitReached = "Has alcanzado el límite de 5 fotos";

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
        
        AnalyticsService.instance.logPhotoAdded(
          source: 'camera',
          currentPhotoCount: _selectedPhotos.length,
          maxPhotos: _maxPhotos,
        );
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
        
        for (int i = 0; i < optimizedPhotos.length; i++) {
          AnalyticsService.instance.logPhotoAdded(
            source: 'gallery',
            currentPhotoCount: _selectedPhotos.length - optimizedPhotos.length + i + 1,
            maxPhotos: _maxPhotos,
          );
        }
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
    
    AnalyticsService.instance.logPhotoRemoved(
      remainingPhotoCount: _selectedPhotos.length,
    );
  }

  void _showPhotoPickerDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.purple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.camera_alt, color: AppColors.purple),
                ),
                title: const Text('Tomar foto'),
                subtitle: const Text('Usa la cámara'),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.brightBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.photo_library, color: AppColors.brightBlue),
                ),
                title: const Text('Seleccionar de galería'),
                subtitle: const Text('Elige fotos existentes'),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFullscreenPhoto(int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FullscreenPhotoViewer(
          photos: _selectedPhotos,
          initialIndex: index,
          onDelete: (deleteIndex) {
            setState(() {
              _selectedPhotos.removeAt(deleteIndex);
            });
          },
        ),
      ),
    );
  }

  void _handleValidation() {
    final bookTitle = _titleController.text.trim();
    final author = _authorController.text.trim();
    
    AnalyticsService.instance.logReadingSessionStarted(
      bookTitle: bookTitle,
      author: author.isEmpty ? null : author,
      photoCount: _selectedPhotos.length,
    );
    
    AnalyticsService.instance.logValidationStarted(
      bookTitle: bookTitle,
      author: author.isEmpty ? null : author,
      photoCount: _selectedPhotos.length,
    );
    
    final input = ValidationInput(
      photos: _selectedPhotos,
      bookTitle: bookTitle,
      author: author.isEmpty ? null : author,
    );

    ref.read(validationViewModelProvider.notifier).validateSummary(input);
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(validationViewModelProvider);

    ref.listen<ValidationState>(validationViewModelProvider, (previous, next) {
      switch (next) {
        case ValidationSuccess(:final result):
          if (!_hasNavigated) {
            _hasNavigated = true;
            
            if (result.suggestedQuestions.isNotEmpty) {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (context) => QuizScreen(
                        result: result,
                        questions: result.suggestedQuestions,
                        bookTitle: _titleController.text.trim(),
                        photoCount: _selectedPhotos.length,
                      ),
                    ),
                  )
                  .then((_) {
                    _hasNavigated = false;
                    _selectedPhotos.clear();
                    _titleController.clear();
                    _authorController.clear();
                    ref.read(validationViewModelProvider.notifier).reset();
                    setState(() {});
                  });
            } else {
              // No quiz, go directly to result screen
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (context) => SummaryResultScreen(
                        result: result,
                        quizPassed: result.readingVerified,
                        bookTitle: _titleController.text.trim(),
                        photoCount: _selectedPhotos.length,
                      ),
                    ),
                  )
                  .then((_) {
                    _hasNavigated = false;
                    _selectedPhotos.clear();
                    _titleController.clear();
                    _authorController.clear();
                    ref.read(validationViewModelProvider.notifier).reset();
                    setState(() {});
                  });
            }
          }
        case ValidationError():
          break;
        default:
          break;
      }
    });

    final isLoading = validationState is ValidationLoading;

    return Stack(
      children: [
        Scaffold(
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
                      // Animated transition between empty state and photo carousel
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                          );
                        },
                        child: _selectedPhotos.isEmpty
                            ? EmptyPhotoState(
                                key: const ValueKey('empty'),
                                onTakePhoto: _takePhoto,
                                onPickFromGallery: _pickFromGallery,
                              )
                            : PhotoCarousel(
                                key: const ValueKey('carousel'),
                                photos: _selectedPhotos,
                                maxPhotos: _maxPhotos,
                                onDeletePhoto: _deletePhoto,
                                onPhotoTap: _showFullscreenPhoto,
                              ),
                      ),

                      // Show add photo button and form when photos are selected
                      if (_selectedPhotos.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildAddPhotoButton(),
                        const SizedBox(height: 24),
                        _buildBookInfoForm(),
                      ],
                    ],
                  ),
                ),
              ),

              // Bottom actions - only show when photos are selected
              if (_selectedPhotos.isNotEmpty) _buildBottomActions(isLoading),
            ],
          ),
        ),

        // Loading overlay
        if (isLoading) const ValidationLoadingOverlay(),

        // Error overlay
        if (validationState case ValidationError(:final message))
          ValidationErrorOverlay(
            message: message,
            onRetry: _handleValidation,
            onCancel: () {
              ref.read(validationViewModelProvider.notifier).reset();
            },
          ),
      ],
    );
  }

  Widget _buildAddPhotoButton() {
    final canAddMore = _selectedPhotos.length < _maxPhotos;
    
    return Center(
      child: OutlinedButton.icon(
        onPressed: canAddMore ? _showPhotoPickerDialog : null,
        icon: Icon(
          Icons.add_photo_alternate,
          size: 20,
        ),
        label: Text(
          canAddMore 
              ? 'Agregar foto (${_selectedPhotos.length}/$_maxPhotos)'
              : 'Máximo de fotos alcanzado',
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: canAddMore ? AppColors.primaryGreen : AppColors.textSecondary,
          side: BorderSide(
            color: canAddMore 
                ? AppColors.primaryGreen 
                : AppColors.textSecondary.withValues(alpha: 0.3),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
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
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: isLoading ? null : _handleValidation,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              disabledBackgroundColor: AppColors.primaryGreen.withValues(alpha: 0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline, size: 24),
                SizedBox(width: 12),
                Text(
                  _validateButtonTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

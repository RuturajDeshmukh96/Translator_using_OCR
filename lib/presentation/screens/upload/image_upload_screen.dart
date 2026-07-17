import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/route_names.dart';
import '../../providers/translation_provider.dart';

class ImageUploadScreen extends ConsumerStatefulWidget {
  const ImageUploadScreen({super.key});

  @override
  ConsumerState<ImageUploadScreen> createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends ConsumerState<ImageUploadScreen> {
  XFile? _selectedImage;
  bool _isUploading = false;

  String get _language {
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    return extra?['language'] as String? ?? 'nepali';
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 90,
    );
    if (image != null) {
      setState(() => _selectedImage = image);
    }
  }

  Future<void> _processImage() async {
    if (_selectedImage == null) return;

    setState(() => _isUploading = true);

    final bytes = await _selectedImage!.readAsBytes();

    ref.read(translationProvider.notifier).processFile(
      fileBytes: bytes,
      fileName: _selectedImage!.name,
      sourceLanguage: _language,
      fileType: 'image',
    );

    if (mounted) {
      context.push(RouteNames.processing, extra: {
        'source_language': _language,
        'file_type': 'image',
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Upload Image', style: AppTextStyles.h3),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Image preview area
            Expanded(
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedImage != null
                          ? AppColors.accent.withValues(alpha: 0.5)
                          : AppColors.cardBorder,
                      width: _selectedImage != null ? 2 : 1,
                    ),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: kIsWeb
                              ? Image.network(
                                  _selectedImage!.path,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => _buildPlaceholder(),
                                )
                              : Image.file(
                                  File(_selectedImage!.path),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => _buildPlaceholder(),
                                ),
                        )
                      : _buildPlaceholder(),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Language indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.language_rounded, size: 16, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    'Source: ${_language[0].toUpperCase()}${_language.substring(1)} → English',
                    style: AppTextStyles.labelMedium.copyWith(color: AppColors.accent),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            const SizedBox(height: 16),


            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_library_rounded),
                    label: Text(_selectedImage != null ? 'Change' : 'Select Image'),
                  ),
                ),
                if (_selectedImage != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isUploading ? null : _processImage,
                      icon: _isUploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.translate_rounded),
                      label: Text(_isUploading ? 'Processing...' : 'Translate'),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_rounded,
          size: 64,
          color: AppColors.textMuted.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 16),
        Text('Tap to select an image', style: AppTextStyles.bodySecondary),
        const SizedBox(height: 4),
        Text('JPG, PNG, WEBP supported', style: AppTextStyles.caption),
      ],
    );
  }
}

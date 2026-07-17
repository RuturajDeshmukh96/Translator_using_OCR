import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/route_names.dart';
import '../../providers/translation_provider.dart';

class CameraCaptureScreen extends ConsumerStatefulWidget {
  const CameraCaptureScreen({super.key});

  @override
  ConsumerState<CameraCaptureScreen> createState() =>
      _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends ConsumerState<CameraCaptureScreen> {
  XFile? _capturedImage;
  bool _isUploading = false;

  String get _language {
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    return extra?['language'] as String? ?? 'nepali';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _captureImage();
    });
  }

  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 90,
    );
    if (image != null) {
      setState(() => _capturedImage = image);
    } else if (mounted && _capturedImage == null) {
      context.pop(); // User cancelled camera
    }
  }

  Future<void> _processImage() async {
    if (_capturedImage == null) return;

    setState(() => _isUploading = true);

    final bytes = await _capturedImage!.readAsBytes();

    ref.read(translationProvider.notifier).processFile(
      fileBytes: bytes,
      fileName: _capturedImage!.name,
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
        title: Text('Camera Capture', style: AppTextStyles.h3),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textSecondary),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _capturedImage != null
                        ? AppColors.accent.withValues(alpha: 0.5)
                        : AppColors.cardBorder,
                  ),
                ),
                child: _capturedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.network(
                          _capturedImage!.path,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => _buildPlaceholder(),
                        ),
                      )
                    : _buildPlaceholder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _captureImage,
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: Text(
                        _capturedImage != null ? 'Retake' : 'Take Photo'),
                  ),
                ),
                if (_capturedImage != null) ...[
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
                      label: Text(
                          _isUploading ? 'Processing...' : 'Translate'),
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
          Icons.camera_alt_rounded,
          size: 64,
          color: AppColors.textMuted.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 16),
        Text('Opening camera...', style: AppTextStyles.bodySecondary),
      ],
    );
  }
}

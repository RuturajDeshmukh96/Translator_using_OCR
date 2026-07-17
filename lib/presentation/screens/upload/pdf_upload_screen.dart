import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/route_names.dart';
import '../../providers/translation_provider.dart';

class PdfUploadScreen extends ConsumerStatefulWidget {
  const PdfUploadScreen({super.key});

  @override
  ConsumerState<PdfUploadScreen> createState() => _PdfUploadScreenState();
}

class _PdfUploadScreenState extends ConsumerState<PdfUploadScreen> {
  PlatformFile? _selectedFile;
  bool _isUploading = false;

  String get _language {
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    return extra?['language'] as String? ?? 'nepali';
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
      withReadStream: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _selectedFile = result.files.first);
    }
  }

  Future<void> _processPdf() async {
    if (_selectedFile?.bytes == null) return;

    setState(() => _isUploading = true);

    ref.read(translationProvider.notifier).processFile(
      fileBytes: _selectedFile!.bytes!,
      fileName: _selectedFile!.name,
      sourceLanguage: _language,
      fileType: 'pdf',
    );

    if (mounted) {
      context.push(RouteNames.processing, extra: {
        'source_language': _language,
        'file_type': 'pdf',
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Upload PDF', style: AppTextStyles.h3),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _pickPdf,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedFile != null
                          ? AppColors.accent.withValues(alpha: 0.5)
                          : AppColors.cardBorder,
                      width: _selectedFile != null ? 2 : 1,
                    ),
                  ),
                  child: _selectedFile != null
                      ? _buildFileInfo()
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

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickPdf,
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: Text(_selectedFile != null ? 'Change' : 'Select PDF'),
                  ),
                ),
                if (_selectedFile != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isUploading ? null : _processPdf,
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
          Icons.picture_as_pdf_rounded,
          size: 64,
          color: AppColors.textMuted.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 16),
        Text('Tap to select a PDF', style: AppTextStyles.bodySecondary),
        const SizedBox(height: 4),
        Text('Multi-page scanned documents', style: AppTextStyles.caption),
      ],
    );
  }

  Widget _buildFileInfo() {
    final sizeMB = (_selectedFile!.size / (1024 * 1024)).toStringAsFixed(1);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFFF6B6B).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.picture_as_pdf_rounded,
            size: 40,
            color: Color(0xFFFF6B6B),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            _selectedFile!.name,
            style: AppTextStyles.h3,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 8),
        Text('$sizeMB MB', style: AppTextStyles.caption),
      ],
    );
  }
}

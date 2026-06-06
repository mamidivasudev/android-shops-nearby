import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/ocr_service.dart';
import '../../../services/storage_service.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/common/common_widgets.dart';

class ImageRequestScreen extends ConsumerStatefulWidget {
  const ImageRequestScreen({super.key});

  @override
  ConsumerState<ImageRequestScreen> createState() => _ImageRequestScreenState();
}

class _ImageRequestScreenState extends ConsumerState<ImageRequestScreen> {
  final OcrService _ocrService = OcrService();
  final StorageService _storageService = StorageService();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  List<String> _extractedItems = [];
  bool _isProcessing = false;
  bool _isUploading = false;
  String? _uploadedUrl;

  Future<void> _pickImage(ImageSource source) async {
    final xFile = await _picker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 1920,
    );
    if (xFile == null) return;

    setState(() {
      _selectedImage = File(xFile.path);
      _extractedItems = [];
      _uploadedUrl = null;
    });

    await _processImage();
  }

  Future<void> _processImage() async {
    if (_selectedImage == null) return;
    setState(() => _isProcessing = true);

    try {
      final text = await _ocrService.extractText(_selectedImage!.path);
      final items = _ocrService.parseGroceryList(text);
      setState(() => _extractedItems = items);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('OCR failed: $e'),
            backgroundColor: AppColors.error),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _uploadAndProceed() async {
    if (_selectedImage == null || _extractedItems.isEmpty) return;
    setState(() => _isUploading = true);

    try {
      _uploadedUrl = await _storageService.uploadImage(_selectedImage!, 'ocr');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image uploaded! Select a shop to send this request.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _removeItem(int index) {
    setState(() => _extractedItems.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'Photo Shopping Request'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.secondary.withOpacity(0.15),
                    AppColors.primary.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: AppColors.secondary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Take a photo of your handwritten grocery list or any product list. Our OCR will extract the items automatically.',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(),

            const SizedBox(height: 24),
            Text('Choose Image Source',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    )),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _sourceButton(
                    icon: Icons.camera_alt_rounded,
                    label: 'Camera',
                    color: AppColors.primary,
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _sourceButton(
                    icon: Icons.photo_library_rounded,
                    label: 'Gallery',
                    color: AppColors.secondary,
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 100.ms),

            if (_selectedImage != null) ...[
              const SizedBox(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  _selectedImage!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),
            ],

            if (_isProcessing)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Extracting text from image...',
                          style: TextStyle(
                              fontFamily: 'Outfit',
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),

            if (_extractedItems.isNotEmpty) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Extracted Items (${_extractedItems.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          )),
                  TextButton.icon(
                    onPressed: _processImage,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Re-scan'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._extractedItems.asMap().entries.map(
                    (e) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline_rounded,
                              color: AppColors.success, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              e.value,
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _removeItem(e.key),
                            icon: const Icon(Icons.close_rounded,
                                size: 18, color: AppColors.textHint),
                          ),
                        ],
                      ),
                    ).animate(delay: (e.key * 30).ms).fadeIn().slideX(begin: 0.1),
                  ),
              const SizedBox(height: 24),
              LoadingButton(
                label: 'Upload & Find Shops',
                isLoading: _isUploading,
                onPressed: _uploadAndProceed,
                icon: const Icon(Icons.upload_rounded,
                    size: 18, color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sourceButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 36),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w600,
                  color: color,
                )),
          ],
        ),
      ),
    );
  }
}

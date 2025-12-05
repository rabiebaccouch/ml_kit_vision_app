import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../localization/app_localizations.dart';
import '../models/ml_result.dart';
import '../services/text_recognition_service.dart';
import '../services/result_storage_service.dart';
import '../providers/settings_provider.dart';

class TextRecognitionScreen extends StatefulWidget {
  const TextRecognitionScreen({super.key});

  @override
  State<TextRecognitionScreen> createState() => _TextRecognitionScreenState();
}

class _TextRecognitionScreenState extends State<TextRecognitionScreen> {
  final TextRecognitionService _textRecognitionService =
      TextRecognitionService();
  final ResultStorageService _storageService = ResultStorageService();
  final ImagePicker _imagePicker = ImagePicker();

  Uint8List? _selectedImageBytes;
  String? _recognizedText;
  bool _isProcessing = false;
  String? _error;
  String _processingStatus = '';
  double _extractionProgress = 0.0;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('text_recognition')),
        actions: [
          if (_recognizedText != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _clearAll,
              tooltip: 'Start Over',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image display section
            _buildImageDisplay(),
            const SizedBox(height: 16),

            // Image info
            if (_selectedImageBytes != null) _buildImageInfo(),

            const SizedBox(height: 24),

            // Action buttons
            _buildActionButtons(localizations),

            const SizedBox(height: 24),

            // Processing indicator
            if (_isProcessing) _buildProcessingIndicator(),

            // Extract button
            if (!_isProcessing && _selectedImageBytes != null)
              _buildExtractButton(),

            // Error message
            if (_error != null) _buildErrorMessage(),

            // Recognized text
            if (_recognizedText != null) _buildResultSection(localizations),
          ],
        ),
      ),
    );
  }

  Widget _buildImageDisplay() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _selectedImageBytes != null
              ? Colors.transparent
              : Colors.grey[100],
        ),
        child: _selectedImageBytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _selectedImageBytes!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.broken_image,
                              size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            'Could not load image',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              )
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_search,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Select an image to extract text',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildImageInfo() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.blue, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Ready for text extraction',
                style: TextStyle(
                  color: Colors.blue[800],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              '${(_selectedImageBytes!.length / 1024).toStringAsFixed(1)} KB',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(AppLocalizations localizations) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.photo_library),
            label: Text(localizations.translate('select_image')),
            onPressed: _isProcessing ? null : _selectImage,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.camera_alt),
            label: Text(localizations.translate('take_photo')),
            onPressed: _isProcessing ? null : _takePhoto,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingIndicator() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: _extractionProgress,
                  strokeWidth: 4,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
                Text(
                  '${(_extractionProgress * 100).toInt()}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _processingStatus,
              style: const TextStyle(
                color: Colors.blue,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Analyzing image for text...',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExtractButton() {
    return ElevatedButton.icon(
      icon: const Icon(Icons.text_fields, size: 24),
      label: const Text(
        'EXTRACT TEXT',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      onPressed: _extractText,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Card(
      elevation: 3,
      color: Colors.red[50],
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.red[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red[700]),
                const SizedBox(width: 8),
                const Text(
                  'Extraction Error',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _retryExtraction,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.red[700]!),
                      foregroundColor: Colors.red[700],
                    ),
                    child: const Text('Try Again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _clearError,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[700],
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Use Different Image'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultSection(AppLocalizations localizations) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            SizedBox(
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green[700]),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Text Extracted Successfully',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _recognizedText = null),
                    tooltip: 'Clear Result',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Text display container with dark background
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
                color: Colors.grey[900], // Dark background for better contrast
              ),
              constraints: const BoxConstraints(minHeight: 200, maxHeight: 400),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main extracted text with rich formatting
                    SelectableText.rich(
                      TextSpan(
                        children: _formatExtractedText(_recognizedText!),
                      ),
                    ),

                    // Separator for additional information
                    if (_recognizedText!.contains('Additional Information'))
                      const SizedBox(height: 20),

                    // Additional information section
                    if (_recognizedText!.contains('Additional Information'))
                      _buildAdditionalInfoSection(_recognizedText!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Action buttons
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.content_copy, size: 20),
                  label: const Text('Copy Text'),
                  onPressed: _copyToClipboard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
                if (!kIsWeb)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.save_alt, size: 20),
                    label: const Text('Save Result'),
                    onPressed: _saveResult,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),
            if (_recognizedText != null && _recognizedText!.isNotEmpty)
              Text(
                'Characters: ${_recognizedText!.replaceAll('\n', '').length} | Words: ${_recognizedText!.split(RegExp(r'\s+')).where((word) => word.isNotEmpty && !word.contains('•')).length}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _formatExtractedText(String text) {
    final List<TextSpan> spans = [];
    final lines = text.split('\n');

    for (final line in lines) {
      final lineWithNewline = '$line\n';

      if (line.contains('✅')) {
        // Success message - bold and green
        spans.add(TextSpan(
          text: lineWithNewline,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
            fontSize: 16,
          ),
        ));
      } else if (line.contains('────────────────────────────────────')) {
        // Separator line - grey and smaller
        spans.add(TextSpan(
          text: lineWithNewline,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ));
      } else if (line.contains('Additional Information:')) {
        // Section header - bold and blue
        spans.add(TextSpan(
          text: lineWithNewline,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue,
            fontSize: 14,
          ),
        ));
      } else if (line.trim().startsWith('•')) {
        // List items - lighter color
        spans.add(TextSpan(
          text: lineWithNewline,
          style: TextStyle(
            color: Colors.grey[300],
            fontSize: 13,
          ),
        ));
      } else if (line.trim().isEmpty) {
        // Empty lines - just add newline
        spans.add(const TextSpan(text: '\n'));
      } else {
        // Regular text - white
        spans.add(TextSpan(
          text: lineWithNewline,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
          ),
        ));
      }
    }

    return spans;
  }

  Widget _buildAdditionalInfoSection(String text) {
    // Extract the additional information section
    final lines = text.split('\n');
    final additionalInfoStart =
        lines.indexWhere((line) => line.contains('Additional Information:'));

    if (additionalInfoStart == -1) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: Colors.grey[800]!.withOpacity(0.5),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Additional Information:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          ...lines
              .sublist(additionalInfoStart + 1)
              .where((line) =>
                  line.trim().isNotEmpty &&
                  !line.contains('────────────────────────────────────'))
              .map((line) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                line,
                style: TextStyle(
                  color: Colors.grey[300],
                  fontSize: 13,
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Future<void> _selectImage() async {
    try {
      setState(() {
        _processingStatus = 'Loading image...';
        _extractionProgress = 0.1;
      });

      final XFile? image =
          await _imagePicker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        setState(() {
          _processingStatus = 'Processing image data...';
          _extractionProgress = 0.3;
        });

        final bytes = await image.readAsBytes();

        setState(() {
          _selectedImageBytes = bytes;
          _recognizedText = null;
          _error = null;
          _processingStatus = '';
          _extractionProgress = 0.0;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error selecting image: $e';
        _processingStatus = '';
        _extractionProgress = 0.0;
      });
    }
  }

  Future<void> _takePhoto() async {
    try {
      setState(() {
        _processingStatus = 'Opening camera...';
        _extractionProgress = 0.1;
      });

      final XFile? image =
          await _imagePicker.pickImage(source: ImageSource.camera);

      if (image != null) {
        setState(() {
          _processingStatus = 'Processing photo...';
          _extractionProgress = 0.3;
        });

        final bytes = await image.readAsBytes();

        setState(() {
          _selectedImageBytes = bytes;
          _recognizedText = null;
          _error = null;
          _processingStatus = '';
          _extractionProgress = 0.0;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error taking photo: $e';
        _processingStatus = '';
        _extractionProgress = 0.0;
      });
    }
  }

  Future<void> _extractText() async {
    if (_selectedImageBytes == null || _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _error = null;
      _processingStatus = 'Initializing text recognition...';
      _extractionProgress = 0.2;
    });

    try {
      setState(() {
        _processingStatus = 'Sending image to OCR service...';
        _extractionProgress = 0.4;
      });

      await Future.delayed(const Duration(milliseconds: 300));

      setState(() {
        _processingStatus = 'Extracting text...';
        _extractionProgress = 0.7;
      });

      // Actual text extraction using OCR.space API
      final text = await _textRecognitionService
          .recognizeTextFromBytes(_selectedImageBytes!);

      setState(() {
        _processingStatus = 'Finalizing...';
        _extractionProgress = 0.9;
      });

      await Future.delayed(const Duration(milliseconds: 200));

      // Vibrate on mobile
      if (!kIsWeb) {
        final settings = Provider.of<SettingsProvider>(context, listen: false);
        if (settings.vibrationEnabled) {
          await Vibration.vibrate(duration: 100);
        }
      }

      if (mounted) {
        setState(() {
          _recognizedText = text;
          _isProcessing = false;
          _processingStatus = '';
          _extractionProgress = 1.0;
        });

        // Reset progress after completion
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          setState(() {
            _extractionProgress = 0.0;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Text extraction failed: $e\n\n'
              'Please ensure:\n'
              '• Image is clear and focused\n'
              '• Text is horizontal and legible\n'
              '• Good lighting conditions\n'
              '• Try a different image format (JPEG/PNG)';
          _isProcessing = false;
          _processingStatus = '';
          _extractionProgress = 0.0;
        });
      }
    }
  }

  Future<void> _copyToClipboard() async {
    if (_recognizedText == null) return;

    try {
      // Clean the text before copying (remove additional info section)
      String textToCopy = _recognizedText!;
      final additionalInfoIndex = textToCopy.indexOf('Additional Information:');
      if (additionalInfoIndex != -1) {
        textToCopy = textToCopy.substring(0, additionalInfoIndex).trim();
      }

      await Clipboard.setData(ClipboardData(text: textToCopy));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Text copied to clipboard'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      // Clipboard API blocked by browser permissions
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('⚠️ Clipboard access blocked by browser'),
                const SizedBox(height: 4),
                Text(
                  'You can manually select and copy the text above.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _saveResult() async {
    if (_recognizedText == null || kIsWeb) return;

    final result = MLResult(
      type: 'text_recognition',
      imagePath: null,
      result: _recognizedText,
      timestamp: DateTime.now(),
    );

    try {
      await _storageService.saveResult(result);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Result saved successfully'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to save: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _retryExtraction() async {
    setState(() => _error = null);
    await _extractText();
  }

  void _clearError() {
    setState(() {
      _error = null;
      _selectedImageBytes = null;
      _recognizedText = null;
    });
  }

  void _clearAll() {
    setState(() {
      _selectedImageBytes = null;
      _recognizedText = null;
      _error = null;
      _isProcessing = false;
      _processingStatus = '';
      _extractionProgress = 0.0;
    });
  }

  @override
  void dispose() {
    _textRecognitionService.dispose();
    super.dispose();
  }
}

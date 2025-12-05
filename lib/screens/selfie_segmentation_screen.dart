import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vibration/vibration.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../localization/app_localizations.dart';
import '../models/ml_result.dart';
import '../services/selfie_segmentation_service.dart';
import '../services/result_storage_service.dart';
import '../providers/settings_provider.dart';

class SelfieSegmentationScreen extends StatefulWidget {
  const SelfieSegmentationScreen({super.key});

  @override
  State<SelfieSegmentationScreen> createState() =>
      _SelfieSegmentationScreenState();
}

class _SelfieSegmentationScreenState extends State<SelfieSegmentationScreen> {
  final SelfieSegmentationService _segmentationService =
      SelfieSegmentationService();
  final ResultStorageService _storageService = ResultStorageService();
  final ImagePicker _imagePicker = ImagePicker();

  String? _selectedImagePath;
  Uint8List? _selectedImageBytes;
  String? _processedImagePath;
  Uint8List? _processedImageBytes;
  bool _isProcessing = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('image_processing')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_selectedImageBytes != null)
              Container(
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                ),
                child: Image.memory(_selectedImageBytes!, fit: BoxFit.cover),
              )
            else if (_selectedImagePath != null && !kIsWeb)
              Container(
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                ),
                child: Image.file(_selectedImagePath! as dynamic,
                    fit: BoxFit.cover),
              )
            else
              Container(
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                  color: Colors.grey[200],
                ),
                child: const Center(
                  child: Icon(Icons.image_not_supported,
                      size: 64, color: Colors.grey),
                ),
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: Text(localizations.translate('select_image')),
                    onPressed: _isProcessing ? null : _selectImage,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: Text(localizations.translate('take_photo')),
                    onPressed: _isProcessing ? null : _takePhoto,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_isProcessing)
              const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Processing image...'),
                ],
              )
            else if (_selectedImageBytes != null ||
                (_selectedImagePath != null && !kIsWeb))
              ElevatedButton.icon(
                icon: const Icon(Icons.auto_fix_high),
                label: const Text('Process Image'),
                onPressed: _processImage,
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red[900]),
                  ),
                ),
              ),
            if (_processedImageBytes != null)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.translate('processed_image'),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 300,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: Image.memory(_processedImageBytes!,
                          fit: BoxFit.cover),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _saveResult,
                      child: const Text('Save Result'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectImage() async {
    try {
      final XFile? image =
          await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImagePath = image.path;
          _selectedImageBytes = bytes;
          _processedImagePath = null;
          _processedImageBytes = null;
          _error = null;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error selecting image: $e';
      });
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image =
          await _imagePicker.pickImage(source: ImageSource.camera);
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImagePath = image.path;
          _selectedImageBytes = bytes;
          _processedImagePath = null;
          _processedImageBytes = null;
          _error = null;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error taking photo: $e';
      });
    }
  }

  Future<void> _processImage() async {
    if ((_selectedImagePath == null && _selectedImageBytes == null) ||
        _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _error = null;
    });

    try {
      Uint8List processedBytes;

      if (kIsWeb) {
        // For web, process directly from bytes
        processedBytes =
            await _segmentationService.processImageBytes(_selectedImageBytes!);
      } else {
        // For mobile, use file path
        final processedPath =
            await _segmentationService.segmentSelfie(_selectedImagePath!);
        final processedFile = _selectedImagePath! as dynamic;
        processedBytes = await processedFile.readAsBytes();
        _processedImagePath = processedPath;
      }

      final settings = Provider.of<SettingsProvider>(context, listen: false);
      if (settings.vibrationEnabled) {
        await Vibration.vibrate(duration: 100);
      }

      if (mounted) {
        setState(() {
          _processedImageBytes = processedBytes;
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error processing image: $e';
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _saveResult() async {
    if (_processedImageBytes == null) return;

    final result = MLResult(
      type: 'image_processing',
      imagePath: _selectedImagePath,
      result: kIsWeb ? 'web_image_processed' : _processedImagePath,
      timestamp: DateTime.now(),
      metadata: {'processed': true},
    );

    await _storageService.saveResult(result);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Result saved successfully')),
      );
    }
  }

  @override
  void dispose() {
    _segmentationService.dispose();
    super.dispose();
  }
}

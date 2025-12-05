import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class MobileTextRecognition {
  Future<String> extractText(Uint8List imageBytes) async {
    try {
      final textRecognizer =
          TextRecognizer(script: TextRecognitionScript.latin);

      // Get image dimensions
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final inputImage = InputImage.fromBytes(
        bytes: imageBytes,
        metadata: InputImageMetadata(
          size: ui.Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.yuv420,
          bytesPerRow: image.width,
        ),
      );

      final recognizedText = await textRecognizer.processImage(inputImage);
      textRecognizer.close();
      image.dispose();

      return recognizedText.text.trim();
    } catch (e) {
      // Try with default dimensions if above fails
      try {
        final textRecognizer =
            TextRecognizer(script: TextRecognitionScript.latin);

        final inputImage = InputImage.fromBytes(
          bytes: imageBytes,
          metadata: InputImageMetadata(
            size: const ui.Size(1000, 1000),
            rotation: InputImageRotation.rotation0deg,
            format: InputImageFormat.yuv420,
            bytesPerRow: 1000,
          ),
        );

        final recognizedText = await textRecognizer.processImage(inputImage);
        textRecognizer.close();

        return recognizedText.text.trim();
      } catch (e2) {
        throw Exception('Text extraction failed: $e2');
      }
    }
  }
}

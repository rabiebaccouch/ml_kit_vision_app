import 'dart:typed_data';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class TextRecognitionService {
  // OCR.space API configuration
  static const String _apiKey = 'K82727050688957'; // Free public key
  static const String _apiUrl = 'https://api.ocr.space/parse/image';

  Future<String> recognizeTextFromBytes(Uint8List imageBytes) async {
    try {
      // Always use OCR.space API for both web and mobile
      return await _extractTextWithOCRSpace(imageBytes);
    } catch (e) {
      return '''
Error extracting text: ${e.toString()}

Please ensure:
1. Image is clear and in focus
2. Text is horizontal and readable
3. Good lighting conditions
4. Image format is JPEG or PNG

If problems persist, try a different image.''';
    }
  }

  Future<String> _extractTextWithOCRSpace(Uint8List imageBytes) async {
    try {
      // Convert image bytes to base64
      final base64Image = base64Encode(imageBytes);

      // Prepare the request
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'apikey': _apiKey,
        },
        body: {
          'base64Image': 'data:image/jpeg;base64,$base64Image',
          'language': 'eng', // English language
          'isOverlayRequired': 'false',
          'OCREngine': '2', // Engine 2 is more accurate
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        // Check if OCR was successful
        if (jsonResponse['IsErroredOnProcessing'] == false) {
          final parsedResults = jsonResponse['ParsedResults'] as List;
          if (parsedResults.isNotEmpty) {
            String extractedText = parsedResults[0]['ParsedText'] as String;
            extractedText = extractedText.trim();

            if (extractedText.isNotEmpty) {
              // Clean the extracted text
              extractedText = _cleanExtractedText(extractedText);

              // Prepare the response
              final processingTime =
                  jsonResponse['ProcessingTimeInMilliseconds'];
              final characterCount = extractedText.length;

              return '''
✅ Text extracted successfully!

$extractedText

────────────────────────────────────
Additional Information:
• Processing time: ${processingTime}ms
• Character count: $characterCount
────────────────────────────────────''';
            } else {
              return 'No text found in the image. Please try with a clearer image containing text.';
            }
          } else {
            return 'OCR processing completed but no text results found.';
          }
        } else {
          final errorMessage =
              jsonResponse['ErrorMessage']?.join(', ') ?? 'Unknown error';
          throw Exception('OCR API error: $errorMessage');
        }
      } else {
        throw Exception(
            'API request failed with status: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback: Try to analyze the image locally
      try {
        return await _fallbackImageAnalysis(imageBytes);
      } catch (e2) {
        throw Exception(
            'Text extraction failed: $e\nFallback also failed: $e2');
      }
    }
  }

  String _cleanExtractedText(String text) {
    // Remove OCR.space specific headers if present
    text = text.replaceAll(
        RegExp(r'^[\s\S]*?Parsed Results\s*[\-\=]+\s*', caseSensitive: false),
        '');
    text = text.replaceAll(RegExp(r'\s*Page \d+\s*'), '');

    // Clean up formatting
    text = text.replaceAll(RegExp(r'\n\s*\n+'), '\n\n');
    text = text.replaceAll(RegExp(r'[ \t]{2,}'), ' ');
    text = text.trim();

    // Capitalize first letter of each sentence
    final sentences = text.split('. ');
    final cleanedSentences = sentences.map((sentence) {
      if (sentence.isNotEmpty) {
        return sentence[0].toUpperCase() + sentence.substring(1);
      }
      return sentence;
    }).toList();

    return cleanedSentences.join('. ');
  }

  Future<String> _fallbackImageAnalysis(Uint8List imageBytes) async {
    try {
      // Get basic image info
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      image.dispose();

      return '''
⚠️ OCR API temporarily unavailable.

Image Analysis:
• Dimensions: ${image.width} × ${image.height} pixels
• File Size: ${imageBytes.length} bytes
• Format: Detected

Please check your internet connection and try again.''';
    } catch (e) {
      return 'Could not analyze image. Please try again.';
    }
  }

  void dispose() {
    // Nothing to dispose
  }
}

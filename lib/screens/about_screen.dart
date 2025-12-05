import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('about')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Icons.auto_awesome, size: 80, color: Color(0xFF6366F1)),
                    const SizedBox(height: 16),
                    Text(
                      'ML Kit Vision',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text('Version 1.0.0'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'About the App',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              localizations.translate('about_text'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(
              'ML Kit Services',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text(
              '• Text Recognition (OCR): Extract text from images\n'
              '• Selfie Segmentation: Isolate person in selfie images',
              style: TextStyle(height: 1.6),
            ),
            const SizedBox(height: 24),
            Text(
              'Features',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text(
              '• Dark/Light Theme\n'
              '• Multiple Languages (English, Français, العربية)\n'
              '• Result History\n'
              '• Sound Effects\n'
              '• Vibration Feedback\n'
              '• Offline Processing',
              style: TextStyle(height: 1.6),
            ),
            const SizedBox(height: 24),
            Text(
              'Powered by',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text(
              'Google ML Kit Firebase\nhttps://developers.google.com/ml-kit',
              style: TextStyle(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

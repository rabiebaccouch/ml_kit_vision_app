import 'package:flutter/material.dart';
import 'dart:io';

class ResultDetailScreen extends StatelessWidget {
  final String type;
  final String result;
  final String? imagePath;

  const ResultDetailScreen({
    super.key,
    required this.type,
    required this.result,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(type == 'text_recognition' ? 'Text Recognition' : 'Selfie Segmentation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imagePath != null && File(imagePath!).existsSync())
              Container(
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                ),
                child: Image.file(File(imagePath!), fit: BoxFit.cover),
              ),
            const SizedBox(height: 24),
            Text(
              type == 'text_recognition' ? 'Recognized Text' : 'Result',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(result),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../models/ml_result.dart';
import '../services/result_storage_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ResultStorageService _storageService = ResultStorageService();
  late Future<List<MLResult>> _resultsFuture;

  @override
  void initState() {
    super.initState();
    _resultsFuture = _storageService.getResults();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('history')),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearHistory,
          ),
        ],
      ),
      body: FutureBuilder<List<MLResult>>(
        future: _resultsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(localizations.translate('no_results')),
            );
          }

          final results = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final result = results[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Icon(
                    result.type == 'text_recognition' ? Icons.text_fields : Icons.face,
                    color: const Color(0xFF6366F1),
                  ),
                  title: Text(result.type == 'text_recognition' ? 'Text Recognition' : 'Selfie Segmentation'),
                  subtitle: Text(result.timestamp.toString().split('.')[0]),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteResult(result.id),
                  ),
                  onTap: () => _showResultDetail(result),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showResultDetail(MLResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(result.type == 'text_recognition' ? 'Text Recognition' : 'Selfie Segmentation'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Timestamp: ${result.timestamp}'),
              const SizedBox(height: 12),
              if (result.result != null)
                Text('Result: ${result.result!}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _deleteResult(String id) async {
    final results = await _storageService.getResults();
    results.removeWhere((r) => r.id == id);
    
    setState(() {
      _resultsFuture = _storageService.getResults();
    });
  }

  void _clearHistory() async {
    final localizations = AppLocalizations.of(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: Text(localizations.translate('confirm_delete')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizations.translate('no')),
          ),
          TextButton(
            onPressed: () async {
              await _storageService.clearResults();
              if (mounted) {
                setState(() {
                  _resultsFuture = _storageService.getResults();
                });
                Navigator.pop(context);
              }
            },
            child: Text(localizations.translate('yes')),
          ),
        ],
      ),
    );
  }
}

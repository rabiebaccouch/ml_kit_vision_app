import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ml_result.dart';

class ResultStorageService {
  static const String _resultsKey = 'ml_results';

  Future<void> saveResult(MLResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final results = await getResults();
      results.add(result);
      
      final encodedResults = results.map((r) => jsonEncode(r.toJson())).toList();
      await prefs.setStringList(_resultsKey, encodedResults);
    } catch (e) {
      throw Exception('Error saving result: $e');
    }
  }

  Future<List<MLResult>> getResults() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedResults = prefs.getStringList(_resultsKey) ?? [];
      
      return encodedResults
          .map((result) => MLResult.fromJson(jsonDecode(result)))
          .toList()
          .reversed
          .toList();
    } catch (e) {
      throw Exception('Error retrieving results: $e');
    }
  }

  Future<void> clearResults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_resultsKey);
  }
}

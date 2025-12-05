import 'package:uuid/uuid.dart';

class MLResult {
  final String id;
  final String type; // 'text_recognition' or 'selfie_segmentation'
  final String? imagePath;
  final String? result;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  MLResult({
    String? id,
    required this.type,
    this.imagePath,
    this.result,
    required this.timestamp,
    this.metadata,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'imagePath': imagePath,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
    };
  }

  factory MLResult.fromJson(Map<String, dynamic> json) {
    return MLResult(
      id: json['id'],
      type: json['type'],
      imagePath: json['imagePath'],
      result: json['result'],
      timestamp: DateTime.parse(json['timestamp']),
      metadata: json['metadata'],
    );
  }
}

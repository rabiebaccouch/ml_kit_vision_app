import 'package:flutter/foundation.dart';

class LoggerHelper {
  static void log(String message, {String? tag, bool isError = false}) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag]' : '[LOG]';
      final errorPrefix = isError ? '[ERROR]' : '';
      debugPrint('$prefix $errorPrefix: $message');
    }
  }
  
  static void error(String message, {String? tag, dynamic error, StackTrace? stackTrace}) {
    log(message, tag: tag ?? 'ERROR', isError: true);
    if (error != null) {
      debugPrint('Error Details: $error');
    }
    if (stackTrace != null) {
      debugPrint('StackTrace: $stackTrace');
    }
  }
  
  static void info(String message, {String? tag}) {
    log(message, tag: tag ?? 'INFO');
  }
  
  static void debug(String message, {String? tag}) {
    if (kDebugMode) {
      log(message, tag: tag ?? 'DEBUG');
    }
  }
}

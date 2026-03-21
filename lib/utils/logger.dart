// Lightweight logging utility that can be swapped with a full logger later.
// Avoids prints in production by guarding with kDebugMode.
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

class Logger {
  static void log(
    String message, {
    LogLevel level = LogLevel.debug,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode && level == LogLevel.debug) return;
    final tag = switch (level) {
      LogLevel.debug => 'DEBUG',
      LogLevel.info => 'INFO',
      LogLevel.warning => 'WARN',
      LogLevel.error => 'ERROR',
    };
    final time = DateTime.now().toIso8601String();
    final buffer = StringBuffer('[$time][$tag] $message');
    if (error != null) buffer.write(' | error: $error');
    if (stackTrace != null) buffer.write(' | stack: $stackTrace');
    // ignore: avoid_print
    print(buffer.toString());
  }
}


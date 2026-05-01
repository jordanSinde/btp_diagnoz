import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

class LoggerService {
  static final LoggerService _instance = LoggerService._internal();
  factory LoggerService() => _instance;
  LoggerService._internal();

  File? _logFile;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final logsDir = Directory('${directory.path}/logs');

      if (!await logsDir.exists()) {
        await logsDir.create(recursive: true);
      }

      final timestamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final logFileName = 'btp_diagnoz_$timestamp.log';
      _logFile = File(path.join(logsDir.path, logFileName));

      _isInitialized = true;

      await log(
        'Logger initialisé avec succès',
        level: LogLevel.info,
        category: 'SYSTEM',
      );
    } catch (e) {
      print('Erreur initialisation logger: $e');
    }
  }

  Future<void> log(
    String message, {
    LogLevel level = LogLevel.info,
    String category = 'APP',
    Object? error,
    StackTrace? stackTrace,
  }) async {
    if (!_isInitialized || _logFile == null) {
      await initialize();
    }

    try {
      final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(DateTime.now());
      final levelStr = level.name.toUpperCase().padRight(8);
      final categoryStr = category.padRight(12);

      final logEntry = StringBuffer();
      logEntry.writeln('[$timestamp] [$levelStr] [$categoryStr] $message');

      if (error != null) {
        logEntry.writeln('  └─ Erreur: $error');
      }

      if (stackTrace != null) {
        logEntry.writeln('  └─ Stack Trace:');
        final stackLines = stackTrace.toString().split('\n').take(10);
        for (final line in stackLines) {
          logEntry.writeln('     $line');
        }
      }

      logEntry.writeln('${'─' * 80}');

      await _logFile?.writeAsString(
        logEntry.toString(),
        mode: FileMode.append,
      );

      // Afficher aussi dans la console en mode debug
      print(logEntry.toString());
    } catch (e) {
      print('Erreur lors de l\'écriture du log: $e');
    }
  }

  Future<void> debug(String message, {String category = 'APP'}) async {
    await log(message, level: LogLevel.debug, category: category);
  }

  Future<void> info(String message, {String category = 'APP'}) async {
    await log(message, level: LogLevel.info, category: category);
  }

  Future<void> warning(String message, {String category = 'APP', Object? error}) async {
    await log(message, level: LogLevel.warning, category: category, error: error);
  }

  Future<void> logError(
    String message, {
    String category = 'APP',
    Object? error,
    StackTrace? stackTrace,
  }) async {
    await log(
      message,
      level: LogLevel.error,
      category: category,
      error: error,
      stackTrace: stackTrace,
    );
  }

  Future<void> critical(
    String message, {
    String category = 'APP',
    Object? error,
    StackTrace? stackTrace,
  }) async {
    await log(
      message,
      level: LogLevel.critical,
      category: category,
      error: error,
      stackTrace: stackTrace,
    );
  }

  Future<String> getLogFilePath() async {
    if (_logFile == null) {
      await initialize();
    }
    return _logFile?.path ?? '';
  }

  Future<String> readLogs() async {
    if (_logFile == null || !await _logFile!.exists()) {
      return 'Aucun log disponible';
    }

    try {
      return await _logFile!.readAsString();
    } catch (e) {
      return 'Erreur de lecture des logs: $e';
    }
  }

  Future<List<File>> getAllLogFiles() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final logsDir = Directory('${directory.path}/logs');

      if (!await logsDir.exists()) {
        return [];
      }

      final files = logsDir
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.log'))
          .toList();

      files.sort((a, b) => b.path.compareTo(a.path));

      return files;
    } catch (e) {
      print('Erreur lors de la récupération des fichiers de log: $e');
      return [];
    }
  }

  Future<void> clearOldLogs({int keepDays = 7}) async {
    try {
      final files = await getAllLogFiles();
      final now = DateTime.now();

      for (final file in files) {
        final stat = await file.stat();
        final age = now.difference(stat.modified).inDays;

        if (age > keepDays) {
          await file.delete();
          await info('Ancien fichier de log supprimé: ${file.path}', category: 'SYSTEM');
        }
      }
    } catch (e) {
      print('Erreur lors du nettoyage des anciens logs: $e');
    }
  }

  Future<void> deleteAllLogs() async {
    try {
      final files = await getAllLogFiles();
      for (final file in files) {
        await file.delete();
      }
      await info('Tous les logs ont été supprimés', category: 'SYSTEM');
    } catch (e) {
      print('Erreur lors de la suppression des logs: $e');
    }
  }
}

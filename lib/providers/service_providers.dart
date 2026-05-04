import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ia_service.dart';
import '../services/location_service.dart';
import '../services/database_service.dart';
import '../services/logger_service.dart';

final loggerServiceProvider = Provider<LoggerService>((ref) {
  final service = LoggerService();
  service.initialize();
  return service;
});

final iaServiceProvider = Provider<IAService>((ref) {
  final logger = ref.watch(loggerServiceProvider);
  final service = IAService(logger: logger);
  ref.onDispose(() => service.dispose());
  return service;
});

final locationServiceProvider = Provider<LocationService>((ref) {
  final logger = ref.watch(loggerServiceProvider);
  return LocationService(logger: logger);
});

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  final service = DatabaseService();
  return service;
});

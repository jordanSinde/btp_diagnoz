import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ia_service.dart';
import '../services/location_service.dart';
import '../services/database_service.dart';

final iaServiceProvider = Provider<IAService>((ref) {
  final service = IAService();
  ref.onDispose(() => service.dispose());
  return service;
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  final service = DatabaseService();
  return service;
});

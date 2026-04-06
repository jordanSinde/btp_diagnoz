import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/diagnostic.dart';
import '../models/pathologie.dart';
import '../services/ia_service.dart';
import '../services/location_service.dart';
import '../services/database_service.dart';
import 'service_providers.dart';

final diagnosticsProvider = StreamProvider<List<Diagnostic>>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return dbService.watchDiagnostics();
});

final currentDiagnosticProvider = StateProvider<Diagnostic?>((ref) => null);

class DiagnosticNotifier extends StateNotifier<AsyncValue<Diagnostic?>> {
  final IAService _iaService;
  final LocationService _locationService;
  final DatabaseService _databaseService;

  DiagnosticNotifier(
    this._iaService,
    this._locationService,
    this._databaseService,
  ) : super(const AsyncValue.data(null));

  Future<Diagnostic> createDiagnostic(String imagePath) async {
    state = const AsyncValue.loading();

    try {
      final savedImagePath = await _saveImagePermanently(imagePath);

      final locationData = await _locationService.getCurrentLocation();

      final result = await _iaService.analyzeImage(savedImagePath);

      final diagnostic = Diagnostic.create(
        dateCreation: DateTime.now(),
        imagePath: savedImagePath,
        typePathologie: result.typePathologie,
        niveauGravite: result.niveauGravite,
        latitude: locationData.latitude,
        longitude: locationData.longitude,
        ville: locationData.ville,
        confiance: result.confiance,
      );

      await _databaseService.saveDiagnostic(diagnostic);

      state = AsyncValue.data(diagnostic);
      return diagnostic;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<String> _saveImagePermanently(String tempImagePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/diagnostics');

    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final fileName = 'diag_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final newPath = path.join(imagesDir.path, fileName);

    final tempFile = File(tempImagePath);
    await tempFile.copy(newPath);

    return newPath;
  }

  Future<void> deleteDiagnostic(int id) async {
    try {
      final diagnostic = await _databaseService.getDiagnostic(id);
      if (diagnostic != null) {
        final file = File(diagnostic.imagePath);
        if (await file.exists()) {
          await file.delete();
        }
      }

      await _databaseService.deleteDiagnostic(id);
    } catch (e) {
      print('Erreur lors de la suppression: $e');
    }
  }
}

final diagnosticNotifierProvider =
    StateNotifierProvider<DiagnosticNotifier, AsyncValue<Diagnostic?>>((ref) {
  final iaService = ref.watch(iaServiceProvider);
  final locationService = ref.watch(locationServiceProvider);
  final databaseService = ref.watch(databaseServiceProvider);

  return DiagnosticNotifier(iaService, locationService, databaseService);
});

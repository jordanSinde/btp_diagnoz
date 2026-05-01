import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/diagnostic.dart';
import '../services/ia_service.dart';
import '../services/location_service.dart';
import '../services/database_service.dart';
import '../services/logger_service.dart';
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
  final LoggerService _logger;

  DiagnosticNotifier(
    this._iaService,
    this._locationService,
    this._databaseService,
    this._logger,
  ) : super(const AsyncValue.data(null));

  Future<Diagnostic> createDiagnostic(String imagePath) async {
    await _logger.info('Création d\'un nouveau diagnostic', category: 'DIAGNOSTIC');
    state = const AsyncValue.loading();

    try {
      await _logger.info('Sauvegarde permanente de l\'image', category: 'DIAGNOSTIC');
      final savedImagePath = await _saveImagePermanently(imagePath);

      await _logger.info('Récupération de la localisation', category: 'DIAGNOSTIC');
      final locationData = await _locationService.getCurrentLocation();

      await _logger.info('Démarrage de l\'analyse IA', category: 'DIAGNOSTIC');
      final result = await _iaService.analyzeImage(savedImagePath);

      await _logger.info('Création de l\'objet diagnostic', category: 'DIAGNOSTIC');
      final diagnostic = Diagnostic.create(
        dateCreation: DateTime.now(),
        imagePath: savedImagePath,
        typePathologie: result.typePathologie,
        niveauGravite: result.niveauGravite,
        latitude: locationData.latitude,
        longitude: locationData.longitude,
        ville: locationData.ville,
        confiance: result.confiance,
        descriptionIA: result.descriptionIA,
      );

      await _logger.info('Sauvegarde du diagnostic dans la base de données', category: 'DIAGNOSTIC');
      await _databaseService.saveDiagnostic(diagnostic);

      await _logger.info('Diagnostic créé avec succès (ID: ${diagnostic.id})', category: 'DIAGNOSTIC');
      state = AsyncValue.data(diagnostic);
      return diagnostic;
    } catch (e, stack) {
      await _logger.critical(
        'Erreur lors de la création du diagnostic',
        category: 'DIAGNOSTIC',
        error: e,
        stackTrace: stack,
      );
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
      await _logger.info('Suppression du diagnostic ID: $id', category: 'DIAGNOSTIC');
      final diagnostic = await _databaseService.getDiagnostic(id);
      if (diagnostic != null) {
        final file = File(diagnostic.imagePath);
        if (await file.exists()) {
          await file.delete();
        }
      }

      await _databaseService.deleteDiagnostic(id);
      await _logger.info('Diagnostic supprimé avec succès', category: 'DIAGNOSTIC');
    } catch (e, stack) {
      await _logger.logError(
        'Erreur lors de la suppression du diagnostic',
        category: 'DIAGNOSTIC',
        error: e,
        stackTrace: stack,
      );
    }
  }
}

final diagnosticNotifierProvider =
    StateNotifierProvider<DiagnosticNotifier, AsyncValue<Diagnostic?>>((ref) {
  final iaService = ref.watch(iaServiceProvider);
  final locationService = ref.watch(locationServiceProvider);
  final databaseService = ref.watch(databaseServiceProvider);
  final logger = ref.watch(loggerServiceProvider);

  return DiagnosticNotifier(iaService, locationService, databaseService, logger);
});

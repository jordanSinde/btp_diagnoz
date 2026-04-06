import 'dart:io';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import '../models/pathologie.dart';

class DiagnosticResult {
  final TypePathologie typePathologie;
  final NiveauGravite niveauGravite;
  final double confiance;

  DiagnosticResult({
    required this.typePathologie,
    required this.niveauGravite,
    required this.confiance,
  });
}

class IAService {
  bool _isModelLoaded = false;
  final Random _random = Random();

  Future<void> initialize() async {
    try {
      await _loadModel();
      _isModelLoaded = true;
    } catch (e) {
      print('Modèle TFLite non disponible, utilisation du mode Mock: $e');
      _isModelLoaded = false;
    }
  }

  Future<void> _loadModel() async {
    try {
      await rootBundle.load('assets/models/pathologie_classifier.tflite');
    } catch (e) {
      throw Exception('Modèle non trouvé dans assets/models/');
    }
  }

  Future<DiagnosticResult> analyzeImage(String imagePath) async {
    await Future.delayed(const Duration(seconds: 2));

    if (_isModelLoaded) {
      return await _analyzeWithTFLite(imagePath);
    } else {
      return _analyzeWithMock(imagePath);
    }
  }

  Future<DiagnosticResult> _analyzeWithTFLite(String imagePath) async {
    final imageFile = File(imagePath);
    final imageBytes = await imageFile.readAsBytes();
    final image = img.decodeImage(imageBytes);

    if (image == null) {
      throw Exception('Impossible de décoder l\'image');
    }

    final resizedImage = img.copyResize(image, width: 224, height: 224);

    throw UnimplementedError(
      'Implémentation TFLite à compléter avec votre modèle entraîné',
    );
  }

  DiagnosticResult _analyzeWithMock(String imagePath) {
    final pathologies = TypePathologie.values;
    final gravites = NiveauGravite.values;

    final typeIndex = _random.nextInt(pathologies.length);
    final graviteIndex = _random.nextInt(gravites.length);
    final confiance = 0.65 + _random.nextDouble() * 0.30;

    return DiagnosticResult(
      typePathologie: pathologies[typeIndex],
      niveauGravite: gravites[graviteIndex],
      confiance: confiance,
    );
  }

  void dispose() {
    _isModelLoaded = false;
  }
}

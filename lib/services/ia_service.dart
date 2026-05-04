import 'dart:io';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/pathologie.dart';
import 'logger_service.dart';

class DiagnosticResult {
  final TypePathologie typePathologie;
  final NiveauGravite niveauGravite;
  final double confiance;
  final String descriptionIA;

  DiagnosticResult({
    required this.typePathologie,
    required this.niveauGravite,
    required this.confiance,
    required this.descriptionIA,
  });
}

class IAService {
  final LoggerService logger;
  GenerativeModel? _model;
  bool _isInitialized = false;

  IAService({required this.logger});

  Future<void> initialize() async {
    try {
      await logger.info(
        'Initialisation du service IA Gemini...',
        category: 'IA_SERVICE',
      );

      final apiKey = dotenv.env['GEMINI_API_KEY'];

      if (apiKey == null || apiKey.isEmpty || apiKey == 'your_api_key_here') {
        throw Exception(
          'Clé API Gemini non configurée. '
          'Veuillez ajouter votre clé dans le fichier .env',
        );
      }

      await logger.info('Clé API Gemini trouvée', category: 'IA_SERVICE');

      _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.4,
          topK: 32,
          topP: 1,
          maxOutputTokens: 2048,
        ),
      );

      _isInitialized = true;
      await logger.info(
        'Service IA initialisé avec succès (modèle: gemini-2.5-flash)',
        category: 'IA_SERVICE',
      );
    } catch (e, stack) {
      _isInitialized = false;
      await logger.critical(
        'Erreur lors de l\'initialisation du service IA',
        category: 'IA_SERVICE',
        error: e,
        stackTrace: stack,
      );
      throw Exception('Erreur d\'initialisation de Gemini: $e');
    }
  }

  Future<DiagnosticResult> analyzeImage(String imagePath) async {
    await logger.info(
      'Début de l\'analyse d\'image: $imagePath',
      category: 'IA_SERVICE',
    );

    if (!_isInitialized || _model == null) {
      await logger.logError(
        'Tentative d\'analyse avant initialisation du service',
        category: 'IA_SERVICE',
      );
      throw Exception(
        'Service IA non initialisé. Appelez initialize() d\'abord.',
      );
    }

    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        await logger.logError(
          'Image non trouvée lors de l\'analyse',
          category: 'IA_SERVICE',
          error: 'Chemin: $imagePath',
        );
        throw Exception('Image non trouvée: $imagePath');
      }

      await logger.info('Lecture de l\'image...', category: 'IA_SERVICE');
      final imageBytes = await imageFile.readAsBytes();
      await logger.info(
        'Image chargée (${imageBytes.length} octets)',
        category: 'IA_SERVICE',
      );

      final prompt = _buildAnalysisPrompt();

      final content = [
        Content.multi([TextPart(prompt), DataPart('image/jpeg', imageBytes)]),
      ];

      await logger.info(
        'Envoi de la requête à Gemini...',
        category: 'IA_SERVICE',
      );
      final response = await _model!.generateContent(content);

      if (response.text == null || response.text!.isEmpty) {
        await logger.logError(
          'Réponse vide reçue de Gemini',
          category: 'IA_SERVICE',
        );
        throw Exception('Réponse vide de Gemini');
      }

      await logger.info('Réponse reçue de Gemini', category: 'IA_SERVICE');
      await logger.debug(
        'Réponse Gemini: ${response.text}',
        category: 'IA_SERVICE',
      );

      final result = _parseGeminiResponse(response.text!);

      await logger.info(
        'Analyse terminée avec succès - Type: ${result.typePathologie.displayName}, Gravité: ${result.niveauGravite.displayName}, Confiance: ${result.confiance}',
        category: 'IA_SERVICE',
      );

      return result;
    } catch (e, stack) {
      await logger.critical(
        'Erreur lors de l\'analyse de l\'image',
        category: 'IA_SERVICE',
        error: e,
        stackTrace: stack,
      );
      throw Exception('Erreur lors de l\'analyse de l\'image: $e');
    }
  }

  String _buildAnalysisPrompt() {
    return '''
Vous êtes un expert en pathologies du bâtiment (BTP). Analysez cette image et identifiez la pathologie présente.

**IMPORTANT - Vérifications préalables :**
1. L'image montre-t-elle un mur, un plafond, ou une surface de construction ? Si NON, répondez avec typePathologie: "imageNonPertinente"
2. Si c'est bien une surface de construction, présente-t-elle des pathologies visibles ? Si NON (surface saine), répondez avec typePathologie: "aucune"

**Types de pathologies possibles :**
0. aucune - Aucune pathologie détectée, surface en bon état
1. fissureStructurelle - Fissures dans les éléments porteurs du bâtiment
2. humiditeAscensionnelle - Remontée d'eau depuis le sol par capillarité
3. corrosion - Oxydation des armatures métalliques
4. effritement - Désagrégation progressive du matériau
5. decollement - Séparation des couches de revêtement
6. imageNonPertinente - L'image ne montre pas une surface de construction (photo de personne, objet, nature, etc.)

**Niveaux de gravité :**
- faible : Problème mineur, surveillance recommandée (ou aucune pathologie)
- moyen : Nécessite une intervention à moyen terme
- eleve : Intervention urgente recommandée
- critique : Danger immédiat, intervention immédiate requise

**Instructions :**
1. Vérifiez d'abord si l'image est pertinente (montre une surface de construction)
2. Si pertinente, vérifiez si une pathologie est visible
3. Si pathologie détectée, identifiez son type parmi les 5 types de pathologies (1-5)
4. Évaluez le niveau de gravité en fonction de l'étendue et de la criticité
5. Estimez votre niveau de confiance (0.0 à 1.0)
6. Fournissez une description TRÈS DÉTAILLÉE incluant:
   - Les caractéristiques visuelles observées (couleur, texture, forme, taille)
   - L'étendue et la localisation précise du problème sur la surface
   - Les signes secondaires ou symptômes associés
   - Les causes probables basées sur les observations
   - L'impact potentiel sur la structure
   - Les risques associés si non traité
   - Des recommandations spécifiques pour le traitement

**Format de réponse STRICT (JSON) :**
{
  "typePathologie": "aucune|fissureStructurelle|humiditeAscensionnelle|corrosion|effritement|decollement|imageNonPertinente",
  "niveauGravite": "faible|moyen|eleve|critique",
  "confiance": 0.85,
  "description": "Description TRÈS DÉTAILLÉE et TECHNIQUE de ce que vous observez. Pour chaque pathologie, incluez: les caractéristiques visuelles, l'étendue, les causes probables, l'impact potentiel, les risques si non traité, et les recommandations. Minimum 5-6 phrases complètes et détaillées. Si imageNonPertinente, expliquez ce que montre l'image. Si aucune pathologie, décrivez en détail l'état général de la surface et confirmez qu'elle est saine."
}

IMPORTANT: Répondez UNIQUEMENT avec le JSON, sans texte supplémentaire avant ou après.
''';
  }

  DiagnosticResult _parseGeminiResponse(String responseText) {
    try {
      String jsonText = responseText.trim();

      if (jsonText.startsWith('```json')) {
        jsonText = jsonText.substring(7);
      } else if (jsonText.startsWith('```')) {
        jsonText = jsonText.substring(3);
      }

      if (jsonText.endsWith('```')) {
        jsonText = jsonText.substring(0, jsonText.length - 3);
      }

      jsonText = jsonText.trim();

      final Map<String, dynamic> json = jsonDecode(jsonText);

      final typePathologieStr = json['typePathologie'] as String?;
      final niveauGraviteStr = json['niveauGravite'] as String?;
      final confiance = (json['confiance'] as num?)?.toDouble();
      final description = json['description'] as String?;

      if (typePathologieStr == null ||
          niveauGraviteStr == null ||
          confiance == null ||
          description == null) {
        throw Exception('Champs manquants dans la réponse JSON');
      }

      final typePathologie = _parseTypePathologie(typePathologieStr);
      final niveauGravite = _parseNiveauGravite(niveauGraviteStr);

      return DiagnosticResult(
        typePathologie: typePathologie,
        niveauGravite: niveauGravite,
        confiance: confiance.clamp(0.0, 1.0),
        descriptionIA: description,
      );
    } catch (e) {
      throw Exception(
        'Erreur de parsing de la réponse Gemini: $e\nRéponse: $responseText',
      );
    }
  }

  TypePathologie _parseTypePathologie(String value) {
    final normalized = value
        .toLowerCase()
        .replaceAll(' ', '')
        .replaceAll('_', '');

    switch (normalized) {
      case 'aucune':
      case 'aucunepathologie':
        return TypePathologie.aucune;
      case 'fissurestructurelle':
        return TypePathologie.fissureStructurelle;
      case 'humiditeascensionnelle':
        return TypePathologie.humiditeAscensionnelle;
      case 'corrosion':
        return TypePathologie.corrosion;
      case 'effritement':
        return TypePathologie.effritement;
      case 'decollement':
        return TypePathologie.decollement;
      case 'imagenonpertinente':
        throw Exception(
          'IMAGE_NON_PERTINENTE: L\'image ne montre pas une surface de construction. Veuillez prendre une photo d\'un mur, plafond ou surface de bâtiment.',
        );
      default:
        throw Exception('Type de pathologie non reconnu: $value');
    }
  }

  NiveauGravite _parseNiveauGravite(String value) {
    switch (value.toLowerCase()) {
      case 'faible':
        return NiveauGravite.faible;
      case 'moyen':
        return NiveauGravite.moyen;
      case 'eleve':
      case 'élevé':
        return NiveauGravite.eleve;
      case 'critique':
        return NiveauGravite.critique;
      default:
        throw Exception('Niveau de gravité non reconnu: $value');
    }
  }

  void dispose() {
    _isInitialized = false;
    _model = null;
  }
}

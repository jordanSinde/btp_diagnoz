# BTP Diagnoz - Application de Diagnostic de Pathologies BTP

## Description

Application mobile Flutter pour le diagnostic automatique de pathologies de bâtiments, adaptée au contexte camerounais.

### Fonctionnalités

- 📸 **Capture photo** : Prenez des photos de pathologies de bâtiment
- 🤖 **Analyse IA** : Détection automatique du type de pathologie et niveau de gravité
- 🗺️ **Géolocalisation** : Enregistrement automatique de la localisation (villes camerounaises)
- 🛠️ **Solutions contextualisées** : Recommandations avec matériaux disponibles au Cameroun
- 📄 **Rapports partageables** : Génération de rapports textuels détaillés
- 💾 **Historique** : Sauvegarde locale de tous les diagnostics

### Pathologies détectées

1. **Fissures structurelles**
2. **Humidité ascensionnelle**
3. **Corrosion**
4. **Effritement**
5. **Décollement**

## Architecture

### Stack technique
- **Framework** : Flutter 3.10+
- **Gestion d'état** : Riverpod 2.5
- **Base de données** : Isar 3.1
- **IA** : TensorFlow Lite
- **UI** : Material Design 3 avec thème industriel

### Structure du projet

```
lib/
├── config/
│   └── theme.dart              # Configuration du thème
├── models/
│   ├── diagnostic.dart         # Modèle de diagnostic (Isar)
│   ├── pathologie.dart         # Enums des pathologies
│   └── solution.dart           # Modèle des solutions
├── providers/
│   ├── service_providers.dart  # Providers des services
│   └── diagnostic_provider.dart # Provider de gestion des diagnostics
├── services/
│   ├── ia_service.dart         # Service d'analyse IA (avec mock)
│   ├── location_service.dart   # Service de géolocalisation
│   └── database_service.dart   # Service de base de données Isar
├── views/
│   ├── home_screen.dart        # Écran d'accueil (liste)
│   ├── capture_screen.dart     # Écran de capture photo
│   ├── analysis_screen.dart    # Écran d'analyse avec progression
│   ├── solutions_screen.dart   # Écran des solutions
│   ├── report_screen.dart      # Écran de rapport
│   └── diagnostic_detail_screen.dart # Détails d'un diagnostic
└── main.dart                   # Point d'entrée
```

## Installation

### Prérequis
- Flutter SDK 3.10 ou supérieur
- Dart SDK 3.10 ou supérieur

### Étapes

1. **Cloner le projet**
```bash
cd btp_diagnoz
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Générer les fichiers de code**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Configuration des permissions**

#### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

#### iOS (`ios/Runner/Info.plist`)
```xml
<key>NSCameraUsageDescription</key>
<string>Cette application nécessite l'accès à la caméra pour photographier les pathologies</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Cette application utilise votre localisation pour enregistrer le lieu du diagnostic</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Cette application nécessite l'accès à la galerie photo</string>
```

5. **Lancer l'application**
```bash
flutter run
```

## Utilisation

### Mode Mock (Sans modèle IA)

Par défaut, l'application fonctionne en **mode simulation** qui génère des résultats aléatoires. Cela permet de tester l'interface sans avoir besoin d'un modèle IA entraîné.

### Mode Production (Avec modèle IA)

Pour activer l'analyse IA réelle :

1. Entraînez votre modèle TensorFlow Lite
2. Placez le fichier `pathologie_classifier.tflite` dans `assets/models/`
3. L'application détectera automatiquement le modèle et l'utilisera

### Workflow utilisateur

1. **Accueil** : Consultez l'historique des diagnostics
2. **Scanner** : Appuyez sur le bouton "+" pour démarrer
3. **Capture** : Prenez une photo ou sélectionnez depuis la galerie
4. **Analyse** : Attendez l'analyse automatique (2-3 secondes)
5. **Résultats** : Consultez le diagnostic et les solutions recommandées
6. **Rapport** : Générez et partagez un rapport détaillé

## Spécificités Cameroun

### Villes détectées
- Douala
- Yaoundé
- Garoua
- Bafoussam
- Bamenda
- Maroua
- Ngaoundéré
- Bertoua
- Kribi
- Limbé

### Matériaux recommandés
- **Ciments** : Dangote CPJ 42.5, Cimaf CPJ 32.5
- **Granulats** : Latérite, Sable de Sanaga, Gravier de Nkol-Eton
- **Autres** : Bois locaux, produits Fokou Materials (Douala)

### Techniques adaptées
- Drainage en climat tropical
- Protection contre l'humidité forte
- Résistance aux températures élevées

## Build de production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle (Google Play)
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Tests

```bash
# Tests unitaires
flutter test

# Tests d'intégration
flutter test integration_test/
```

## Améliorations futures

- [ ] Export PDF des rapports
- [ ] Carte interactive des diagnostics
- [ ] Synchronisation cloud
- [ ] Mode hors ligne complet
- [ ] Détection multi-pathologies
- [ ] Estimation automatique des coûts selon la région
- [ ] Module de suivi des travaux de réparation

## Contribuer

Les contributions sont les bienvenues ! N'hésitez pas à :
- Signaler des bugs
- Proposer de nouvelles fonctionnalités
- Améliorer la documentation
- Ajouter de nouvelles solutions adaptées au contexte local

## Licence

Ce projet est développé pour un usage professionnel dans le secteur BTP au Cameroun.

## Contact

Pour toute question ou suggestion concernant l'application, contactez l'équipe de développement.

---

**Version** : 1.0.0
**Dernière mise à jour** : 2026
**Cible** : Cameroun - Secteur BTP

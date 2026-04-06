# Guide de Démarrage BTP Diagnoz

## 🎉 Installation réussie !

Votre application MVP BTP Diagnoz est prête à être testée. Toute l'architecture Clean avec Riverpod est en place.

## 📋 Prochaines Étapes

### 1. Tester l'application (Mode Mock)

L'application fonctionne actuellement en **mode simulation** sans modèle IA. Vous pouvez la tester immédiatement :

```bash
flutter run
```

**Fonctionnalités testables :**
- ✅ Écran d'accueil avec liste vide
- ✅ Capture photo (caméra ou galerie)
- ✅ Analyse avec animation de progression
- ✅ Résultats avec diagnostic simulé
- ✅ Solutions contextualisées Cameroun
- ✅ Génération et partage de rapport
- ✅ Sauvegarde locale avec Isar
- ✅ Géolocalisation automatique

### 2. Vérifier les fichiers générés

Après `build_runner`, vous devriez avoir :
- `lib/models/diagnostic.g.dart` - Code généré pour Isar
- Les fichiers de génération Riverpod si nécessaire

### 3. Configurer les permissions iOS (si besoin)

Éditez `ios/Runner/Info.plist` et ajoutez :

```xml
<key>NSCameraUsageDescription</key>
<string>Cette application nécessite l'accès à la caméra pour photographier les pathologies</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Cette application nécessite l'accès à la galerie pour sélectionner des images</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Cette application utilise votre localisation pour enregistrer le lieu du diagnostic</string>
```

### 4. Tester sur un appareil physique

Pour tester la caméra et la géolocalisation, utilisez un appareil physique :

```bash
# Android
flutter run -d <device-id>

# iOS
flutter run -d <device-id>
```

## 🤖 Activer l'IA réelle

### Option A : Entraîner votre propre modèle

1. **Collectez un dataset** d'images de pathologies BTP
2. **Entraînez un modèle** avec TensorFlow/Keras
3. **Convertissez en TFLite** :
   ```python
   converter = tf.lite.TFLiteConverter.from_keras_model(model)
   tflite_model = converter.convert()
   with open('pathologie_classifier.tflite', 'wb') as f:
       f.write(tflite_model)
   ```
4. **Placez le fichier** dans `assets/models/pathologie_classifier.tflite`

### Option B : Utiliser un modèle pré-entraîné

Si vous avez déjà un modèle, placez-le simplement dans `assets/models/` avec le nom exact `pathologie_classifier.tflite`.

### Modification du service IA

Le fichier `lib/services/ia_service.dart` contient une méthode `_analyzeWithTFLite()` à compléter avec votre logique d'inférence spécifique.

## 🏗️ Structure du Projet

```
lib/
├── config/theme.dart           ✅ Thème industriel
├── models/
│   ├── diagnostic.dart         ✅ Modèle Isar
│   ├── diagnostic.g.dart       ✅ Généré
│   ├── pathologie.dart         ✅ Enums
│   └── solution.dart           ✅ Base de solutions
├── providers/
│   ├── service_providers.dart  ✅ Providers de services
│   └── diagnostic_provider.dart ✅ State management
├── services/
│   ├── ia_service.dart         ✅ IA avec mock
│   ├── location_service.dart   ✅ Géolocalisation
│   └── database_service.dart   ✅ Isar DB
├── views/
│   ├── home_screen.dart        ✅ Liste diagnostics
│   ├── capture_screen.dart     ✅ Capture photo
│   ├── analysis_screen.dart    ✅ Analyse IA
│   ├── solutions_screen.dart   ✅ Solutions Cameroun
│   ├── report_screen.dart      ✅ Rapport
│   └── diagnostic_detail_screen.dart ✅ Détails
└── main.dart                   ✅ Entry point
```

## 🐛 Debugging

### Erreur : "No material widget found"
Assurez-vous que votre app est wrappée dans `MaterialApp` (déjà fait).

### Erreur : "MissingPluginException"
Exécutez :
```bash
flutter clean
flutter pub get
flutter run
```

### Erreur de permissions
Vérifiez que les permissions sont bien ajoutées dans :
- `android/app/src/main/AndroidManifest.xml` ✅
- `ios/Runner/Info.plist` (à faire manuellement)

### Base de données ne s'initialise pas
Vérifiez les logs avec :
```bash
flutter run --verbose
```

## 🎨 Personnalisation

### Changer les couleurs du thème
Éditez `lib/config/theme.dart` :
```dart
const primaryColor = Color(0xFF2C3E50); // Votre couleur
```

### Ajouter de nouvelles pathologies
1. Ajoutez un enum dans `lib/models/pathologie.dart`
2. Ajoutez les solutions dans `lib/models/solution.dart`

### Modifier les matériaux recommandés
Éditez directement la base de données de solutions dans `lib/models/solution.dart`.

## 📊 Base de données Isar

Pour visualiser la base de données en développement :

1. Lancez l'app en mode debug
2. Ouvrez Isar Inspector :
```bash
flutter pub run isar:inspect
```

## 🚀 Build Production

### Android APK
```bash
flutter build apk --release
```
Le fichier sera dans `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (Play Store)
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```
Ouvrez ensuite Xcode pour archiver et distribuer.

## 📝 TODOs Techniques

- [ ] Ajouter des tests unitaires pour les services
- [ ] Ajouter des tests de widgets
- [ ] Optimiser le chargement des images
- [ ] Ajouter un système de cache pour les photos
- [ ] Implémenter la compression d'images avant sauvegarde
- [ ] Ajouter une animation de chargement plus fluide
- [ ] Gérer les erreurs réseau de géolocalisation
- [ ] Ajouter des logs structurés (ex: logger package)

## 🔧 Maintenance

### Mettre à jour les dépendances
```bash
flutter pub upgrade
flutter pub run build_runner build --delete-conflicting-outputs
```

### Nettoyer le projet
```bash
flutter clean
flutter pub get
```

## 📞 Support

En cas de problème, vérifiez :
1. Version de Flutter : `flutter doctor -v`
2. Logs de l'application : `flutter logs`
3. État des services : Vérifiez l'initialisation dans la console

## 🎯 Objectifs MVP atteints

✅ **Architecture Clean** : Séparation models/views/providers/services
✅ **State Management** : Riverpod 3.0
✅ **Base de données** : Isar avec persistence locale
✅ **IA Mock** : Simulation fonctionnelle pour tests UI
✅ **Géolocalisation** : Détection automatique ville camerounaise
✅ **Solutions contextualisées** : Matériaux et techniques Cameroun
✅ **UI Professionnelle** : Thème industriel sobre
✅ **Rapports partageables** : Export texte avec détails complets

---

**Prêt à tester !** Lancez `flutter run` et commencez à diagnostiquer ! 🏗️🔍

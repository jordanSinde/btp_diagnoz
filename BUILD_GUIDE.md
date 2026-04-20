# Guide de Build - BTP Diagnoz

Ce document explique comment configurer et builder le projet BTP Diagnoz sur Android.

## 🚀 Démarrage rapide

### Configuration initiale
```bash
make setup
```

### Build de l'APK
```bash
make build-apk
```

---

## 📋 Prérequis

- Flutter SDK 3.10.4+
- Android SDK avec NDK version 27.0.12077973 (installé)
- Java JDK 17+

---

## 🛠️ Commandes Makefile

Le projet utilise un Makefile pour simplifier les opérations courantes :

| Commande | Description |
|----------|-------------|
| `make help` | Affiche la liste des commandes disponibles |
| `make get` | Installe les dépendances et applique les corrections |
| `make build-apk` | Build l'APK Android |
| `make build-appbundle` | Build l'App Bundle pour le Play Store |
| `make clean` | Nettoie les fichiers de build |
| `make fix-isar` | Applique les corrections pour isar_flutter_libs |
| `make run` | Lance l'app en mode debug |
| `make run-release` | Lance l'app en mode release |
| `make setup` | Configuration initiale complète |

---

## 🔧 Scripts personnalisés

Le dossier [scripts/](scripts/) contient des utilitaires pour automatiser les corrections :

### 1. **fix_isar.sh**
Corrige automatiquement le package `isar_flutter_libs` qui a des problèmes de compatibilité avec AGP 8.x.

**Problèmes résolus :**
- Ajoute le namespace manquant
- Met à jour compileSdkVersion de 30 à 34

### 2. **pub_get.sh**
Wrapper pour `flutter pub get` qui applique automatiquement les corrections.

### 3. **build_apk.sh**
Build l'APK avec la configuration NDK correcte pour TensorFlow Lite.

📖 Voir [scripts/README.md](scripts/README.md) pour plus de détails.

---

## ⚠️ Problèmes connus et solutions

### 1. Erreur "Namespace not specified" (isar_flutter_libs)

**Symptôme :**
```
Could not create an instance of type com.android.build.api.variant.impl.LibraryVariantBuilderImpl.
Namespace not specified.
```

**Solution :**
```bash
make fix-isar
```

---

### 2. Erreur "Android NDK Clang could not be found"

**Symptôme :**
```
Target dart_build failed: Error: Android NDK Clang could not be found.
```

**Solution :**
Le script `build_apk.sh` définit automatiquement la variable `ANDROID_NDK_HOME`.
Utilisez toujours `make build-apk` au lieu de `flutter build apk` directement.

**Cause :** TensorFlow Lite nécessite le NDK pour compiler du code natif.

---

### 3. Erreur "Manifest merger failed" (permissions)

**Symptôme :**
```
Attribute uses-permission#android.permission.WRITE_EXTERNAL_STORAGE@maxSdkVersion value=(32)
is also present at [:camera_android_camerax] AndroidManifest.xml
```

**Solution :**
Déjà corrigé dans [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml) avec `tools:replace="android:maxSdkVersion"`.

---

### 4. Erreur R8/ProGuard avec TensorFlow Lite

**Symptôme :**
```
Missing class org.tensorflow.lite.gpu.GpuDelegateFactory$Options
```

**Solution :**
Déjà corrigé dans [android/app/proguard-rules.pro](android/app/proguard-rules.pro) avec les règles ProGuard pour TensorFlow Lite.

---

## 📦 Dépendances principales

| Package | Version | Usage |
|---------|---------|-------|
| `isar` | 3.1.0+1 | Base de données locale NoSQL |
| `isar_flutter_libs` | 3.1.0+1 | Bibliothèques natives Isar |
| `tflite_flutter` | 0.11.0 | TensorFlow Lite pour ML |
| `flutter_riverpod` | 2.5.1 | State management |
| `camera` | 0.11.0+2 | Capture de photos |
| `geolocator` | 11.0.0 | Géolocalisation |

---

## 🔄 Workflow de développement

### Après chaque `git pull` ou changement de branche
```bash
make get
```

### Pour tester sur un appareil
```bash
make run
```

### Pour builder l'APK de production
```bash
make build-apk
```

### Avant de publier sur le Play Store
```bash
make build-appbundle
```

---

## 📱 Fichiers de configuration modifiés

Les fichiers suivants ont été modifiés pour résoudre les problèmes de build :

1. **[android/gradle.properties](android/gradle.properties)**
   - Ajout de `ANDROID_NDK_HOME`

2. **[android/app/build.gradle.kts](android/app/build.gradle.kts)**
   - Spécification de `ndkVersion`
   - Configuration ProGuard

3. **[android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml)**
   - Ajout de `xmlns:tools`
   - Résolution des conflits de permissions

4. **[android/app/proguard-rules.pro](android/app/proguard-rules.pro)** *(nouveau)*
   - Règles ProGuard pour TensorFlow Lite

5. **[pubspec.yaml](pubspec.yaml)**
   - Mise à jour de `tflite_flutter` vers 0.11.0

---

## 🐛 Dépannage

### Le build échoue après `flutter pub get`
```bash
make fix-isar
make build-apk
```

### Erreur de mémoire Gradle
Le fichier [gradle.properties](android/gradle.properties) alloue déjà 8GB de RAM à Gradle.
Si le problème persiste, fermez d'autres applications.

### L'APK est trop volumineux (78MB)
C'est normal pour une app incluant :
- TensorFlow Lite
- Base de données Isar
- Support multi-architecture

Pour réduire la taille, utilisez :
```bash
./scripts/build_apk.sh --split-per-abi
```

---

## 📞 Support

Pour des questions ou problèmes :
1. Vérifiez les [problèmes connus](#️-problèmes-connus-et-solutions)
2. Consultez [scripts/README.md](scripts/README.md)
3. Exécutez `make clean && make setup` pour réinitialiser

---

**Dernière mise à jour :** 2026-04-11

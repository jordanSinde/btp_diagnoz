# Changelog - Corrections de Build

## 2026-04-11 - Résolution complète des problèmes de build Android

### 🐛 Problèmes résolus

#### 1. isar_flutter_libs - Namespace manquant
**Erreur :**
```
Could not create an instance of type com.android.build.api.variant.impl.LibraryVariantBuilderImpl.
Namespace not specified in build.gradle
```

**Solution :**
- Modification de `/Users/mac/.pub-cache/hosted/pub.dev/isar_flutter_libs-3.1.0+1/android/build.gradle`
- Ajout de `namespace 'dev.isar.isar_flutter_libs'`
- Script automatique créé : `scripts/fix_isar.sh`

---

#### 2. Android NDK Clang non trouvé
**Erreur :**
```
Target dart_build failed: Error: Android NDK Clang could not be found.
```

**Solution :**
- Ajout de `ANDROID_NDK_HOME=/Users/mac/Library/Android/sdk/ndk/27.0.12077973` dans `android/gradle.properties`
- Spécification de `ndkVersion = "28.2.13676358"` dans `android/app/build.gradle.kts`
- Script de build créé : `scripts/build_apk.sh`

**Cause :** TensorFlow Lite nécessite le NDK pour compiler du code natif C/C++.

---

#### 3. Conflit de permissions AndroidManifest
**Erreur :**
```
Manifest merger failed: Attribute uses-permission#android.permission.WRITE_EXTERNAL_STORAGE@maxSdkVersion
value=(32) conflicts with [:camera_android_camerax] value=(28)
```

**Solution :**
- Ajout de `xmlns:tools="http://schemas.android.com/tools"` dans le manifest
- Ajout de `tools:replace="android:maxSdkVersion"` aux permissions concernées
- Fichier modifié : `android/app/src/main/AndroidManifest.xml`

---

#### 4. Erreur R8/ProGuard avec TensorFlow Lite
**Erreur :**
```
Missing class org.tensorflow.lite.gpu.GpuDelegateFactory$Options
R8: Compilation failed to complete
```

**Solution :**
- Création de `android/app/proguard-rules.pro` avec règles pour TensorFlow Lite
- Configuration ProGuard dans `android/app/build.gradle.kts`

---

#### 5. isar_flutter_libs - Ressource Android manquante
**Erreur :**
```
Android resource linking failed
ERROR: resource android:attr/lStar not found.
```

**Solution :**
- Mise à jour de `compileSdkVersion` de 30 à 34 dans le build.gradle d'isar_flutter_libs
- Inclus dans le script `scripts/fix_isar.sh`

---

#### 6. tflite_flutter obsolète
**Action :**
- Mise à jour de `tflite_flutter` de 0.10.4 à 0.11.0 dans `pubspec.yaml`

---

### 📁 Fichiers créés

1. **scripts/fix_isar.sh** - Correction automatique d'isar_flutter_libs
2. **scripts/pub_get.sh** - Wrapper pour flutter pub get
3. **scripts/build_apk.sh** - Build APK avec configuration NDK
4. **scripts/README.md** - Documentation des scripts
5. **Makefile** - Commandes simplifiées pour le projet
6. **BUILD_GUIDE.md** - Guide complet de build
7. **CHANGELOG_BUILD.md** - Ce fichier
8. **android/app/proguard-rules.pro** - Règles ProGuard pour TensorFlow Lite

---

### 📝 Fichiers modifiés

1. **pubspec.yaml**
   - `tflite_flutter: ^0.11.0` (était 0.10.4)

2. **android/gradle.properties**
   - Ajout de `ANDROID_NDK_HOME=/Users/mac/Library/Android/sdk/ndk/27.0.12077973`

3. **android/app/build.gradle.kts**
   - Spécification de `ndkVersion = "28.2.13676358"`
   - Configuration ProGuard avec `isMinifyEnabled = true`

4. **android/app/src/main/AndroidManifest.xml**
   - Ajout de `xmlns:tools="http://schemas.android.com/tools"`
   - Ajout de `tools:replace="android:maxSdkVersion"` aux permissions

5. **README.md**
   - Section d'installation mise à jour
   - Section de build mise à jour
   - Référence au BUILD_GUIDE.md

6. **/Users/mac/.pub-cache/hosted/pub.dev/isar_flutter_libs-3.1.0+1/android/build.gradle**
   - Ajout de `namespace 'dev.isar.isar_flutter_libs'`
   - Mise à jour de `compileSdkVersion` à 34
   - ⚠️ **Note :** Modification temporaire, à refaire après `flutter pub get`

---

### 🎯 Résultat

✅ **Build APK réussi !**
- Taille de l'APK : 78.1 MB
- Emplacement : `build/app/outputs/flutter-apk/app-release.apk`
- Temps de build : ~4-5 secondes (après premier build)

---

### 🔄 Workflow recommandé

**Pour les nouveaux développeurs :**
```bash
git clone <repo>
cd btp_diagnoz
make setup
make build-apk
```

**Après chaque `git pull` :**
```bash
make get
```

**Pour builder :**
```bash
make build-apk
```

---

### ⚠️ Points d'attention

1. **Ne jamais utiliser `flutter pub get` directement**
   - Toujours utiliser `make get` ou `./scripts/pub_get.sh`

2. **Ne jamais utiliser `flutter build apk` directement**
   - Toujours utiliser `make build-apk` ou `./scripts/build_apk.sh`

3. **Modifications dans .pub-cache**
   - Les modifications d'isar_flutter_libs sont temporaires
   - Le script `fix_isar.sh` les réapplique automatiquement

---

### 🔮 Améliorations futures possibles

- [ ] Migrer vers une version plus récente d'Isar (si disponible)
- [ ] Considérer une alternative à Isar (Hive, Drift, ObjectBox)
- [ ] Créer un fork d'isar_flutter_libs avec les corrections
- [ ] Automatiser davantage avec des Git hooks

---

### 📚 Documentation

- [BUILD_GUIDE.md](BUILD_GUIDE.md) - Guide complet de build
- [scripts/README.md](scripts/README.md) - Documentation des scripts utilitaires
- [README.md](README.md) - Documentation principale du projet

---

**Créé par :** Claude Code
**Date :** 2026-04-11
**Version Flutter :** 3.38.5
**Version Dart :** 3.10.4

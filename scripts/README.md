# Scripts de build pour BTP Diagnoz

Ce dossier contient des scripts utilitaires pour automatiser les corrections nécessaires au build du projet.

## Scripts disponibles

### 🔧 fix_isar.sh
Corrige automatiquement le package `isar_flutter_libs` en ajoutant le namespace manquant et en mettant à jour `compileSdkVersion`.

**Utilisation :**
```bash
./scripts/fix_isar.sh
```

**Ce qu'il fait :**
- Ajoute `namespace 'dev.isar.isar_flutter_libs'` dans le build.gradle d'Isar
- Met à jour `compileSdkVersion` de 30 à 34

---

### 📦 pub_get.sh
Wrapper pour `flutter pub get` qui applique automatiquement les corrections après l'installation des dépendances.

**Utilisation :**
```bash
./scripts/pub_get.sh
```

**Au lieu de :**
```bash
flutter pub get
# puis manuellement corriger isar_flutter_libs
```

---

### 🚀 build_apk.sh
Build l'APK Android avec la configuration NDK correcte.

**Utilisation :**
```bash
./scripts/build_apk.sh
```

**Options supplémentaires :**
```bash
# Build APK debug
./scripts/build_apk.sh --debug

# Build APK avec split per ABI
./scripts/build_apk.sh --split-per-abi
```

**Ce qu'il fait :**
- Définit automatiquement `ANDROID_NDK_HOME`
- Exécute `flutter build apk`
- Affiche l'emplacement de l'APK généré

---

## Workflow recommandé

### 1. Après avoir cloné le projet ou après un `flutter clean`
```bash
./scripts/pub_get.sh
```

### 2. Pour builder l'APK
```bash
./scripts/build_apk.sh
```

---

## Problèmes résolus

Ces scripts résolvent automatiquement les problèmes suivants :

1. **isar_flutter_libs - Namespace manquant** : Erreur AGP 8.x
2. **isar_flutter_libs - compileSdkVersion obsolète** : Erreur avec l'attribut `lStar`
3. **Android NDK Clang** : Variable d'environnement NDK pour TensorFlow Lite

---

## Notes importantes

- Ces scripts doivent être exécutés depuis la racine du projet
- Le script `fix_isar.sh` est idempotent (peut être exécuté plusieurs fois sans problème)
- La variable `ANDROID_NDK_HOME` dans [gradle.properties](../android/gradle.properties) est également définie mais le script la redéfinit pour plus de sûreté

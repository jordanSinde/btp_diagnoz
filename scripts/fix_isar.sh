#!/bin/bash

# Script pour corriger automatiquement isar_flutter_libs après flutter pub get
# Ce script ajoute le namespace manquant et met à jour compileSdkVersion

ISAR_BUILD_GRADLE="$HOME/.pub-cache/hosted/pub.dev/isar_flutter_libs-3.1.0+1/android/build.gradle"

if [ ! -f "$ISAR_BUILD_GRADLE" ]; then
    echo "❌ Fichier isar_flutter_libs build.gradle non trouvé à: $ISAR_BUILD_GRADLE"
    exit 1
fi

echo "🔧 Correction du package isar_flutter_libs..."

# Vérifier si le namespace est déjà présent
if grep -q "namespace 'dev.isar.isar_flutter_libs'" "$ISAR_BUILD_GRADLE"; then
    echo "✅ Le namespace est déjà présent"
else
    echo "📝 Ajout du namespace..."
    # Ajouter le namespace après "android {"
    sed -i '' '/^android {$/a\
    namespace '\''dev.isar.isar_flutter_libs'\''
' "$ISAR_BUILD_GRADLE"
fi

# Mettre à jour compileSdkVersion de 30 à 34
if grep -q "compileSdkVersion 34" "$ISAR_BUILD_GRADLE"; then
    echo "✅ compileSdkVersion est déjà à 34"
else
    echo "📝 Mise à jour de compileSdkVersion vers 34..."
    sed -i '' 's/compileSdkVersion 30/compileSdkVersion 34/g' "$ISAR_BUILD_GRADLE"
fi

echo "✅ Correction terminée avec succès!"

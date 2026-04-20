#!/bin/bash

# Script pour build l'APK avec la configuration NDK correcte

echo "🚀 Build de l'APK Android..."
echo ""

# Définir la variable d'environnement NDK
export ANDROID_NDK_HOME=/Users/mac/Library/Android/sdk/ndk/27.0.12077973

# Exécuter le build
flutter build apk "$@"

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ APK construit avec succès!"
    echo "📍 Emplacement: build/app/outputs/flutter-apk/app-release.apk"
else
    echo ""
    echo "❌ Le build a échoué"
    exit 1
fi

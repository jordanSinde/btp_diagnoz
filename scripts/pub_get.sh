#!/bin/bash

# Wrapper pour flutter pub get qui applique automatiquement les corrections

echo "📦 Exécution de flutter pub get..."
flutter pub get

if [ $? -eq 0 ]; then
    echo ""
    echo "🔧 Application des corrections pour isar_flutter_libs..."
    ./scripts/fix_isar.sh
else
    echo "❌ flutter pub get a échoué"
    exit 1
fi

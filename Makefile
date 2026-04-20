.PHONY: help get build-apk build-appbundle clean fix-isar run

# Couleurs pour les messages
GREEN  := \033[0;32m
YELLOW := \033[0;33m
NC     := \033[0m

help: ## Affiche cette aide
	@echo "$(GREEN)Commandes disponibles pour BTP Diagnoz:$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}'
	@echo ""

get: ## Installe les dépendances et applique les corrections
	@./scripts/pub_get.sh

build-apk: ## Build l'APK Android
	@./scripts/build_apk.sh

build-appbundle: ## Build l'App Bundle Android (pour Play Store)
	@echo "🚀 Build de l'App Bundle Android..."
	@export ANDROID_NDK_HOME=/Users/mac/Library/Android/sdk/ndk/27.0.12077973 && flutter build appbundle
	@echo "✅ App Bundle construit avec succès!"
	@echo "📍 Emplacement: build/app/outputs/bundle/release/app-release.aab"

clean: ## Nettoie les fichiers de build
	@echo "🧹 Nettoyage des fichiers de build..."
	@flutter clean
	@echo "✅ Nettoyage terminé!"

fix-isar: ## Applique les corrections pour isar_flutter_libs
	@./scripts/fix_isar.sh

run: ## Lance l'application en mode debug
	@echo "🏃 Démarrage de l'application..."
	@flutter run

run-release: ## Lance l'application en mode release
	@echo "🏃 Démarrage de l'application en mode release..."
	@export ANDROID_NDK_HOME=/Users/mac/Library/Android/sdk/ndk/27.0.12077973 && flutter run --release

setup: get fix-isar ## Configuration initiale du projet
	@echo "✅ Projet configuré avec succès!"

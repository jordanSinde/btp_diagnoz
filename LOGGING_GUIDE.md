# Guide du système de logging - BTP Diagnoz

## Vue d'ensemble

L'application BTP Diagnoz dispose maintenant d'un **système de logging complet** qui enregistre automatiquement toutes les erreurs, événements et actions importantes dans des fichiers texte sur l'appareil.

Ce système est particulièrement utile pour **déboguer l'application sur un appareil physique non connecté** à un ordinateur de développement.

## 📍 Emplacement des fichiers de logs

Les logs sont stockés dans le répertoire de l'application :
```
/data/user/0/com.example.btp_diagnoz/app_flutter/logs/
```

Format du nom de fichier : `btp_diagnoz_YYYY-MM-DD.log`

Exemple : `btp_diagnoz_2026-05-01.log`

## 🎯 Accès aux logs depuis l'application

### Option 1 : Via l'interface utilisateur

1. Ouvrez l'application BTP Diagnoz
2. Sur l'écran d'accueil, cliquez sur l'icône **📄** (article) en haut à droite
3. Vous accédez à l'écran "Logs Application"

### Option 2 : Partager les logs

Depuis l'écran des logs :
1. Cliquez sur l'icône **Partager** (en haut à droite)
2. Choisissez votre méthode de partage :
   - Email
   - WhatsApp
   - Google Drive
   - Bluetooth
   - Etc.

## 📊 Types de logs enregistrés

Le système capture 5 niveaux de logs :

| Niveau | Description | Exemple |
|--------|-------------|---------|
| `DEBUG` | Informations de débogage détaillées | Réponse brute de l'API Gemini |
| `INFO` | Événements normaux de l'application | "Service IA initialisé" |
| `WARNING` | Avertissements non critiques | Problème mineur détecté |
| `ERROR` | Erreurs gérées | Échec de lecture d'une image |
| `CRITICAL` | Erreurs graves nécessitant attention | Crash de l'application |

## 🔍 Catégories de logs

Chaque log est classé par catégorie pour faciliter le diagnostic :

- `SYSTEM` : Démarrage, arrêt, gestion des logs
- `APP` : Cycle de vie de l'application
- `IA_SERVICE` : Service d'analyse d'image Gemini
- `DIAGNOSTIC` : Création et gestion des diagnostics
- `FLUTTER_ERROR` : Erreurs Flutter framework
- `UNHANDLED_ERROR` : Erreurs non gérées
- `ZONE_ERROR` : Erreurs dans la zone principale

## 📝 Format des logs

```
[2026-05-01 14:32:15.123] [INFO    ] [IA_SERVICE ] Initialisation du service IA Gemini...
[2026-05-01 14:32:15.456] [INFO    ] [IA_SERVICE ] Clé API Gemini trouvée
[2026-05-01 14:32:16.789] [INFO    ] [IA_SERVICE ] Service IA initialisé avec succès (modèle: models/gemini-1.5-flash)
[2026-05-01 14:32:20.123] [CRITICAL] [IA_SERVICE ] Erreur lors de l'analyse de l'image
  └─ Erreur: Exception: Réponse vide de Gemini
  └─ Stack Trace:
     #0      IAService.analyzeImage (package:btp_diagnoz/services/ia_service.dart:75)
     #1      DiagnosticNotifier.createDiagnostic (package:btp_diagnoz/providers/diagnostic_provider.dart:38)
─────────────────────────────────────────────────────────────────────────────────
```

## 🛠️ Comment utiliser les logs pour le débogage

### Scénario : Erreur lors de l'analyse d'image

1. **Reproduisez le problème** sur votre téléphone
2. **Ouvrez l'écran des logs** (icône 📄)
3. **Partagez le fichier de logs** par email ou WhatsApp
4. **Envoyez-moi le fichier** pour analyse

### Ce que je vais chercher dans les logs :

```
[CRITICAL] [IA_SERVICE ] Erreur lors de l'analyse de l'image
  └─ Erreur: Exception: models/gemini-1.5-flash is not found...
```

Cela me permettra de :
- ✅ Voir l'erreur exacte
- ✅ Voir la stack trace complète
- ✅ Voir le contexte (ce qui s'est passé avant l'erreur)
- ✅ Identifier la cause racine
- ✅ Proposer une solution précise

## 🗂️ Gestion des logs

### Fichiers multiples

L'application crée un **nouveau fichier de log chaque jour**. Vous pouvez basculer entre les différents fichiers dans l'écran des logs.

### Nettoyage automatique

Les logs de plus de **7 jours** sont automatiquement supprimés au démarrage de l'application pour économiser l'espace.

### Suppression manuelle

Depuis l'écran des logs :
1. Cliquez sur les **3 points** (menu)
2. Sélectionnez **"Supprimer tous les logs"**
3. Confirmez

## 💡 Cas d'usage typiques

### 1. Erreur Gemini API

**Problème** : "models/gemini-1.5-flash is not found"

**Dans les logs, vous verrez** :
```
[ERROR] [IA_SERVICE] Erreur lors de l'initialisation du service IA
  └─ Erreur: models/gemini-1.5-flash is not found for API version v1beta
```

### 2. Image non pertinente

**Problème** : Photo d'une personne au lieu d'un mur

**Dans les logs, vous verrez** :
```
[ERROR] [IA_SERVICE] IMAGE_NON_PERTINENTE: L'image ne montre pas une surface de construction
```

### 3. Mur sain détecté

**Dans les logs, vous verrez** :
```
[INFO] [IA_SERVICE] Analyse terminée avec succès - Type: Aucune Pathologie, Gravité: Faible, Confiance: 0.95
```

## 🚀 Processus de test recommandé

1. **Avant de tester** :
   - Supprimez les anciens logs (pour avoir un fichier propre)

2. **Pendant le test** :
   - Reproduisez le problème 1-2 fois

3. **Après le test** :
   - Ouvrez l'écran des logs immédiatement
   - Partagez le fichier de logs le plus récent
   - Envoyez-moi le fichier avec une description du problème

## 📱 Exemple de workflow

```
Vous sur WhatsApp :
"Salut, j'ai une erreur quand j'analyse une image.
Voici le fichier de logs 👇"

[btp_diagnoz_2026-05-01.log]

"Le problème se produit à 14:32 quand j'ai pris la photo d'un mur fissuré."
```

Je peux alors :
1. Ouvrir le fichier
2. Chercher les logs autour de 14:32
3. Voir exactement ce qui s'est passé
4. Vous donner une solution précise

## ⚠️ Informations importantes

- ✅ Les logs **ne contiennent PAS** d'informations sensibles (pas de clés API)
- ✅ Les logs sont stockés **localement** sur votre appareil
- ✅ Vous contrôlez **quand et avec qui** vous partagez les logs
- ✅ Les logs sont automatiquement **limités en taille** (anciens fichiers supprimés)

## 🔧 Problèmes courants

### Je ne vois pas l'icône des logs

- Assurez-vous d'être sur l'écran d'accueil
- L'icône est en haut à droite (📄)

### Le fichier de logs est vide

- L'application vient peut-être d'être installée
- Utilisez l'application normalement, les logs s'accumuleront

### Impossible de partager les logs

- Vérifiez que vous avez une application de partage installée
- Essayez de sauvegarder dans Google Drive ou de copier le texte

## 📞 Support

Si vous avez des questions sur le système de logging, contactez-moi et partagez :
1. Une capture d'écran du problème
2. Le fichier de logs complet
3. L'heure approximative où le problème est survenu

Cela me permettra de vous aider rapidement et efficacement ! 🚀

# Dossier des modèles IA

## Instructions

Placez votre modèle TensorFlow Lite (`.tflite`) dans ce dossier pour activer l'analyse IA réelle.

### Nom du fichier attendu
`pathologie_classifier.tflite`

### Spécifications du modèle
- Format : TensorFlow Lite
- Entrée : Image 224x224 RGB
- Sortie : Probabilités pour chaque classe de pathologie

### Classes supportées
1. Fissure Structurelle
2. Humidité Ascensionnelle
3. Corrosion
4. Effritement
5. Décollement

## Mode Mock

Si aucun modèle n'est présent, l'application utilisera automatiquement un mode de simulation qui génère des résultats aléatoires pour permettre le test de l'interface.

enum TypePathologie {
  aucune,
  fissureStructurelle,
  humiditeAscensionnelle,
  corrosion,
  effritement,
  decollement,
}

enum NiveauGravite {
  faible,
  moyen,
  eleve,
  critique,
}

extension TypePathologieExtension on TypePathologie {
  String get displayName {
    switch (this) {
      case TypePathologie.aucune:
        return 'Aucune Pathologie';
      case TypePathologie.fissureStructurelle:
        return 'Fissure Structurelle';
      case TypePathologie.humiditeAscensionnelle:
        return 'Humidité Ascensionnelle';
      case TypePathologie.corrosion:
        return 'Corrosion';
      case TypePathologie.effritement:
        return 'Effritement';
      case TypePathologie.decollement:
        return 'Décollement';
    }
  }

  String get description {
    switch (this) {
      case TypePathologie.aucune:
        return 'Aucun problème détecté sur cette surface';
      case TypePathologie.fissureStructurelle:
        return 'Fissures dans les éléments porteurs du bâtiment';
      case TypePathologie.humiditeAscensionnelle:
        return 'Remontée d\'eau depuis le sol par capillarité';
      case TypePathologie.corrosion:
        return 'Oxydation des armatures métalliques';
      case TypePathologie.effritement:
        return 'Désagrégation progressive du matériau';
      case TypePathologie.decollement:
        return 'Séparation des couches de revêtement';
    }
  }
}

extension NiveauGraviteExtension on NiveauGravite {
  String get displayName {
    switch (this) {
      case NiveauGravite.faible:
        return 'Faible';
      case NiveauGravite.moyen:
        return 'Moyen';
      case NiveauGravite.eleve:
        return 'Élevé';
      case NiveauGravite.critique:
        return 'Critique';
    }
  }

  String get colorHex {
    switch (this) {
      case NiveauGravite.faible:
        return '#4CAF50';
      case NiveauGravite.moyen:
        return '#FF9800';
      case NiveauGravite.eleve:
        return '#F44336';
      case NiveauGravite.critique:
        return '#B71C1C';
    }
  }
}

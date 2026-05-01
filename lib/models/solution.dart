import 'pathologie.dart';

class Solution {
  final TypePathologie typePathologie;
  final String titre;
  final String description;
  final List<String> materiauxCameroun;
  final List<String> etapes;
  final String? avertissement;
  final String coutEstime;

  const Solution({
    required this.typePathologie,
    required this.titre,
    required this.description,
    required this.materiauxCameroun,
    required this.etapes,
    this.avertissement,
    required this.coutEstime,
  });

  static List<Solution> getSolutionsForPathologie(TypePathologie type) {
    return _solutionsDatabase
        .where((solution) => solution.typePathologie == type)
        .toList();
  }

  static const List<Solution> _solutionsDatabase = [
    Solution(
      typePathologie: TypePathologie.aucune,
      titre: 'Maintenance préventive',
      description:
          'Aucune pathologie détectée. Votre surface est en bon état. Voici quelques recommandations pour maintenir cet état.',
      materiauxCameroun: [
        'Peinture acrylique respirante de qualité',
        'Enduit de protection hydrofuge',
        'Produit anti-moisissure (climat tropical)',
      ],
      etapes: [
        'Inspecter régulièrement les surfaces (tous les 6 mois)',
        'Nettoyer les murs avec un détergent doux',
        'Appliquer une couche de peinture de protection tous les 3-4 ans',
        'Vérifier l\'évacuation des eaux de pluie',
        'Contrôler la ventilation des pièces',
      ],
      avertissement:
          'Continuer à surveiller l\'apparition de nouveaux signes: fissures, taches d\'humidité, décollement.',
      coutEstime: 'Entretien: 5 000 - 15 000 FCFA/an',
    ),
    Solution(
      typePathologie: TypePathologie.fissureStructurelle,
      titre: 'Réparation par injection de résine époxy',
      description:
          'Technique adaptée aux fissures structurelles pour restaurer la résistance mécanique.',
      materiauxCameroun: [
        'Résine époxy (disponible chez Fokou Materials, Douala)',
        'Ciment Dangote CPJ 42.5',
        'Sable lavé de Sanaga',
      ],
      etapes: [
        'Nettoyer et dépoussiérer la fissure',
        'Élargir légèrement la fissure (5-10mm)',
        'Injecter la résine époxy en profondeur',
        'Appliquer un mortier de ciment Dangote pour finition',
        'Laisser sécher 48h en climat tropical',
      ],
      avertissement:
          'Consulter un ingénieur structure si la fissure dépasse 5mm de largeur.',
      coutEstime: '15 000 - 50 000 FCFA/m',
    ),
    Solution(
      typePathologie: TypePathologie.fissureStructurelle,
      titre: 'Pose de bandes armées',
      description:
          'Solution pour fissures superficielles et prévention.',
      materiauxCameroun: [
        'Bandes de fibre de verre',
        'Enduit acrylique résistant à l\'humidité',
        'Peinture élastomère',
      ],
      etapes: [
        'Ouvrir et nettoyer la fissure',
        'Appliquer une première couche d\'enduit',
        'Poser la bande de fibre de verre',
        'Recouvrir d\'une seconde couche d\'enduit',
        'Peindre avec peinture élastomère',
      ],
      coutEstime: '8 000 - 20 000 FCFA/m',
    ),
    Solution(
      typePathologie: TypePathologie.humiditeAscensionnelle,
      titre: 'Barrière étanche par injection',
      description:
          'Création d\'une barrière chimique pour stopper les remontées capillaires.',
      materiauxCameroun: [
        'Résine hydrofuge injectable',
        'Ciment Cimaf CPJ 32.5',
        'Gravier latéritique drainant',
      ],
      etapes: [
        'Percer des trous de 12mm tous les 10-15cm à 10cm du sol',
        'Injecter la résine hydrofuge sous pression',
        'Attendre 7 jours de séchage',
        'Créer un drain périphérique avec gravier latéritique',
        'Enduire les murs avec mortier hydrofuge',
      ],
      avertissement:
          'Vérifier d\'abord l\'évacuation des eaux pluviales et l\'étanchéité des fondations.',
      coutEstime: '25 000 - 60 000 FCFA/m²',
    ),
    Solution(
      typePathologie: TypePathologie.humiditeAscensionnelle,
      titre: 'Drainage périphérique amélioré',
      description:
          'Système de drainage adapté au climat tropical camerounais.',
      materiauxCameroun: [
        'Gravier latéritique (carrières de Nkol-Eton)',
        'Tubes PVC percés Ø100mm',
        'Bâche géotextile',
        'Ciment Dangote',
      ],
      etapes: [
        'Creuser une tranchée de 50cm autour du bâtiment',
        'Poser la bâche géotextile',
        'Installer les tubes PVC avec pente 1%',
        'Remplir avec gravier latéritique',
        'Créer un regard de visite tous les 10m',
      ],
      coutEstime: '35 000 - 80 000 FCFA/ml',
    ),
    Solution(
      typePathologie: TypePathologie.corrosion,
      titre: 'Traitement anticorrosion des armatures',
      description:
          'Passivation et protection des aciers exposés.',
      materiauxCameroun: [
        'Convertisseur de rouille',
        'Peinture antirouille époxy',
        'Mortier de réparation fibré',
        'Ciment Cimaf blanc',
      ],
      etapes: [
        'Piquer le béton dégradé autour de l\'armature',
        'Brosser l\'acier pour éliminer la rouille friable',
        'Appliquer le convertisseur de rouille',
        'Peindre l\'armature avec peinture époxy (2 couches)',
        'Reconstituer le béton avec mortier fibré',
        'Appliquer un enduit de finition au ciment blanc',
      ],
      avertissement:
          'Si plus de 30% de la section d\'acier est corrodée, renforcement structurel nécessaire.',
      coutEstime: '20 000 - 70 000 FCFA/point',
    ),
    Solution(
      typePathologie: TypePathologie.effritement,
      titre: 'Reconstitution par mortier projeté',
      description:
          'Réparation des zones effritées avec mortier renforcé.',
      materiauxCameroun: [
        'Ciment Dangote CPJ 42.5',
        'Sable de Sanaga (0-2mm)',
        'Fibres polypropylène',
        'Adjuvant plastifiant',
      ],
      etapes: [
        'Éliminer toutes les parties friables',
        'Humidifier le support sans saturation',
        'Préparer mortier: 1 ciment / 3 sable + fibres',
        'Projeter ou appliquer en couches de 2cm max',
        'Protéger du soleil pendant 7 jours (arrosage)',
      ],
      coutEstime: '12 000 - 35 000 FCFA/m²',
    ),
    Solution(
      typePathologie: TypePathologie.decollement,
      titre: 'Reprise d\'enduit avec accrochage renforcé',
      description:
          'Réfection complète des zones décollées.',
      materiauxCameroun: [
        'Gobetis d\'accrochage',
        'Enduit monocouche Cimaf',
        'Treillis métallique galvanisé',
        'Peinture acrylique respirante',
      ],
      etapes: [
        'Purger toutes les zones décollées (sondage au marteau)',
        'Dépoussiérer et humidifier le support',
        'Appliquer un gobetis d\'accrochage',
        'Fixer le treillis métallique si surface > 1m²',
        'Appliquer l\'enduit monocouche en 2 passes',
        'Peindre avec peinture respirante',
      ],
      coutEstime: '10 000 - 30 000 FCFA/m²',
    ),
  ];
}

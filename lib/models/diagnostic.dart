import 'package:isar/isar.dart';
import 'pathologie.dart';

part 'diagnostic.g.dart';

@collection
class Diagnostic {
  Id id = Isar.autoIncrement;

  @Index()
  late DateTime dateCreation;

  late String imagePath;

  @Enumerated(EnumType.name)
  late TypePathologie typePathologie;

  @Enumerated(EnumType.name)
  late NiveauGravite niveauGravite;

  late double latitude;
  late double longitude;
  late String ville;

  late double confiance;

  String? notes;

  String? descriptionIA;

  Diagnostic();

  Diagnostic.create({
    required this.dateCreation,
    required this.imagePath,
    required this.typePathologie,
    required this.niveauGravite,
    required this.latitude,
    required this.longitude,
    required this.ville,
    required this.confiance,
    this.notes,
    this.descriptionIA,
  });
}

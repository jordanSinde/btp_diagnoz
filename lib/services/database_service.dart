import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/diagnostic.dart';

class DatabaseService {
  late Isar _isar;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    final dir = await getApplicationDocumentsDirectory();

    _isar = await Isar.open(
      [DiagnosticSchema],
      directory: dir.path,
    );

    _isInitialized = true;
  }

  Future<void> saveDiagnostic(Diagnostic diagnostic) async {
    await _isar.writeTxn(() async {
      await _isar.diagnostics.put(diagnostic);
    });
  }

  Future<List<Diagnostic>> getAllDiagnostics() async {
    return await _isar.diagnostics.where().sortByDateCreationDesc().findAll();
  }

  Future<Diagnostic?> getDiagnostic(Id id) async {
    return await _isar.diagnostics.get(id);
  }

  Future<void> deleteDiagnostic(Id id) async {
    await _isar.writeTxn(() async {
      await _isar.diagnostics.delete(id);
    });
  }

  Future<List<Diagnostic>> getDiagnosticsByVille(String ville) async {
    return await _isar.diagnostics
        .filter()
        .villeEqualTo(ville)
        .sortByDateCreationDesc()
        .findAll();
  }

  Stream<List<Diagnostic>> watchDiagnostics() {
    return _isar.diagnostics.where().sortByDateCreationDesc().watch(fireImmediately: true);
  }

  Future<void> close() async {
    await _isar.close();
    _isInitialized = false;
  }
}

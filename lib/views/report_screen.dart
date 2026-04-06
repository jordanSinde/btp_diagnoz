import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../models/diagnostic.dart';
import '../models/pathologie.dart';
import '../models/solution.dart';

class ReportScreen extends ConsumerWidget {
  final Diagnostic diagnostic;

  const ReportScreen({super.key, required this.diagnostic});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportText = _generateReportText();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapport'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareReport(reportText),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildReportHeader(context),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  reportText,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _shareReport(reportText),
              icon: const Icon(Icons.share),
              label: const Text('Partager le rapport'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportHeader(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.description,
          size: 64,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Rapport de Diagnostic BTP',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Généré automatiquement par BTP Diagnoz',
          style: TextStyle(color: Colors.grey[600]),
        ),
      ],
    );
  }

  String _generateReportText() {
    final dateFormat = DateFormat('dd/MM/yyyy à HH:mm');
    final solutions = Solution.getSolutionsForPathologie(
      diagnostic.typePathologie,
    );

    final buffer = StringBuffer();

    buffer.writeln('═══════════════════════════════════════════════════');
    buffer.writeln('         RAPPORT DE DIAGNOSTIC BTP');
    buffer.writeln('═══════════════════════════════════════════════════');
    buffer.writeln();

    buffer.writeln(
      'Date du diagnostic: ${dateFormat.format(diagnostic.dateCreation)}',
    );
    buffer.writeln('Localisation: ${diagnostic.ville}');
    buffer.writeln(
      'Coordonnées GPS: ${diagnostic.latitude.toStringAsFixed(6)}, ${diagnostic.longitude.toStringAsFixed(6)}',
    );
    buffer.writeln();

    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln('RÉSULTAT DU DIAGNOSTIC');
    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln();

    buffer.writeln('Type de pathologie détectée:');
    buffer.writeln('  ${diagnostic.typePathologie.displayName.toUpperCase()}');
    buffer.writeln();

    buffer.writeln('Description:');
    buffer.writeln('  ${diagnostic.typePathologie.description}');
    buffer.writeln();

    buffer.writeln(
      'Niveau de gravité: ${diagnostic.niveauGravite.displayName.toUpperCase()}',
    );
    buffer.writeln(
      'Confiance de l\'analyse IA: ${(diagnostic.confiance * 100).toStringAsFixed(1)}%',
    );
    buffer.writeln();

    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln('SOLUTIONS RECOMMANDÉES');
    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln();

    for (int i = 0; i < solutions.length; i++) {
      final solution = solutions[i];
      buffer.writeln('Solution ${i + 1}: ${solution.titre}');
      buffer.writeln();

      buffer.writeln('Description:');
      buffer.writeln('  ${solution.description}');
      buffer.writeln();

      if (solution.avertissement != null) {
        buffer.writeln('⚠️  AVERTISSEMENT:');
        buffer.writeln('  ${solution.avertissement}');
        buffer.writeln();
      }

      buffer.writeln('Matériaux disponibles au Cameroun:');
      for (var materiau in solution.materiauxCameroun) {
        buffer.writeln('  • $materiau');
      }
      buffer.writeln();

      buffer.writeln('Étapes de réalisation:');
      for (int j = 0; j < solution.etapes.length; j++) {
        buffer.writeln('  ${j + 1}. ${solution.etapes[j]}');
      }
      buffer.writeln();

      buffer.writeln('Coût estimé: ${solution.coutEstime}');
      buffer.writeln();

      if (i < solutions.length - 1) {
        buffer.writeln('- - - - - - - - - - - - - - - - - - - - - - - - -');
        buffer.writeln();
      }
    }

    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln('RECOMMANDATIONS GÉNÉRALES');
    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln();

    if (diagnostic.niveauGravite == NiveauGravite.critique ||
        diagnostic.niveauGravite == NiveauGravite.eleve) {
      buffer.writeln('🔴 INTERVENTION URGENTE RECOMMANDÉE');
      buffer.writeln();
      buffer.writeln('Il est fortement conseillé de consulter un');
      buffer.writeln('ingénieur structure ou un expert BTP qualifié');
      buffer.writeln('avant d\'entreprendre les travaux.');
    } else if (diagnostic.niveauGravite == NiveauGravite.moyen) {
      buffer.writeln('🟡 SURVEILLANCE ET INTERVENTION À PRÉVOIR');
      buffer.writeln();
      buffer.writeln('Planifier une intervention dans les prochaines');
      buffer.writeln('semaines pour éviter l\'aggravation.');
    } else {
      buffer.writeln('🟢 SITUATION SOUS CONTRÔLE');
      buffer.writeln();
      buffer.writeln('Intervention préventive recommandée pour éviter');
      buffer.writeln('toute évolution de la pathologie.');
    }

    buffer.writeln();
    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln();
    buffer.writeln('Ce rapport a été généré automatiquement par');
    buffer.writeln('BTP Diagnoz - Application de diagnostic de');
    buffer.writeln('pathologies de bâtiments pour le Cameroun');
    buffer.writeln();
    buffer.writeln('Pour toute intervention, faites appel à des');
    buffer.writeln('professionnels qualifiés.');
    buffer.writeln();
    buffer.writeln('═══════════════════════════════════════════════════');

    return buffer.toString();
  }

  Future<void> _shareReport(String reportText) async {
    try {
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/rapport_diagnostic_${DateTime.now().millisecondsSinceEpoch}.txt',
      );
      await file.writeAsString(reportText);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject:
            'Rapport de diagnostic BTP - ${diagnostic.typePathologie.displayName}',
        text:
            'Diagnostic réalisé le ${DateFormat('dd/MM/yyyy').format(diagnostic.dateCreation)} à ${diagnostic.ville}',
      );
    } catch (e) {
      await Share.share(reportText, subject: 'Rapport de diagnostic BTP');
    }
  }
}

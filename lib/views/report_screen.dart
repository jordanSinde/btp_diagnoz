import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_fonts/google_fonts.dart';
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
      backgroundColor: const Color(
        0xFFF5F7FA,
      ), // Gris neutre pour faire ressortir le "papier"
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'RAPPORT GÉNÉRÉ',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Color(0xFF1A237E)),
            onPressed: () => _shareReport(reportText),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildOfficialHeader(),
            const SizedBox(height: 20),
            _buildDocumentContainer(reportText),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: _buildActionBtn(reportText),
    );
  }

  Widget _buildOfficialHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: Color(0xFF1A237E),
            size: 32,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BTP DIAGNOZ SYSTEM v1.0',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
              Text(
                'Certifié par Intelligence Artificielle',
                style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentContainer(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: SelectableText(
        text,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          height: 1.5,
          color: Color(0xFF2C3E50),
        ),
      ),
    );
  }

  Widget _buildActionBtn(String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: SafeArea(
        child: ElevatedButton.icon(
          onPressed: () => _shareReport(text),
          icon: const Icon(Icons.ios_share, size: 18),
          label: Text(
            'PARTAGER LE RAPPORT',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1A237E),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }

  // La logique de génération reste identique, seul l'emballage change
  String _generateReportText() {
    final buffer = StringBuffer();
    final solutions = Solution.getSolutionsForPathologie(
      diagnostic.typePathologie,
    );

    buffer.writeln('═══════════════════════════════════════════════════');
    buffer.writeln('        RAPPORT DE DIAGNOSTIC TECHNIQUE');
    buffer.writeln('═══════════════════════════════════════════════════');
    buffer.writeln();
    buffer.writeln(
      'RÉFÉRENCE : #${diagnostic.id.toString().padLeft(8, '0')}',
    );
    buffer.writeln(
      'DATE      : ${DateFormat('dd/MM/yyyy HH:mm').format(diagnostic.dateCreation)}',
    );
    buffer.writeln('LIEU      : ${diagnostic.ville}');
    buffer.writeln();
    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln('1. ANALYSE DE LA PATHOLOGIE');
    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln('TYPE     : ${diagnostic.typePathologie.displayName}');
    buffer.writeln(
      'GRAVITÉ  : ${diagnostic.niveauGravite.displayName.toUpperCase()}',
    );
    buffer.writeln(
      'FIABILITÉ: ${(diagnostic.confiance * 100).toStringAsFixed(1)}%',
    );
    buffer.writeln();
    buffer.writeln('DESCRIPTION :');
    buffer.writeln(diagnostic.typePathologie.description);
    buffer.writeln();
    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln('2. SOLUTIONS PRÉCONISÉES');
    buffer.writeln('───────────────────────────────────────────────────');

    for (var i = 0; i < solutions.length; i++) {
      buffer.writeln('${i + 1}. ${solutions[i].titre}');
      buffer.writeln('   Coût est. : ${solutions[i].coutEstime}');
      buffer.writeln();
    }

    buffer.writeln('───────────────────────────────────────────────────');
    buffer.writeln('Généré automatiquement par BTP Diagnoz IA');
    buffer.writeln('═══════════════════════════════════════════════════');

    return buffer.toString();
  }

  Future<void> _shareReport(String reportText) async {
    try {
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/rapport_${diagnostic.id}.txt',
      );
      await file.writeAsString(reportText);
      await Share.shareXFiles([
        XFile(file.path),
      ], subject: 'Rapport BTP Diagnoz');
    } catch (e) {
      debugPrint('Erreur partage: $e');
    }
  }
}

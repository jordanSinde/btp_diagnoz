import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import '../models/diagnostic.dart';
import '../models/pathologie.dart';
import '../providers/diagnostic_provider.dart';
import 'capture_screen.dart';
import 'diagnostic_detail_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diagnosticsAsync = ref.watch(diagnosticsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB), // Gris très clair pour le fond
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(
          'TABLEAU DE BORD',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.0,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        centerTitle: true,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey[200], height: 1),
        ),
      ),
      body: diagnosticsAsync.when(
        data: (diagnostics) {
          if (diagnostics.isEmpty) {
            return _buildEmptyState(context);
          }
          return _buildDiagnosticsList(context, diagnostics);
        },
        loading: () =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        error: (error, stack) => Center(
          child: Text('Erreur technique : $error', style: GoogleFonts.inter()),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CaptureScreen()),
          );
        },
        backgroundColor: const Color(0xFF1A237E),
        elevation: 4,
        icon: const Icon(Icons.add_a_photo_outlined, color: Colors.white),
        label: Text(
          'NOUVEAU SCAN',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 24),
          Text(
            'AUCUN DIAGNOSTIC RÉPERTORIÉ',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.grey[600],
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosticsList(
    BuildContext context,
    List<Diagnostic> diagnostics,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: diagnostics.length,
      itemBuilder: (context, index) {
        return _DiagnosticCard(diagnostic: diagnostics[index]);
      },
    );
  }
}

class _DiagnosticCard extends StatelessWidget {
  final Diagnostic diagnostic;
  const _DiagnosticCard({required this.diagnostic});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  DiagnosticDetailScreen(diagnostic: diagnostic),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _buildThumbnail(),
              const SizedBox(width: 16),
              Expanded(child: _buildInfo(context)),
              _buildSeverityIndicator(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFFF5F5F5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: File(diagnostic.imagePath).existsSync()
            ? Image.file(File(diagnostic.imagePath), fit: BoxFit.cover)
            : const Icon(Icons.image_outlined, color: Colors.grey),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          diagnostic.typePathologie.displayName.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.location_on_outlined, size: 14, color: Colors.grey[400]),
            const SizedBox(width: 4),
            Text(
              diagnostic.ville,
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          DateFormat('dd MMM yyyy • HH:mm').format(diagnostic.dateCreation),
          style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[400]),
        ),
      ],
    );
  }

  Widget _buildSeverityIndicator() {
    final color = _getSeverityColor();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(height: 8),
        Text(
          '${(diagnostic.confiance * 100).toStringAsFixed(0)}%',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        Text(
          'CONF.',
          style: GoogleFonts.inter(fontSize: 9, color: Colors.grey[500]),
        ),
      ],
    );
  }

  Color _getSeverityColor() {
    switch (diagnostic.niveauGravite) {
      case NiveauGravite.faible:
        return Colors.green[400]!;
      case NiveauGravite.moyen:
        return Colors.orange[400]!;
      case NiveauGravite.eleve:
        return Colors.red[400]!;
      case NiveauGravite.critique:
        return Colors.purple[400]!;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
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
      appBar: AppBar(
        title: const Text('BTP Diagnoz'),
        centerTitle: true,
        elevation: 0,
      ),
      body: diagnosticsAsync.when(
        data: (diagnostics) {
          if (diagnostics.isEmpty) {
            return _buildEmptyState(context);
          }
          return _buildDiagnosticsList(context, diagnostics);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Erreur: $error'),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CaptureScreen()),
          );
        },
        icon: const Icon(Icons.camera_alt),
        label: const Text('Nouveau scan'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 120,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 24),
          Text(
            'Aucun diagnostic',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Appuyez sur + pour démarrer',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosticsList(BuildContext context, List<Diagnostic> diagnostics) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: diagnostics.length,
      itemBuilder: (context, index) {
        final diagnostic = diagnostics[index];
        return _DiagnosticCard(diagnostic: diagnostic);
      },
    );
  }
}

class _DiagnosticCard extends StatelessWidget {
  final Diagnostic diagnostic;

  const _DiagnosticCard({required this.diagnostic});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DiagnosticDetailScreen(diagnostic: diagnostic),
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
              _buildSeverityIndicator(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 80,
        height: 80,
        child: File(diagnostic.imagePath).existsSync()
            ? Image.file(
                File(diagnostic.imagePath),
                fit: BoxFit.cover,
              )
            : Container(
                color: Colors.grey[300],
                child: const Icon(Icons.image_not_supported),
              ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          diagnostic.typePathologie.displayName,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(Icons.location_on, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              diagnostic.ville,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          dateFormat.format(diagnostic.dateCreation),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Confiance: ${(diagnostic.confiance * 100).toStringAsFixed(0)}%',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }

  Widget _buildSeverityIndicator(BuildContext context) {
    final color = Color(
      int.parse(diagnostic.niveauGravite.colorHex.substring(1), radix: 16) +
          0xFF000000,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Icon(
            _getSeverityIcon(),
            color: color,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            diagnostic.niveauGravite.displayName,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getSeverityIcon() {
    switch (diagnostic.niveauGravite) {
      case NiveauGravite.faible:
        return Icons.check_circle_outline;
      case NiveauGravite.moyen:
        return Icons.warning_amber;
      case NiveauGravite.eleve:
        return Icons.error_outline;
      case NiveauGravite.critique:
        return Icons.dangerous;
    }
  }
}

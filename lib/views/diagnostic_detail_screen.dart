import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/diagnostic.dart';
import '../models/pathologie.dart';
import '../providers/diagnostic_provider.dart';
import 'solutions_screen.dart';
import 'report_screen.dart';

class DiagnosticDetailScreen extends ConsumerWidget {
  final Diagnostic diagnostic;

  const DiagnosticDetailScreen({super.key, required this.diagnostic});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(
      int.parse(diagnostic.niveauGravite.colorHex.substring(1), radix: 16) +
          0xFF000000,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du diagnostic'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildImageSection(),
            _buildInfoSection(context, color),
            _buildLocationSection(context),
            _buildActionsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return SizedBox(
      height: 300,
      child: Hero(
        tag: 'diagnostic_${diagnostic.id}',
        child: Image.file(File(diagnostic.imagePath), fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, Color color) {
    final dateFormat = DateFormat('EEEE dd MMMM yyyy à HH:mm', 'fr_FR');

    return Container(
      padding: const EdgeInsets.all(24),
      color: color.withOpacity(0.1),
      child: Column(
        children: [
          Icon(_getPathologyIcon(), size: 64, color: color),
          const SizedBox(height: 16),
          Text(
            diagnostic.typePathologie.displayName,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              diagnostic.niveauGravite.displayName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            diagnostic.typePathologie.description,
            style: TextStyle(color: Colors.grey[700], fontSize: 15),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            dateFormat.format(diagnostic.dateCreation),
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.red),
                  const SizedBox(width: 8),
                  Text(
                    'Localisation',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildInfoRow('Ville', diagnostic.ville, Icons.location_city),
              const SizedBox(height: 12),
              _buildInfoRow(
                'Latitude',
                diagnostic.latitude.toStringAsFixed(6),
                Icons.south,
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                'Longitude',
                diagnostic.longitude.toStringAsFixed(6),
                Icons.east,
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                'Confiance IA',
                '${(diagnostic.confiance * 100).toStringAsFixed(1)}%',
                Icons.psychology,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildActionsSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        SolutionsScreen(diagnostic: diagnostic),
                  ),
                );
              },
              icon: const Icon(Icons.construction),
              label: const Text('Voir les solutions'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportScreen(diagnostic: diagnostic),
                  ),
                );
              },
              icon: const Icon(Icons.description),
              label: const Text('Générer le rapport'),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPathologyIcon() {
    switch (diagnostic.typePathologie) {
      case TypePathologie.fissureStructurelle:
        return Icons.warning;
      case TypePathologie.humiditeAscensionnelle:
        return Icons.water_damage;
      case TypePathologie.corrosion:
        return Icons.grain;
      case TypePathologie.effritement:
        return Icons.broken_image;
      case TypePathologie.decollement:
        return Icons.layers;
    }
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le diagnostic'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer ce diagnostic ? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await ref
                  .read(diagnosticNotifierProvider.notifier)
                  .deleteDiagnostic(diagnostic.id);
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

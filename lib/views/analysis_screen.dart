import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/diagnostic.dart';
import '../providers/diagnostic_provider.dart';
import 'solutions_screen.dart';

class AnalysisScreen extends ConsumerStatefulWidget {
  final String imagePath;

  const AnalysisScreen({super.key, required this.imagePath});

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  bool _isAnalyzing = true;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _startAnalysis();
  }

  Future<void> _startAnalysis() async {
    _simulateProgress();

    try {
      final diagnostic = await ref
          .read(diagnosticNotifierProvider.notifier)
          .createDiagnostic(widget.imagePath);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _progress = 1.0;
        });

        await Future.delayed(const Duration(milliseconds: 500));

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => SolutionsScreen(diagnostic: diagnostic),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog(e.toString());
      }
    }
  }

  void _simulateProgress() async {
    for (int i = 0; i <= 90; i += 10) {
      await Future.delayed(const Duration(milliseconds: 200));
      if (mounted && _isAnalyzing) {
        setState(() {
          _progress = i / 100;
        });
      }
    }
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Erreur d\'analyse'),
        content: Text('Une erreur est survenue: $error'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Retour'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildImagePreview()),
            _buildAnalysisSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: _isAnalyzing
                ? null
                : () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
          const Spacer(),
          Text(
            'Analyse en cours',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(widget.imagePath),
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildAnalysisSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildProgressBar(),
          const SizedBox(height: 24),
          _buildStatusText(),
          const SizedBox(height: 16),
          _buildAnalysisSteps(),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Column(
      children: [
        LinearProgressIndicator(
          value: _progress,
          backgroundColor: Colors.grey[800],
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 12),
        Text(
          '${(_progress * 100).toInt()}%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusText() {
    return Text(
      _isAnalyzing
          ? 'Analyse de la pathologie par intelligence artificielle...'
          : 'Analyse terminée !',
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 16,
      ),
    );
  }

  Widget _buildAnalysisSteps() {
    final steps = [
      {'icon': Icons.image_search, 'label': 'Traitement de l\'image', 'done': _progress > 0.3},
      {'icon': Icons.psychology, 'label': 'Analyse IA', 'done': _progress > 0.6},
      {'icon': Icons.location_on, 'label': 'Géolocalisation', 'done': _progress > 0.9},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: steps.map((step) {
        final isDone = step['done'] as bool;
        return Column(
          children: [
            Icon(
              step['icon'] as IconData,
              color: isDone ? Colors.green : Colors.grey[600],
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              step['label'] as String,
              style: TextStyle(
                color: isDone ? Colors.white : Colors.grey[600],
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      }).toList(),
    );
  }
}

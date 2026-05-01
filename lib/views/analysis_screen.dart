import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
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
        await Future.delayed(const Duration(milliseconds: 800));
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
      if (mounted) _showErrorDialog(e.toString());
    }
  }

  void _simulateProgress() async {
    for (int i = 0; i <= 90; i += 5) {
      await Future.delayed(const Duration(milliseconds: 150));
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
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'ERREUR SYSTÈME',
          style: GoogleFonts.inter(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        content: Text(error, style: GoogleFonts.inter(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              'RETOUR',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1A237E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115), // Noir bleuté très profond
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(child: _buildScannerView()),
            _buildControlPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            'ANALYSE IA EN COURS',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'TRAITEMENT DU SIGNAL VISUEL',
            style: GoogleFonts.inter(
              color: Colors.white24,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerView() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(File(widget.imagePath), fit: BoxFit.cover),
            // Overlay de scan
            AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              alignment: Alignment(0, (_progress * 2) - 1),
              child: Container(
                height: 2,
                width: double.infinity,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blueAccent.withOpacity(0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                  color: Colors.blueAccent,
                ),
              ),
            ),
            Container(
              color: Colors.black.withOpacity(0.3),
            ), // Filtre sombre pro
          ],
        ),
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PROGRESSION',
                style: GoogleFonts.inter(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                '${(_progress * 100).toInt()}%',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: _progress,
            backgroundColor: Colors.white10,
            color: Colors.white,
            minHeight: 2,
          ),
          const SizedBox(height: 40),
          _buildStatusSteps(),
        ],
      ),
    );
  }

  Widget _buildStatusSteps() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _stepIcon(Icons.filter_center_focus, _progress > 0.3),
        _stepIcon(Icons.memory, _progress > 0.6),
        _stepIcon(Icons.analytics_outlined, _progress > 0.9),
      ],
    );
  }

  Widget _stepIcon(IconData icon, bool active) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.transparent,
        border: Border.all(color: active ? Colors.white : Colors.white10),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: active ? Colors.black : Colors.white24,
        size: 20,
      ),
    );
  }
}

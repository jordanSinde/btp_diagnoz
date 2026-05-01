import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/service_providers.dart';
import '../views/logs_viewer_screen.dart';

class FloatingLogsButton extends ConsumerStatefulWidget {
  const FloatingLogsButton({super.key});

  @override
  ConsumerState<FloatingLogsButton> createState() => _FloatingLogsButtonState();
}

class _FloatingLogsButtonState extends ConsumerState<FloatingLogsButton>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  Future<void> _shareLogs() async {
    try {
      final logger = ref.read(loggerServiceProvider);
      final logPath = await logger.getLogFilePath();

      if (logPath.isNotEmpty) {
        await Share.shareXFiles(
          [XFile(logPath)],
          subject: 'Logs BTP Diagnoz',
          text: 'Fichier de logs de l\'application BTP Diagnoz',
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Logs partagés avec succès'),
              duration: Duration(seconds: 2),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du partage: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openLogsViewer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LogsViewerScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 80,
      right: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Options expansibles
          ScaleTransition(
            scale: _expandAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Bouton Voir les logs
                _buildExpandedOption(
                  icon: Icons.visibility_outlined,
                  label: 'Voir les logs',
                  color: const Color(0xFF1A237E),
                  onTap: () {
                    _toggleExpanded();
                    _openLogsViewer();
                  },
                ),
                const SizedBox(height: 12),
                // Bouton Télécharger/Partager les logs
                _buildExpandedOption(
                  icon: Icons.download_outlined,
                  label: 'Télécharger logs',
                  color: const Color(0xFF00796B),
                  onTap: () {
                    _toggleExpanded();
                    _shareLogs();
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          // Bouton principal
          FloatingActionButton(
            onPressed: _toggleExpanded,
            backgroundColor: _isExpanded ? Colors.red : const Color(0xFF424242),
            elevation: 6,
            child: AnimatedRotation(
              turns: _isExpanded ? 0.125 : 0,
              duration: const Duration(milliseconds: 300),
              child: Icon(
                _isExpanded ? Icons.close : Icons.bug_report_outlined,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

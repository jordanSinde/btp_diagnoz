import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'config/theme.dart';
import 'views/splash_screen.dart';
import 'services/logger_service.dart';
// import 'widgets/floating_logs_button.dart'; // Import commenté (bouton de debug)

void main() async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      final logger = LoggerService();
      await logger.initialize();

      await logger.info('Démarrage de l\'application BTP Diagnoz', category: 'APP');

      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        logger.critical(
          'Erreur Flutter détectée',
          category: 'FLUTTER_ERROR',
          error: details.exception,
          stackTrace: details.stack,
        );
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        logger.critical(
          'Erreur non gérée détectée',
          category: 'UNHANDLED_ERROR',
          error: error,
          stackTrace: stack,
        );
        return true;
      };

      await dotenv.load(fileName: '.env');
      await logger.info('Fichier .env chargé', category: 'APP');

      await initializeDateFormatting('fr_FR', null);
      await logger.info('Localisation FR initialisée', category: 'APP');

      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      await logger.clearOldLogs(keepDays: 7);

      runApp(const ProviderScope(child: MyApp()));
    },
    (error, stack) {
      // Erreur capturée dans la zone principale
      print('ZONE_ERROR: $error');
      print('Stack: $stack');
    },
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'BTP Diagnoz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const SplashScreen(),
      builder: (context, child) {
        return Stack(
          children: [
            child ?? const SizedBox.shrink(),
            // const FloatingLogsButton(), // Bouton de debug commenté
          ],
        );
      },
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'engines/economy_manager.dart';
import 'screens/splash_onboarding_screens.dart';
import 'theme/app_theme.dart';

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
      };

      ErrorWidget.builder = (details) {
        return Material(
          color: const Color(0xFF0C1018),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bir ekran hatası oluştu',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      details.exceptionAsString(),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      };

      runApp(const EconomicTycoonApp());
    },
    (error, stack) {
      debugPrint('Uncaught error: $error\n$stack');
    },
  );
}

class EconomicTycoonApp extends StatelessWidget {
  const EconomicTycoonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EconomyManager(),
      child: Selector<EconomyManager, ThemeMode>(
        selector: (_, manager) => manager.themeMode,
        builder: (_, themeMode, __) {
          return MaterialApp(
            title: 'Economic Tycoon',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeMode,
            home: const AppIntroSplashScreen(),
          );
        },
      ),
    );
  }
}

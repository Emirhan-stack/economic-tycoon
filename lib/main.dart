import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'engines/economy_manager.dart';
import 'screens/splash_onboarding_screens.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EconomicTycoonApp());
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

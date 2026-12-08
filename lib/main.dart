import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'engines/economy_manager.dart';
import 'screens/splash_onboarding_screens.dart';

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
      child: MaterialApp(
        title: 'Economic Tycoon',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: const Color(0xFF050913),
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.purpleAccent,
            brightness: Brightness.dark,
          ),
        ),
        home: const AppIntroSplashScreen(),
      ),
    );
  }
}

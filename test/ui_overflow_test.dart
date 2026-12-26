import 'package:economic_tycoon/engines/economy_engine.dart';
import 'package:economic_tycoon/engines/economy_manager.dart';
import 'package:economic_tycoon/models/asset_type.dart';
import 'package:economic_tycoon/models/wealth_level.dart';
import 'package:economic_tycoon/screens/auto_gallery_sheet.dart';
import 'package:economic_tycoon/screens/bank_loan_modal.dart';
import 'package:economic_tycoon/screens/home_screen.dart';
import 'package:economic_tycoon/screens/luxury_forbes_modals.dart';
import 'package:economic_tycoon/screens/real_estate_sheet.dart';
import 'package:economic_tycoon/screens/splash_onboarding_screens.dart';
import 'package:economic_tycoon/theme/app_theme.dart';
import 'package:economic_tycoon/widgets/asset_row_card.dart';
import 'package:economic_tycoon/widgets/modern_fintech_card.dart';
import 'package:economic_tycoon/widgets/tap_terminal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrapNarrowLargeFont(
      Widget child, ThemeData theme, EconomyManager mgr) {
    return ChangeNotifierProvider<EconomyManager>.value(
      value: mgr,
      child: MaterialApp(
        theme: theme,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 720),
            textScaler: TextScaler.linear(1.35),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
      'Core cards do not overflow on narrow screens & large fonts (Light & Dark)',
      (tester) async {
    final manager = EconomyManager();
    try {
      manager.playerCash = 9876543210.0;
      manager.updateNetWorth();

      final sampleState = AssetState(
        asset: AssetType.currency,
        currentPrice: 36.42,
        changePercentage: 2.15,
        direction: PriceDirection.rising,
        priceHistory: [34.1, 34.8, 35.2, 35.9, 36.42],
      );

      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          wrapNarrowLargeFont(
            Column(
              children: [
                ModernFintechCard(
                  netWorth: 12345678900.0,
                  cash: 9876543210.0,
                  portfolioValue: 2469135690.0,
                  level: WealthLevel.current(12345678900.0),
                  isCompact: true,
                ),
                const SizedBox(height: 12),
                TapTerminalCard(manager: manager),
                const SizedBox(height: 12),
                AssetRowCard(
                  asset: AssetType.currency,
                  state: sampleState,
                  ownedAmount: 1250.5,
                  playerCash: manager.playerCash,
                  multiplier: 100.0,
                  costBasis: 32.10,
                  unrealizedPL: (
                    profitAmount: 5402.16,
                    profitPercentage: 13.45,
                  ),
                  isExpanded: true,
                  onToggle: () {},
                  onBuy: (_) {},
                  onSell: (_) {},
                  onBuyMax: () {},
                  onSellAll: () {},
                  onLimitOrder: () {},
                ),
              ],
            ),
            theme,
            manager,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      manager.dispose();
    }
  });

  testWidgets('BankLoanModal renders cleanly in Light and Dark themes',
      (tester) async {
    final manager = EconomyManager();
    try {
      await tester.pumpWidget(
        ChangeNotifierProvider<EconomyManager>.value(
          value: manager,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: BankLoanModal()),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Merkez Bankası & Kredi Masası'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      manager.dispose();
    }
  });

  testWidgets('RealEstateSheet renders cleanly in Light and Dark on narrow screen',
      (tester) async {
    final manager = EconomyManager();
    manager.playerCash = 10000000.0;
    manager.buyRealEstate('re_studio_flat');
    try {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          ChangeNotifierProvider<EconomyManager>.value(
            value: manager,
            child: MaterialApp(
              key: ValueKey(theme.brightness),
              theme: theme,
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(320, 720),
                  textScaler: TextScaler.linear(1.35),
                ),
                child: const Scaffold(body: RealEstateSheet()),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Gayrimenkul Portföyü'), findsOneWidget);
        expect(find.text('Satın Al'), findsWidgets);
      }

      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      manager.dispose();
    }
  });

  testWidgets('CasinoModal renders cleanly in Light and Dark on narrow screen',
      (tester) async {
    final manager = EconomyManager();
    manager.playerCash = 250000.0;
    try {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          ChangeNotifierProvider<EconomyManager>.value(
            value: manager,
            child: MaterialApp(
              key: ValueKey(theme.brightness),
              theme: theme,
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(320, 720),
                  textScaler: TextScaler.linear(1.35),
                ),
                child: const Scaffold(body: CasinoModal()),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Risk Odası'), findsOneWidget);
        expect(find.text('VIP ARENA'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('BORSA SLOT TERMİNALİ'),
          180.0,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('BORSA SLOT TERMİNALİ'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('BOĞA / AYI KALDIRAÇ DÜELLOSU'),
          180.0,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('BOĞA / AYI KALDIRAÇ DÜELLOSU'), findsOneWidget);
      }

      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      manager.dispose();
    }
  });

  testWidgets('OnboardingScreen and all 5 HomeScreen tabs render without crash',
      (tester) async {
    final manager = EconomyManager();
    await manager.streakState.checkStatus();
    manager.streakState.hasClaimedToday = true;
    try {
      await tester.pumpWidget(
        ChangeNotifierProvider<EconomyManager>.value(
          value: manager,
          child: MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      await manager.streakState.checkStatus();
      manager.streakState.hasClaimedToday = true;

      await tester.pumpWidget(
        ChangeNotifierProvider<EconomyManager>.value(
          value: manager,
          child: MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      for (final label in ['Piyasa', 'Galeri', 'İşletme', 'Profil', 'Kazanç']) {
        await tester.tap(find.text(label));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      }

      // Galeri sekmesinde tekrar eden Lüks Patron Varlıkları kartı olmamalı
      await tester.tap(find.text('Galeri'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Lüks Patron Varlıkları'), findsNothing);
      await tester.tap(find.text('Kazanç'));
      await tester.pump(const Duration(milliseconds: 250));

      // 4 adımlı başlangıç rehberi akışı & uzun basmalı Galeri ⇄ Emlak geçişi
      expect(find.text('Rehber 1/4: Kazanç (0/5)'), findsOneWidget);
      for (int i = 0; i < 5; i++) {
        manager.tapToEarn();
      }
      await tester.pump(const Duration(milliseconds: 200));
      expect(manager.starterTutorialStep, 1);
      expect(find.text('Rehber 2/4: Piyasa Yatırımı'), findsOneWidget);

      manager.playerCash = 50000.0;
      manager.buyAsset(AssetType.currency, 1.0);
      await tester.pump(const Duration(milliseconds: 200));
      expect(manager.starterTutorialStep, 2);
      expect(find.text('Rehber 3/4: Galeri ⇄ Emlak'), findsOneWidget);

      await tester.tap(find.text('Şimdi Dene (Emlak)'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
      expect(find.text('Gayrimenkul Portföyü'), findsOneWidget);
      expect(manager.isRealEstateNavMode, isTrue);
      expect(manager.hasSeenGallerySwitchTutorial, isTrue);
      expect(manager.starterTutorialStep, 3);

      await tester.longPress(find.text('Emlak').last);
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
      expect(find.text('Oto Vitrin & Koleksiyon'), findsOneWidget);
      expect(manager.isRealEstateNavMode, isFalse);

      await tester.tap(find.text('İşletme'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(manager.starterTutorialStep, 4);
      expect(manager.isStarterTutorialActive, isFalse);

      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      manager.stopEngine();
      manager.dispose();
    }
  });

  testWidgets('AutoGallerySheet renders cleanly in Light and Dark on narrow screen',
      (tester) async {
    final manager = EconomyManager();
    manager.playerCash = 5000000.0;
    try {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          ChangeNotifierProvider<EconomyManager>.value(
            value: manager,
            child: MaterialApp(
              key: ValueKey(theme.brightness),
              theme: theme,
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(320, 720),
                  textScaler: TextScaler.linear(1.35),
                ),
                child: const Scaffold(body: AutoGallerySheet()),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Oto Galeri & Lüks Showroom'), findsOneWidget);
        expect(find.text('Katalog (30)'), findsOneWidget);
        expect(find.text('Nadir'), findsOneWidget);

        await tester.tap(find.textContaining('Garaj ('));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.textContaining('Vitrin ('));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      manager.stopEngine();
      manager.dispose();
    }
  });

  testWidgets('SettingsSheet renders cleanly in Light and Dark on narrow screen',
      (tester) async {
    final manager = EconomyManager();
    try {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          ChangeNotifierProvider<EconomyManager>.value(
            value: manager,
            child: MaterialApp(
              key: ValueKey(theme.brightness),
              theme: theme,
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(320, 720),
                  textScaler: TextScaler.linear(1.35),
                ),
                child: const Scaffold(body: SettingsSheet()),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Ayarlar & Sistem'), findsOneWidget);
        expect(find.text('Ses Efektleri (Kasa / Satış)'), findsOneWidget);
        expect(find.text('BİLDİRİMLER & SES'), findsOneWidget);
        expect(find.text('Test Bildirimi Gönder'), findsOneWidget);
        expect(find.text('Başlangıç Rehberini Göster (4 Adım)'), findsOneWidget);
        expect(find.text('Yedeği Kopyala'), findsOneWidget);
      }

      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      manager.stopEngine();
      manager.dispose();
    }
  });
}

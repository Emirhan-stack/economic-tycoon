import 'dart:math' as math;
import 'package:flutter/material.dart';

class _TierSeed {
  final double threshold;
  final String title;
  final double multiplier;
  final IconData icon;
  final String theme;
  final String perk;

  const _TierSeed(
    this.threshold,
    this.title,
    this.multiplier,
    this.icon,
    this.theme,
    this.perk,
  );
}

class WealthLevel {
  final int level;
  final String title;
  final double minThreshold;
  final double nextThreshold;
  final double tapMultiplier;
  final IconData badgeIcon;
  final String cardThemeName;
  final String perkDescription;

  const WealthLevel({
    required this.level,
    required this.title,
    required this.minThreshold,
    required this.nextThreshold,
    required this.tapMultiplier,
    required this.badgeIcon,
    required this.cardThemeName,
    required this.perkDescription,
  });

  int get maxClickLevelCap {
    switch (level) {
      case 1:
        return 30;
      case 2:
        return 75;
      case 3:
        return 150;
      case 4:
        return 260;
      case 5:
        return 420;
      case 6:
        return 650;
      case 7:
        return 950;
      case 8:
        return 1400;
      case 9:
        return 2000;
      case 10:
        return 3000;
      default:
        return 3000 + (level - 10) * 1000;
    }
  }

  static const List<_TierSeed> _predefinedTiers = [
    _TierSeed(0.0, 'Stajyer Çırak', 1.0, Icons.person_rounded, 'Mat Grafit',
        'Finans yolculuğunun ilk adımı'),
    _TierSeed(50000.0, 'Tüccar', 1.2, Icons.shopping_cart_rounded,
        'Zümrüt Yeşili', 'Tıklama gücü x1.2'),
    _TierSeed(120000.0, 'Girişimci', 1.4, Icons.work_rounded, 'Safir Kobalt',
        'Tıklama gücü x1.4'),
    _TierSeed(300000.0, 'Yatırımcı', 1.7, Icons.trending_up_rounded,
        'Kraliyet Moru', 'Tıklama gücü x1.7'),
    _TierSeed(750000.0, 'Fon Yöneticisi', 2.0, Icons.payments_rounded,
        'Siber Neon', 'Tıklama gücü x2.0'),
    _TierSeed(2000000.0, 'Holding Sahibi', 2.4, Icons.apartment_rounded,
        'Siber Altın', 'Tıklama gücü x2.4'),
    _TierSeed(5000000.0, 'Finans Baronu', 2.8, Icons.workspace_premium_rounded,
        'Alev Yakutu', 'Tıklama gücü x2.8'),
    _TierSeed(15000000.0, 'Piyasa Balinası', 3.3, Icons.verified_user_rounded,
        'Platin Elmas', 'Tıklama gücü x3.3'),
    _TierSeed(50000000.0, 'Merkez Bankası Ortağı', 3.8,
        Icons.account_balance_rounded, 'Kozmik Obsidiyen', 'Tıklama gücü x3.8'),
    _TierSeed(150000000.0, 'Küresel Titan', 4.5, Icons.public_rounded,
        'Holografik İris', 'Tıklama gücü x4.5'),
    _TierSeed(500000000.0, 'Kıta Hakimi', 5.2, Icons.language_rounded,
        'Kuvars Yeşili', 'Tıklama gücü x5.2'),
    _TierSeed(1500000000.0, 'Gezegen Efendisi', 6.0, Icons.travel_explore_rounded,
        'Magma Kırmızısı', 'Tıklama gücü x6.0'),
    _TierSeed(5000000000.0, 'Sistem Hükümdarı', 7.0, Icons.nights_stay_rounded,
        'Yıldız Tozu', 'Tıklama gücü x7.0'),
    _TierSeed(15000000000.0, 'Galaksi Lideri', 8.5, Icons.auto_awesome_rounded,
        'Gökada Mavisi', 'Tıklama gücü x8.5'),
    _TierSeed(50000000000.0, 'Evrensel Varlık', 10.0, Icons.all_inclusive_rounded,
        'Sonsuzluk Siyahı', 'Tıklama gücü x10.0'),
  ];

  static List<WealthLevel> get allTiers {
    return List.generate(_predefinedTiers.length, (index) {
      final item = _predefinedTiers[index];
      final next = index + 1 < _predefinedTiers.length
          ? _predefinedTiers[index + 1].threshold
          : item.threshold * 2.5;
      return WealthLevel(
        level: index + 1,
        title: item.title,
        minThreshold: item.threshold,
        nextThreshold: next,
        tapMultiplier: item.multiplier,
        badgeIcon: item.icon,
        cardThemeName: item.theme,
        perkDescription: item.perk,
      );
    });
  }

  static WealthLevel current(double netWorth) {
    final validWorth = math.max(0.0, netWorth);

    for (int i = _predefinedTiers.length - 1; i >= 0; i--) {
      final tier = _predefinedTiers[i];
      if (validWorth >= tier.threshold) {
        final double nextThreshold;
        if (i + 1 < _predefinedTiers.length) {
          nextThreshold = _predefinedTiers[i + 1].threshold;
        } else {
          // Son seviye üstü sonsuz döngü kontrolü
          double currentMin = tier.threshold;
          double currentNext = currentMin * 2.5;
          if (validWorth < currentNext) {
            nextThreshold = currentNext;
          } else {
            int currentLevel = _predefinedTiers.length;
            double currentMultiplier = tier.multiplier;
            while (validWorth >= currentNext) {
              currentLevel += 1;
              currentMin = currentNext;
              currentNext = currentMin * 2.5;
              currentMultiplier *= 1.5;
            }
            return WealthLevel(
              level: currentLevel,
              title: 'Sonsuz Titan Lv.$currentLevel',
              minThreshold: currentMin,
              nextThreshold: currentNext,
              tapMultiplier: currentMultiplier,
              badgeIcon: Icons.all_inclusive_rounded,
              cardThemeName: 'Kuantum Işıması',
              perkDescription:
                  'Tıklama gücü x${currentMultiplier.toStringAsFixed(1)} katına çıktı!',
            );
          }
        }

        return WealthLevel(
          level: i + 1,
          title: tier.title,
          minThreshold: tier.threshold,
          nextThreshold: nextThreshold,
          tapMultiplier: tier.multiplier,
          badgeIcon: tier.icon,
          cardThemeName: tier.theme,
          perkDescription: tier.perk,
        );
      }
    }

    final first = _predefinedTiers.first;
    return WealthLevel(
      level: 1,
      title: first.title,
      minThreshold: first.threshold,
      nextThreshold: _predefinedTiers[1].threshold,
      tapMultiplier: first.multiplier,
      badgeIcon: first.icon,
      cardThemeName: first.theme,
      perkDescription: first.perk,
    );
  }

  double progress(double netWorth) {
    if (nextThreshold <= minThreshold) return 1.0;
    final p = (netWorth - minThreshold) / (nextThreshold - minThreshold);
    return p.clamp(0.0, 1.0);
  }

  double remaining(double netWorth) => math.max(0.0, nextThreshold - netWorth);

  Color get themeAccentColor {
    switch (level) {
      case 1:
        return Colors.grey;
      case 2:
        return Colors.green;
      case 3:
        return Colors.blue;
      case 4:
        return Colors.purple;
      case 5:
        return Colors.orange;
      case 6:
        return Colors.amber;
      case 7:
        return Colors.red;
      case 8:
        return Colors.teal;
      case 9:
        return Colors.indigo;
      case 10:
        return Colors.pink;
      case 11:
        return Colors.tealAccent;
      case 12:
        return Colors.deepOrange;
      case 13:
        return Colors.cyan;
      case 14:
        return Colors.blueAccent;
      default:
        return Colors.deepPurpleAccent;
    }
  }

  List<Color> get cardGradientColors {
    switch (level) {
      case 1:
        return const [Color(0xFF2E3340), Color(0xFF14171F)];
      case 2:
        return const [Color(0xFF145938), Color(0xFF08291A)];
      case 3:
        return const [Color(0xFF14387A), Color(0xFF051438)];
      case 4:
        return const [Color(0xFF4D1F80), Color(0xFF1F0A3D)];
      case 5:
        return const [Color(0xFF6B3D14), Color(0xFF2E1405)];
      case 6:
        return const [Color(0xFF7A611F), Color(0xFF2E2408)];
      case 7:
        return const [Color(0xFF731424), Color(0xFF2E050A)];
      case 8:
        return const [Color(0xFF245973), Color(0xFF0A2638)];
      case 9:
        return const [Color(0xFF1F1442), Color(0xFF05030F)];
      case 10:
        return const [Color(0xFF47146B), Color(0xFF0D3359)];
      case 11:
        return const [Color(0xFF267359), Color(0xFF0D3326)];
      case 12:
        return const [Color(0xFF991A0D), Color(0xFF400503)];
      case 13:
        return const [Color(0xFF1A264D), Color(0xFF404D73)];
      case 14:
        return const [Color(0xFF0D0D33), Color(0xFF261A59)];
      default:
        return const [Color(0xFF0D0D0D), Color(0xFF261F2E)];
    }
  }
}

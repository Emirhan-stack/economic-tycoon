import 'package:flutter/material.dart';

enum LuxuryCategory {
  aviation('aviation'),
  maritime('maritime'),
  realEstate('realEstate'),
  island('island'),
  sports('sports'),
  space('space');

  final String rawValue;
  const LuxuryCategory(this.rawValue);

  String get title {
    switch (this) {
      case LuxuryCategory.aviation:
        return 'Havacılık';
      case LuxuryCategory.maritime:
        return 'Denizcilik';
      case LuxuryCategory.realEstate:
        return 'Tarihi Miras';
      case LuxuryCategory.island:
        return 'Özel Ada';
      case LuxuryCategory.sports:
        return 'Spor & Futbol';
      case LuxuryCategory.space:
        return 'Uzay Çağı';
    }
  }

  Color get badgeColor {
    switch (this) {
      case LuxuryCategory.aviation:
        return Colors.cyan;
      case LuxuryCategory.maritime:
        return Colors.blue;
      case LuxuryCategory.realEstate:
        return Colors.purpleAccent;
      case LuxuryCategory.island:
        return Colors.tealAccent;
      case LuxuryCategory.sports:
        return Colors.orange;
      case LuxuryCategory.space:
        return Colors.amber;
    }
  }
}

class LuxuryAsset {
  final String id;
  final String name;
  final LuxuryCategory category;
  final String emoji;
  final IconData icon;
  final double price;
  final int prestigeScore;
  final String subtitle;
  final String details;
  final String perkTitle;
  final String perkDescription;
  bool isPurchased;

  LuxuryAsset({
    required this.id,
    required this.name,
    required this.category,
    required this.emoji,
    required this.icon,
    required this.price,
    required this.prestigeScore,
    required this.subtitle,
    required this.details,
    required this.perkTitle,
    required this.perkDescription,
    this.isPurchased = false,
  });
}

class ForbesRankItem {
  final String id;
  final int rank;
  final String name;
  final String subtitle;
  final double netWorth;
  final bool isPlayer;
  final String initials;
  final int prestige;

  const ForbesRankItem({
    required this.id,
    required this.rank,
    required this.name,
    required this.subtitle,
    required this.netWorth,
    required this.isPlayer,
    required this.initials,
    required this.prestige,
  });
}

class _ForbesBenchmark {
  final String id;
  final String name;
  final String industry;
  final double netWorth;
  final String initials;
  final int prestige;

  const _ForbesBenchmark(
    this.id,
    this.name,
    this.industry,
    this.netWorth,
    this.initials,
    this.prestige,
  );

  static const List<_ForbesBenchmark> all = [
    _ForbesBenchmark('fg_1', 'İlan Mask', 'Tesla & SpaceX • Mars Kolonisi', 250000000000, 'İM', 350000),
    _ForbesBenchmark('fg_2', 'Bernard Arnaudo', 'LVMH Group • Lüks Moda', 200000000000, 'BA', 280000),
    _ForbesBenchmark('fg_3', 'Jeff Bazo', 'Amazon & Blue Origin • E-Ticaret', 175000000000, 'JB', 240000),
    _ForbesBenchmark('fg_4', 'Mark Zuckery', 'Meta Platforms • Sosyal Ağlar', 150000000000, 'MZ', 210000),
    _ForbesBenchmark('fg_5', 'Jensen Huango', 'Nvidia AI • GPU Çipleri', 125000000000, 'JH', 180000),
    _ForbesBenchmark('fg_6', 'Warren Buffo', 'Berkshire Group • Değer Yatırımı', 100000000000, 'WB', 150000),
    _ForbesBenchmark('fg_7', 'Bill Gato', 'Microsoft & Foundation • Yazılım', 85000000000, 'BG', 125000),
    _ForbesBenchmark('fg_8', 'Murat Bisküvioğlu', 'Yıldız & Godiva • Gıda Devi', 70000000000, 'MB', 100000),
    _ForbesBenchmark('fg_9', 'Amancio Ortego', 'Inditex Zara • Tekstil', 55000000000, 'AO', 85000),
    _ForbesBenchmark('fg_10', 'Rahmi Koçyiğit', 'Koçak Hanedanı • Sanayi', 42000000000, 'RK', 68000),
    _ForbesBenchmark('fg_11', 'Güler Sabriye', 'Sabriye Holding • Finans & Enerji', 32000000000, 'GS', 52000),
    _ForbesBenchmark('fg_12', 'Erman Ilıksu', 'Rönesans İttifakı • Müteahhitlik', 24000000000, 'Eİ', 40000),
    _ForbesBenchmark('fg_13', 'Ferit Şahinkaya', 'Doğuş Vizyon • Otel & Marina', 18000000000, 'FŞ', 30000),
    _ForbesBenchmark('fg_14', 'Hamdi Yoğurtçu', 'Çobani Global • Süt Lideri', 13000000000, 'HY', 22000),
    _ForbesBenchmark('fg_15', 'Selçuk Gökbayrak', 'Bayrak Savunma • İHA & Havacılık', 9000000000, 'SG', 16000),
    _ForbesBenchmark('fg_16', 'Acun Medyacı', 'Acun Medya • TV & Futbol', 5500000000, 'AM', 10000),
    _ForbesBenchmark('fg_17', 'Sam Altmann', 'OpenAI • Üretken Yapay Zeka', 3000000000, 'SA', 6000),
    _ForbesBenchmark('fg_18', 'Nevzat Siparişçi', 'Hızlı Teslimat • Melek Yatırım', 1200000000, 'NS', 2500),
    _ForbesBenchmark('fg_19', 'Genç Unicorn Meleği', 'Silikon Vadisi • Fintek SaaS', 350000000, 'GU', 800),
  ];
}

class LuxuryPrestigeState {
  List<LuxuryAsset> assets;

  LuxuryPrestigeState({List<LuxuryAsset>? assets})
      : assets = assets ?? defaultAssets();

  int get purchasedCount => assets.where((a) => a.isPurchased).length;

  int get totalPrestigeScore =>
      assets.where((a) => a.isPurchased).fold(0, (s, a) => s + a.prestigeScore);

  double get totalLuxuryAssetValue =>
      assets.where((a) => a.isPurchased).fold(0.0, (s, a) => s + a.price);

  ({bool success, double updatedCash}) buy(String assetId, double playerCash) {
    final idx = assets.indexWhere((a) => a.id == assetId);
    if (idx == -1) return (success: false, updatedCash: playerCash);
    final asset = assets[idx];
    if (asset.isPurchased || playerCash < asset.price) {
      return (success: false, updatedCash: playerCash);
    }
    asset.isPurchased = true;
    return (success: true, updatedCash: playerCash - asset.price);
  }

  int calculateForbesRank(double playerNetWorth) {
    for (int i = 0; i < _ForbesBenchmark.all.length; i++) {
      if (playerNetWorth >= _ForbesBenchmark.all[i].netWorth) return i + 1;
    }
    return _ForbesBenchmark.all.length + 1;
  }

  List<ForbesRankItem> generateForbesLeaderboard(
    double playerNetWorth, {
    String playerName = 'Siz (Holding Patronu)',
  }) {
    final list = <ForbesRankItem>[];
    bool playerInserted = false;
    int currentRank = 1;

    for (final b in _ForbesBenchmark.all) {
      if (!playerInserted && playerNetWorth >= b.netWorth) {
        list.add(ForbesRankItem(
          id: 'player_holding',
          rank: currentRank,
          name: playerName,
          subtitle: 'Holding Patronu & CEO',
          netWorth: playerNetWorth,
          isPlayer: true,
          initials: '👑',
          prestige: totalPrestigeScore,
        ));
        playerInserted = true;
        currentRank += 1;
      }
      list.add(ForbesRankItem(
        id: b.id,
        rank: currentRank,
        name: b.name,
        subtitle: b.industry,
        netWorth: b.netWorth,
        isPlayer: false,
        initials: b.initials,
        prestige: b.prestige,
      ));
      currentRank += 1;
    }

    if (!playerInserted) {
      list.add(ForbesRankItem(
        id: 'player_holding',
        rank: currentRank,
        name: playerName,
        subtitle: 'Holding Patronu & CEO',
        netWorth: playerNetWorth,
        isPlayer: true,
        initials: '👑',
        prestige: totalPrestigeScore,
      ));
    }
    return list;
  }

  Map<String, dynamic> toJson() => {
        'purchasedIds': [
          for (final a in assets)
            if (a.isPurchased) a.id,
        ],
      };

  factory LuxuryPrestigeState.fromJson(Map<String, dynamic> json) {
    final state = LuxuryPrestigeState();
    final ids = ((json['purchasedIds'] as List?) ?? []).cast<String>().toSet();
    for (final a in state.assets) {
      if (ids.contains(a.id)) a.isPurchased = true;
    }
    return state;
  }

  static List<LuxuryAsset> defaultAssets() => [
        LuxuryAsset(
          id: 'luxury_gulfstream_g700',
          name: 'Özel Jet (Gulfstream G700)',
          category: LuxuryCategory.aviation,
          emoji: '✈️',
          icon: Icons.flight_takeoff_rounded,
          price: 350000000.0,
          prestigeScore: 1500,
          subtitle: 'Mach 0.925 Kıtalararası Özel Jet',
          details:
              'Dünyanın en hızlı ve en lüks özel jeti. Özel yatak odası ve 19 kişilik ultra konforlu kabin.',
          perkTitle: 'VIP Mobilite',
          perkDescription:
              'C-Level yöneticilerle iş seyahatlerini prestij zirvesine taşır.',
        ),
        LuxuryAsset(
          id: 'luxury_super_yacht_90m',
          name: '90m Hibrit Mega Süperyat',
          category: LuxuryCategory.maritime,
          emoji: '🛥️',
          icon: Icons.directions_boat_rounded,
          price: 1200000000.0,
          prestigeScore: 4000,
          subtitle: 'Helikopter Pistli Hibrit Titan',
          details:
              'Sonsuzluk havuzu, denizaltı hangarı ve Michelin şef mutfağıyla Akdeniz\'in en görkemli süperyatı.',
          perkTitle: 'Mavi Vatan Prestiji',
          perkDescription:
              'Holdingin uluslararası denizcilik saygınlığına devasa statü kazandırır.',
        ),
        LuxuryAsset(
          id: 'luxury_bosphorus_mansion',
          name: 'Tarihi Boğaz Yalısı',
          category: LuxuryCategory.realEstate,
          emoji: '🏰',
          icon: Icons.villa_rounded,
          price: 3500000000.0,
          prestigeScore: 10000,
          subtitle: '140 Yıllık Erguvan Sahil Yalısı',
          details:
              'İstanbul Boğazı\'nın en kıymetli noktasında özel rıhtımlı tarihi yalı.',
          perkTitle: 'Hanedanlık Mirası',
          perkDescription:
              'Kuşaklar boyu sürecek kalıcı aristokratik holding saygınlığı sağlar.',
        ),
        LuxuryAsset(
          id: 'luxury_private_island',
          name: 'Ege Özel Cennet Adası',
          category: LuxuryCategory.island,
          emoji: '🏝️',
          icon: Icons.beach_access_rounded,
          price: 8000000000.0,
          prestigeScore: 22000,
          subtitle: 'Bağımsız Egemenlik & Doğa Cenneti',
          details:
              'Kendi elektrik ve su arıtma tesisine, 3 özel koya ve helikopter pistine sahip 120 dönümlük ada.',
          perkTitle: 'Küresel İzolasyon',
          perkDescription:
              'Dünya elitlerinin gıptayla baktığı en üst seviye statü.',
        ),
        LuxuryAsset(
          id: 'luxury_football_club',
          name: 'Süper Lig Futbol Kulübü',
          category: LuxuryCategory.sports,
          emoji: '⚽',
          icon: Icons.sports_soccer_rounded,
          price: 15000000000.0,
          prestigeScore: 45000,
          subtitle: 'Köklü Şampiyon Kulüp Başkanlığı',
          details:
              '50.000 kişilik stadyumu ve milyonlarca tutkulu taraftarıyla dev spor kulübü.',
          perkTitle: 'Halk Kahramanı & PR Devi',
          perkDescription:
              'Holdinginizin tüm işletmelerine halk sevgisi ve medya hakimiyeti katar.',
        ),
        LuxuryAsset(
          id: 'luxury_orbital_space_suite',
          name: 'Yörünge Uzay İstasyonu Süiti',
          category: LuxuryCategory.space,
          emoji: '🚀',
          icon: Icons.rocket_launch_rounded,
          price: 40000000000.0,
          prestigeScore: 100000,
          subtitle: 'Dünya Yörüngesinde Özel Yaşam',
          details:
              'Alçak dünya yörüngesinde yer alan özel modül. Dünyaya yukarıdan bakan tek patron siz olun.',
          perkTitle: 'Evrensel Titan',
          perkDescription:
              'İnsanlık tarihinin en vizyoner liderleri arasına adınızı kazır.',
        ),
      ];
}

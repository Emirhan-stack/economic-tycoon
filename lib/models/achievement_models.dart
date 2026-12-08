import 'dart:math';
import 'package:flutter/material.dart';

class CustomCardSkin {
  final String id;
  final String name;
  final String subtitle;
  final IconData badgeIcon;
  final String unlockRequirementText;
  bool isUnlocked;

  CustomCardSkin({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.badgeIcon,
    required this.unlockRequirementText,
    this.isUnlocked = false,
  });

  List<Color> get gradientColors {
    switch (id) {
      case 'skin_carbon_titanium':
        return const [Color(0xFF1F1F24), Color(0xFF0A0A0D)];
      case 'skin_cyber_gold':
        return const [Color(0xFFF2BF26), Color(0xFF1A1405)];
      case 'skin_midnight_royal':
        return const [Color(0xFF142659), Color(0xFF050A1F)];
      case 'skin_cosmic_nebula':
        return const [Color(0xFF591473), Color(0xFF140533)];
      case 'skin_emerald_centurion':
        return const [Color(0xFF145938), Color(0xFF051F0F)];
      default:
        return const [Color(0xFF111111), Color(0xFF333333)];
    }
  }

  Color get accentColor {
    switch (id) {
      case 'skin_carbon_titanium':
        return Colors.grey;
      case 'skin_cyber_gold':
        return Colors.amber;
      case 'skin_midnight_royal':
        return Colors.cyanAccent;
      case 'skin_cosmic_nebula':
        return Colors.pinkAccent;
      case 'skin_emerald_centurion':
        return Colors.greenAccent;
      default:
        return Colors.white;
    }
  }

  static List<CustomCardSkin> predefinedSkins() => [
        CustomCardSkin(
          id: 'skin_carbon_titanium',
          name: 'Karbon Fiber Titanyum',
          subtitle: 'Hafifletilmiş uzay mekiği alaşımı & mat karbon doku',
          badgeIcon: Icons.shield_rounded,
          unlockRequirementText: 'Kasada 1 Milyar TL nakit biriktir.',
        ),
        CustomCardSkin(
          id: 'skin_cyber_gold',
          name: 'Siberpunk Neon Altın',
          subtitle: '24 ayar altın elektrokaplama & neon sarı ışıma',
          badgeIcon: Icons.bolt_rounded,
          unlockRequirementText:
              'Showroom vitrinine 3 hiper egzotik araba yerleştir.',
        ),
        CustomCardSkin(
          id: 'skin_midnight_royal',
          name: 'Mat Gece Mavisi (Midnight)',
          subtitle: 'Kraliyet safir kristali & gizli diplomatik doku',
          badgeIcon: Icons.nights_stay_rounded,
          unlockRequirementText: 'Findeks kredi notunu 1600 puan üzerine çıkar.',
        ),
        CustomCardSkin(
          id: 'skin_cosmic_nebula',
          name: 'Kozmik Nebula Hologramı',
          subtitle: 'Samanyolu derinliklerinden kuantum mor yansıma',
          badgeIcon: Icons.auto_awesome_rounded,
          unlockRequirementText:
              'En az bir işletmeni Başkent & Finans Vadisi\'ne taşı.',
        ),
        CustomCardSkin(
          id: 'skin_emerald_centurion',
          name: 'Zümrüt Elit Centurion',
          subtitle: 'Elmas zümrüt bezeli, sınırsız prestij harcama limiti',
          badgeIcon: Icons.workspace_premium_rounded,
          unlockRequirementText:
              'Holding bünyesine en az 3 yönetici / CEO transfer et.',
        ),
      ];
}

class GameAchievement {
  final String id;
  final String title;
  final String descriptionText;
  final IconData icon;
  final String category;
  double currentProgress;
  final double targetProgress;
  bool isCompleted;
  final String? rewardSkinId;
  final String rewardDescription;

  GameAchievement({
    required this.id,
    required this.title,
    required this.descriptionText,
    required this.icon,
    required this.category,
    this.currentProgress = 0.0,
    required this.targetProgress,
    this.isCompleted = false,
    this.rewardSkinId,
    required this.rewardDescription,
  });

  double get progressPercent =>
      targetProgress <= 0 ? 1.0 : (currentProgress / targetProgress).clamp(0.0, 1.0);
}

class AchievementManager {
  AchievementManager();

  List<GameAchievement> achievements = defaultAchievements();
  List<CustomCardSkin> customSkins = CustomCardSkin.predefinedSkins();
  String? activeSkinId;

  static List<GameAchievement> defaultAchievements() => [
        GameAchievement(
          id: 'ach_billionaire_cash',
          title: 'İlk 1 Milyar TL Kasa',
          descriptionText: 'Banka ve cüzdanında 1 Milyar TL nakit biriktir.',
          icon: Icons.payments_rounded,
          category: 'Finans',
          targetProgress: 1000000000.0,
          rewardSkinId: 'skin_carbon_titanium',
          rewardDescription: 'Özel Karbon Fiber Titanyum Kart Kilidi Açılır',
        ),
        GameAchievement(
          id: 'ach_networth_baron',
          title: 'Finans Baronu Serveti',
          descriptionText:
              'Toplam şirket ve portföy servetinde 10 Milyar TL\'ye ulaş.',
          icon: Icons.trending_up_rounded,
          category: 'Finans',
          targetProgress: 10000000000.0,
          rewardDescription: '+%20 Kalıcı Tıklama Çarpanı',
        ),
        GameAchievement(
          id: 'ach_hyper_fleet',
          title: 'Süper Spor Koleksiyoneri',
          descriptionText: 'Showroom vitrinine 3 adet Hiper Egzotik araç koy.',
          icon: Icons.electric_car_rounded,
          category: 'Galeri',
          targetProgress: 3.0,
          rewardSkinId: 'skin_cyber_gold',
          rewardDescription: 'Özel Siberpunk Neon Altın Kart Kilidi Açılır',
        ),
        GameAchievement(
          id: 'ach_auction_winner',
          title: 'Müzayede Şampiyonu',
          descriptionText:
              'Canlı açık artırma arenasından en az 1 efsanevi araç kazan.',
          icon: Icons.gavel_rounded,
          category: 'Galeri',
          targetProgress: 1.0,
          rewardDescription: 'Açık Artırma Komisyonunda %50 İndirim',
        ),
        GameAchievement(
          id: 'ach_barn_discoverer',
          title: 'Hurdalık Kaşifi',
          descriptionText:
              'Gizli ahır ve hurdalık keşfi yaparak terk edilmiş araç bul.',
          icon: Icons.manage_search_rounded,
          category: 'Galeri',
          targetProgress: 1.0,
          rewardDescription: 'Tüm Restorasyon Sürelerinde -%30 İndirim',
        ),
        GameAchievement(
          id: 'ach_credit_elite',
          title: 'Findeks Elit Patronu',
          descriptionText: 'Findeks kredi notunu 1600 puan üzerine çıkar.',
          icon: Icons.stars_rounded,
          category: 'Bankacılık',
          targetProgress: 1600.0,
          rewardSkinId: 'skin_midnight_royal',
          rewardDescription: 'Özel Mat Gece Mavisi Kart Kilidi Açılır',
        ),
        GameAchievement(
          id: 'ach_loan_payoff',
          title: 'Borçsuz & Tertemiz',
          descriptionText:
              'En az bir banka kredisini erken kapatarak borcunu sıfırla.',
          icon: Icons.check_circle_rounded,
          category: 'Bankacılık',
          targetProgress: 1.0,
          rewardDescription: 'Bankalardan Alınabilecek Kredi Tavanı +%50 Artar',
        ),
        GameAchievement(
          id: 'ach_capital_plaza',
          title: 'Başkent Vadisi Plazası',
          descriptionText:
              'Herhangi bir işletmeni Başkent & Finans Vadisi\'ne taşı.',
          icon: Icons.account_balance_rounded,
          category: 'Şirketler',
          targetProgress: 1.0,
          rewardSkinId: 'skin_cosmic_nebula',
          rewardDescription: 'Özel Kozmik Nebula Hologram Kartı Açılır',
        ),
        GameAchievement(
          id: 'ach_exec_board',
          title: 'Yönetim Kurulu Masası',
          descriptionText:
              'Holding bünyesine 3 farklı profesyonel yönetici/CEO transfer et.',
          icon: Icons.groups_rounded,
          category: 'Şirketler',
          targetProgress: 3.0,
          rewardSkinId: 'skin_emerald_centurion',
          rewardDescription: 'Özel Zümrüt Elit Centurion Kartı Açılır',
        ),
      ];

  List<GameAchievement> evaluate({
    required double cash,
    required double netWorth,
    required int creditScore,
    required int hyperCarsInShowroom,
    required int auctionWins,
    required int barnFinds,
    required int capitalPlazaBusinesses,
    required int hiredExecutivesCount,
    required int loansPaidEarlyCount,
  }) {
    final freshlyCompleted = <GameAchievement>[];

    for (final ach in achievements) {
      if (ach.isCompleted) continue;

      double currentVal = 0.0;
      switch (ach.id) {
        case 'ach_billionaire_cash':
          currentVal = cash;
          break;
        case 'ach_networth_baron':
          currentVal = netWorth;
          break;
        case 'ach_hyper_fleet':
          currentVal = hyperCarsInShowroom.toDouble();
          break;
        case 'ach_auction_winner':
          currentVal = auctionWins.toDouble();
          break;
        case 'ach_barn_discoverer':
          currentVal = barnFinds.toDouble();
          break;
        case 'ach_credit_elite':
          currentVal = creditScore.toDouble();
          break;
        case 'ach_loan_payoff':
          currentVal = loansPaidEarlyCount.toDouble();
          break;
        case 'ach_capital_plaza':
          currentVal = capitalPlazaBusinesses.toDouble();
          break;
        case 'ach_exec_board':
          currentVal = hiredExecutivesCount.toDouble();
          break;
      }

      ach.currentProgress = max(ach.currentProgress, currentVal);
      if (ach.currentProgress >= ach.targetProgress) {
        ach.isCompleted = true;
        freshlyCompleted.add(ach);
        if (ach.rewardSkinId != null) {
          unlockSkin(ach.rewardSkinId!);
        }
      }
    }

    return freshlyCompleted;
  }

  void unlockSkin(String skinId) {
    for (final skin in customSkins) {
      if (skin.id == skinId) skin.isUnlocked = true;
    }
  }

  CustomCardSkin? get activeCustomSkin {
    if (activeSkinId == null) return null;
    for (final s in customSkins) {
      if (s.id == activeSkinId && s.isUnlocked) return s;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'activeSkinId': activeSkinId,
        'completedIds': [
          for (final a in achievements)
            if (a.isCompleted) a.id,
        ],
        'unlockedSkinIds': [
          for (final s in customSkins)
            if (s.isUnlocked) s.id,
        ],
      };

  factory AchievementManager.fromJson(Map<String, dynamic> json) {
    final mgr = AchievementManager();
    mgr.activeSkinId = json['activeSkinId'] as String?;
    final completed =
        ((json['completedIds'] as List?) ?? []).cast<String>().toSet();
    final unlockedSkins =
        ((json['unlockedSkinIds'] as List?) ?? []).cast<String>().toSet();

    for (final a in mgr.achievements) {
      if (completed.contains(a.id)) {
        a.isCompleted = true;
        a.currentProgress = a.targetProgress;
      }
    }
    for (final s in mgr.customSkins) {
      if (unlockedSkins.contains(s.id)) s.isUnlocked = true;
    }
    return mgr;
  }
}

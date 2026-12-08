import 'dart:math';
import 'package:flutter/material.dart';
import 'asset_type.dart';

class MarketNewsEvent {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final DateTime timestamp;
  final Map<AssetType, double> impacts;

  MarketNewsEvent({
    required this.title,
    required this.description,
    required this.icon,
    required this.impacts,
    DateTime? timestamp,
  })  : id = '${DateTime.now().microsecondsSinceEpoch}',
        timestamp = timestamp ?? DateTime.now();

  static MarketNewsEvent generateRandom(Random rng) {
    final templates = <MarketNewsEvent Function()>[
      () => MarketNewsEvent(
            title: 'Yapay Zeka Devinde Beklenmedik Kriz',
            description:
                'Teknoloji devinin çöküşü teknoloji hisselerinde panik satışlarını tetikledi.',
            icon: Icons.warning_amber_rounded,
            impacts: {
              AssetType.stock: -0.22,
              AssetType.currency: 0.05,
              AssetType.gold: 0.04,
            },
          ),
      () => MarketNewsEvent(
            title: 'Dev Altın ve Doğalgaz Rezervi Keşfedildi',
            description:
                'Ekonomik bağımsızlık hamlesiyle fonlar ve enerji hisseleri sıçradı.',
            icon: Icons.auto_awesome_rounded,
            impacts: {
              AssetType.currency: -0.08,
              AssetType.stockEnergy: 0.20,
              AssetType.gold: -0.05,
              AssetType.fund: 0.12,
            },
          ),
      () => MarketNewsEvent(
            title: 'Konut Kredisi Faizleri Tarihi Dipte',
            description:
                'Kamu bankalarının tarihi teşvik paketi sonrası gayrimenkul ve banka hisseleri hareketlendi.',
            icon: Icons.home_rounded,
            impacts: {
              AssetType.realEstate: 0.18,
              AssetType.stockBank: 0.14,
            },
          ),
      () => MarketNewsEvent(
            title: 'Merkez Bankası Sürpriz Faiz Artışı Açıkladı',
            description:
                'Para politikasındaki sıkılaşma kuru frenlerken borsada sağlıklı düzeltme getirdi.',
            icon: Icons.account_balance_rounded,
            impacts: {
              AssetType.currency: -0.08,
              AssetType.eur: -0.08,
              AssetType.stock: -0.12,
              AssetType.fundDividend: 0.08,
            },
          ),
      () => MarketNewsEvent(
            title: 'Merkez Bankası Sürpriz Faiz İndirimi Yaptı',
            description:
                'Politika faizindeki indirim sonrası döviz kurları ve altın hızla değer kazandı.',
            icon: Icons.trending_up_rounded,
            impacts: {
              AssetType.currency: 0.05,
              AssetType.eur: 0.045,
              AssetType.gold: 0.04,
            },
          ),
      () => MarketNewsEvent(
            title: 'Küresel Jeopolitik Gerilim Tırmanıyor',
            description:
                'Bölgesel gerilimler güvenli liman talebini artırarak döviz ve altını sıçrattı.',
            icon: Icons.shield_rounded,
            impacts: {
              AssetType.gold: 0.06,
              AssetType.currency: 0.045,
              AssetType.eur: 0.035,
            },
          ),
    ];

    return templates[rng.nextInt(templates.length)]();
  }
}

class ParodyPost {
  final String id;
  final String authorName;
  final String handle;
  final IconData avatarIcon;
  final String roleBadge;
  final String content;
  final String timeAgo;
  final Map<AssetType, double> impacts;
  final String impactSummary;

  ParodyPost({
    required this.authorName,
    required this.handle,
    required this.avatarIcon,
    required this.roleBadge,
    required this.content,
    this.timeAgo = 'Şimdi',
    required this.impacts,
    required this.impactSummary,
  }) : id = '${DateTime.now().microsecondsSinceEpoch}_${authorName.hashCode}';

  static ParodyPost generateRandom(Random rng) {
    final pool = <ParodyPost Function()>[
      () => ParodyPost(
            authorName: 'Elvan Mask',
            handle: '@elvanmask',
            avatarIcon: Icons.rocket_launch_rounded,
            roleBadge: 'Teknoloji Milyarderi',
            content:
                'NovaTech yapay zeka çiplerini Mars uydusuna bağlıyoruz. Aya çıkıyoruz!',
            impacts: {
              AssetType.stock: 0.25,
              AssetType.fundTech: 0.14,
            },
            impactSummary: 'NovaTech %+25 | Teknoloji Fonu %+14',
          ),
      () => ParodyPost(
            authorName: 'Elvan Mask',
            handle: '@elvanmask',
            avatarIcon: Icons.rocket_launch_rounded,
            roleBadge: 'Teknoloji Milyarderi',
            content:
                'Gayrimenkul demode, yarın tüm emlaklarımı satıp likit fonlara geçiyorum.',
            impacts: {
              AssetType.realEstate: -0.12,
              AssetType.fund: 0.14,
            },
            impactSummary: 'Emlak %-12 | Fon %+14',
          ),
      () => ParodyPost(
            authorName: 'Donald Trumpet',
            handle: '@donaldtrumpet',
            avatarIcon: Icons.apartment_rounded,
            roleBadge: 'Eski Başkan & Emlak Kralı',
            content:
                'Tüm yabancı mallara %150 gümrük vergisi! İnşaat ve emlak sektörü patlayacak, inanın bana!',
            impacts: {
              AssetType.realEstate: 0.22,
              AssetType.currency: 0.08,
              AssetType.gold: 0.10,
            },
            impactSummary: 'Emlak %+22 | Dolar %+8 | Altın %+10',
          ),
      () => ParodyPost(
            authorName: 'Jorj Powell',
            handle: '@fed_powell',
            avatarIcon: Icons.account_balance_rounded,
            roleBadge: 'Merkez Bankası Başkanı',
            content:
                'Enflasyon inatçı çıktı. Politika faizini sürpriz bir kararla +300 baz puan artırdık.',
            impacts: {
              AssetType.stock: -0.18,
              AssetType.currency: -0.08,
              AssetType.fundDividend: 0.12,
            },
            impactSummary: 'NovaTech %-18 | Dolar %-8 | Temettü Fonu %+12',
          ),
      () => ParodyPost(
            authorName: 'Jorj Powell',
            handle: '@fed_powell',
            avatarIcon: Icons.account_balance_rounded,
            roleBadge: 'Merkez Bankası Başkanı',
            content:
                'Piyasaları canlandırmak için politika faizini 250 baz puan indirdik. Kurlar hareketlendi!',
            impacts: {
              AssetType.currency: 0.05,
              AssetType.eur: 0.045,
              AssetType.gold: 0.04,
            },
            impactSummary: 'Dolar %+5 | Euro %+4.5 | Altın %+4',
          ),
      () => ParodyPost(
            authorName: 'Küresel Finans Masası',
            handle: '@global_finans',
            avatarIcon: Icons.public_rounded,
            roleBadge: 'Jeopolitik Analiz',
            content:
                'Bölgesel gerilimler tırmanıyor! Yatırımcılar güvenli liman olarak Dolar ve Altın\'a sığınıyor.',
            impacts: {
              AssetType.gold: 0.06,
              AssetType.currency: 0.045,
              AssetType.eur: 0.035,
            },
            impactSummary: 'Altın %+6 | Dolar %+4.5 | Euro %+3.5',
          ),
      () => ParodyPost(
            authorName: 'Warren Buffeti',
            handle: '@omaha_kahini',
            avatarIcon: Icons.verified_rounded,
            roleBadge: 'Kahin Yatırımcı',
            content:
                'Başkaları korkarken biz fon sepetimizi ikiye katladık. Uzun vade her zaman kazanır.',
            impacts: {
              AssetType.fundDividend: 0.18,
              AssetType.stockEnergy: 0.12,
              AssetType.stockBank: 0.08,
            },
            impactSummary: 'Temettü %+18 | Enerji %+12 | Banka %+8',
          ),
    ];

    return pool[rng.nextInt(pool.length)]();
  }
}

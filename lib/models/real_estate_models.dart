import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'market_trend.dart';

enum PropertyCategory {
  residential('residential'),
  commercial('commercial'),
  tourism('tourism'),
  mega('mega');

  final String rawValue;
  const PropertyCategory(this.rawValue);

  static PropertyCategory fromRaw(String? raw) {
    for (final c in PropertyCategory.values) {
      if (c.rawValue == raw) return c;
    }
    return PropertyCategory.residential;
  }

  String get title {
    switch (this) {
      case PropertyCategory.residential:
        return 'Konut';
      case PropertyCategory.commercial:
        return 'Ticari';
      case PropertyCategory.tourism:
        return 'Turizm';
      case PropertyCategory.mega:
        return 'Mega';
    }
  }

  IconData get icon {
    switch (this) {
      case PropertyCategory.residential:
        return Icons.home_work_rounded;
      case PropertyCategory.commercial:
        return Icons.storefront_rounded;
      case PropertyCategory.tourism:
        return Icons.beach_access_rounded;
      case PropertyCategory.mega:
        return Icons.location_city_rounded;
    }
  }
}

enum TenantStrategy {
  corporate('corporate'),
  shortTerm('short_term');

  final String rawValue;
  const TenantStrategy(this.rawValue);

  static TenantStrategy fromRaw(String? raw) {
    for (final s in TenantStrategy.values) {
      if (s.rawValue == raw) return s;
    }
    return TenantStrategy.corporate;
  }

  String get title {
    switch (this) {
      case TenantStrategy.corporate:
        return 'Kurumsal Kontrat';
      case TenantStrategy.shortTerm:
        return 'Kısa Dönem / Turistik';
    }
  }

  String get subtitle {
    switch (this) {
      case TenantStrategy.corporate:
        return 'Düşük risk • %96–%100 sabit doluluk';
      case TenantStrategy.shortTerm:
        return '+%35 kira potansiyeli • Piyasaya duyarlı doluluk';
    }
  }

  double get rentMultiplier {
    switch (this) {
      case TenantStrategy.corporate:
        return 1.0;
      case TenantStrategy.shortTerm:
        return 1.35;
    }
  }

  double get minOccupancy {
    switch (this) {
      case TenantStrategy.corporate:
        return 0.96;
      case TenantStrategy.shortTerm:
        return 0.62;
    }
  }
}

class RealEstateProperty {
  static const int maxRenovationLevel = 3;

  final String id;
  final String name;
  final String subtitle;
  final String imageAsset;
  final PropertyCategory category;
  final double basePrice;
  final double baseHourlyRent;
  final int maxUnits;

  int ownedUnits;
  int renovationLevel;
  TenantStrategy tenantStrategy;
  double marketMultiplier;
  double occupancyRate;
  double totalRentCollected;

  RealEstateProperty({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.imageAsset,
    required this.category,
    required this.basePrice,
    required this.baseHourlyRent,
    required this.maxUnits,
    this.ownedUnits = 0,
    this.renovationLevel = 0,
    this.tenantStrategy = TenantStrategy.corporate,
    this.marketMultiplier = 1.0,
    this.occupancyRate = 0.98,
    this.totalRentCollected = 0.0,
  });

  bool get isOwned => ownedUnits > 0;
  bool get canBuyMore => ownedUnits < maxUnits;
  bool get canRenovate => isOwned && renovationLevel < maxRenovationLevel;

  String get renovationLabel {
    switch (renovationLevel) {
      case 0:
        return 'Standart';
      case 1:
        return 'Akıllı Bina';
      case 2:
        return 'Lüks & GES';
      default:
        return 'LEED Platin';
    }
  }

  String get nextRenovationLabel {
    switch (renovationLevel) {
      case 0:
        return 'Akıllı Bina & İç Dekorasyon';
      case 1:
        return 'Lüks Konsept & Güneş Enerjisi';
      case 2:
        return 'LEED Platin Yeşil Sertifika';
      default:
        return 'Tamamlandı';
    }
  }

  double get renovationRentBonus => 1.0 + (renovationLevel * 0.25);

  double get renovationValueBonus => 1.0 + (renovationLevel * 0.16);

  double effectiveBuyPrice({double discountRate = 0.0}) {
    final safeDiscount = discountRate.clamp(0.0, 0.35);
    return basePrice * marketMultiplier * (1.0 - safeDiscount);
  }

  double get unitAppraisalValue =>
      basePrice * marketMultiplier * renovationValueBonus;

  double get totalPortfolioValue => ownedUnits * unitAppraisalValue;

  double get valueChangePercent =>
      ((unitAppraisalValue / basePrice) - 1.0) * 100.0;

  double renovationCost({double discountRate = 0.0}) {
    if (!canRenovate) return 0.0;
    final safeDiscount = discountRate.clamp(0.0, 0.35);
    final unitsFactor = math.max(1, ownedUnits);
    final tierMultiplier = 0.22 + (renovationLevel * 0.14);
    return basePrice * unitsFactor * tierMultiplier * (1.0 - safeDiscount);
  }

  double get hourlyRent {
    if (ownedUnits <= 0) return 0.0;
    return ownedUnits *
        baseHourlyRent *
        renovationRentBonus *
        tenantStrategy.rentMultiplier *
        occupancyRate;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownedUnits': ownedUnits,
        'renovationLevel': renovationLevel,
        'tenantStrategy': tenantStrategy.rawValue,
        'marketMultiplier': marketMultiplier,
        'occupancyRate': occupancyRate,
        'totalRentCollected': totalRentCollected,
      };

  void applySavedState(Map<String, dynamic> json) {
    ownedUnits =
        ((json['ownedUnits'] as num?)?.toInt() ?? 0).clamp(0, maxUnits);
    renovationLevel = ((json['renovationLevel'] as num?)?.toInt() ?? 0)
        .clamp(0, maxRenovationLevel);
    tenantStrategy = TenantStrategy.fromRaw(json['tenantStrategy'] as String?);
    marketMultiplier =
        ((json['marketMultiplier'] as num?)?.toDouble() ?? 1.0).clamp(0.75, 1.75);
    occupancyRate =
        ((json['occupancyRate'] as num?)?.toDouble() ?? 0.98).clamp(0.55, 1.0);
    totalRentCollected =
        math.max(0.0, (json['totalRentCollected'] as num?)?.toDouble() ?? 0.0);
  }
}

class RealEstateState {
  List<RealEstateProperty> properties;

  RealEstateState({List<RealEstateProperty>? properties})
      : properties = properties ?? defaultProperties();

  double get totalPortfolioValue =>
      properties.fold(0.0, (sum, p) => sum + p.totalPortfolioValue);

  double get totalHourlyRent =>
      properties.fold(0.0, (sum, p) => sum + p.hourlyRent);

  int get totalOwnedUnits =>
      properties.fold(0, (sum, p) => sum + p.ownedUnits);

  int get ownedPropertyTypeCount =>
      properties.where((p) => p.isOwned).length;

  double get averageOccupancy {
    final owned = properties.where((p) => p.isOwned).toList();
    if (owned.isEmpty) return 1.0;
    final total = owned.fold(0.0, (sum, p) => sum + p.occupancyRate);
    return total / owned.length;
  }

  static double constructionDiscountRate(int constructionBusinessLevel) {
    if (constructionBusinessLevel <= 0) return 0.0;
    return math.min(0.20, 0.08 + (constructionBusinessLevel - 1) * 0.02);
  }

  RealEstateProperty? findById(String id) {
    for (final p in properties) {
      if (p.id == id) return p;
    }
    return null;
  }

  ({bool success, String message, double cost, RealEstateProperty? property})
      buyUnit(
    String propertyId,
    double playerCash, {
    double discountRate = 0.0,
  }) {
    final prop = findById(propertyId);
    if (prop == null) {
      return (
        success: false,
        message: 'Mülk bulunamadı.',
        cost: 0.0,
        property: null,
      );
    }
    if (!prop.canBuyMore) {
      return (
        success: false,
        message: '${prop.name} maksimum adet sınırına (${prop.maxUnits}) ulaştı.',
        cost: 0.0,
        property: prop,
      );
    }
    final price = prop.effectiveBuyPrice(discountRate: discountRate);
    if (playerCash < price) {
      return (
        success: false,
        message: 'Bu mülk için yeterli nakdiniz bulunmuyor.',
        cost: price,
        property: prop,
      );
    }
    prop.ownedUnits += 1;
    return (
      success: true,
      message: '${prop.name} portföye eklendi!',
      cost: price,
      property: prop,
    );
  }

  ({bool success, String message, double proceeds, RealEstateProperty? property})
      sellUnit(String propertyId) {
    final prop = findById(propertyId);
    if (prop == null || !prop.isOwned) {
      return (
        success: false,
        message: 'Satılacak mülk bulunamadı.',
        proceeds: 0.0,
        property: prop,
      );
    }
    final saleValue = prop.unitAppraisalValue;
    prop.ownedUnits -= 1;
    if (prop.ownedUnits == 0) {
      prop.renovationLevel = 0;
    }
    return (
      success: true,
      message: '1 adet ${prop.name} satıldı.',
      proceeds: saleValue,
      property: prop,
    );
  }

  ({bool success, String message, double cost, RealEstateProperty? property})
      upgradeRenovation(
    String propertyId,
    double playerCash, {
    double discountRate = 0.0,
  }) {
    final prop = findById(propertyId);
    if (prop == null || !prop.isOwned) {
      return (
        success: false,
        message: 'Tadilat için önce bu mülke sahip olmalısınız.',
        cost: 0.0,
        property: prop,
      );
    }
    if (!prop.canRenovate) {
      return (
        success: false,
        message: 'Mülk en yüksek tadilat seviyesine ulaştı.',
        cost: 0.0,
        property: prop,
      );
    }
    final cost = prop.renovationCost(discountRate: discountRate);
    if (playerCash < cost) {
      return (
        success: false,
        message: 'Tadilat maliyeti için nakdiniz yetersiz.',
        cost: cost,
        property: prop,
      );
    }
    prop.renovationLevel += 1;
    return (
      success: true,
      message: '${prop.name} (${prop.renovationLabel}) seviyesine yükseltildi!',
      cost: cost,
      property: prop,
    );
  }

  bool setTenantStrategy(String propertyId, TenantStrategy strategy) {
    final prop = findById(propertyId);
    if (prop == null) return false;
    prop.tenantStrategy = strategy;
    if (strategy == TenantStrategy.corporate) {
      prop.occupancyRate = math.max(prop.occupancyRate, strategy.minOccupancy);
    } else {
      prop.occupancyRate = prop.occupancyRate.clamp(strategy.minOccupancy, 1.0);
    }
    return true;
  }

  void tickMarket(MarketTrend trend, math.Random rng) {
    final double trendBias;
    final double occupancyTarget;
    switch (trend) {
      case MarketTrend.bull:
        trendBias = 0.0045;
        occupancyTarget = 0.96;
      case MarketTrend.bear:
        trendBias = -0.0035;
        occupancyTarget = 0.72;
      case MarketTrend.stagnation:
        // Reel gayrimenkul varlıkları enflasyon/durgunlukta değer korur
        trendBias = 0.0020;
        occupancyTarget = 0.84;
      case MarketTrend.neutral:
        trendBias = 0.0010;
        occupancyTarget = 0.90;
    }

    for (final prop in properties) {
      final noise = (rng.nextDouble() - 0.48) * 0.012;
      prop.marketMultiplier =
          (prop.marketMultiplier * (1.0 + trendBias + noise)).clamp(0.80, 1.65);

      if (prop.tenantStrategy == TenantStrategy.corporate) {
        final target = math.max(0.96, occupancyTarget);
        prop.occupancyRate =
            (prop.occupancyRate * 0.7 + target * 0.3).clamp(0.96, 1.0);
      } else {
        final occNoise = (rng.nextDouble() - 0.5) * 0.06;
        prop.occupancyRate = (prop.occupancyRate * 0.65 +
                (occupancyTarget + occNoise) * 0.35)
            .clamp(TenantStrategy.shortTerm.minOccupancy, 1.0);
      }
    }
  }

  Map<String, dynamic> toJson() => {
        'properties': properties.map((p) => p.toJson()).toList(),
      };

  factory RealEstateState.fromJson(Map<String, dynamic> json) {
    final state = RealEstateState();
    final savedList = (json['properties'] as List?) ?? [];
    for (final item in savedList) {
      if (item is Map<String, dynamic>) {
        final id = item['id'] as String?;
        if (id != null) {
          state.findById(id)?.applySavedState(item);
        }
      }
    }
    return state;
  }

  static List<RealEstateProperty> defaultProperties() => [
        RealEstateProperty(
          id: 're_studio_flat',
          name: '1+1 Stüdyo Daire',
          subtitle: 'Üniversite & Metro Yakını Başlangıç Konutu',
          imageAsset: 'assets/images/re_studio_flat.png',
          category: PropertyCategory.residential,
          basePrice: 450000.0,
          baseHourlyRent: 12500.0,
          maxUnits: 12,
        ),
        RealEstateProperty(
          id: 're_street_shop',
          name: 'Cadde Köşe Dükkan',
          subtitle: 'Yüksek Yaya Trafikli Perakende Mağaza',
          imageAsset: 'assets/images/re_street_shop.png',
          category: PropertyCategory.commercial,
          basePrice: 1850000.0,
          baseHourlyRent: 52000.0,
          maxUnits: 8,
        ),
        RealEstateProperty(
          id: 're_city_residence',
          name: 'Merkez Lüks Rezidans',
          subtitle: 'Güvenlikli & Teraslı Şehir Kulesi Dairesi',
          imageAsset: 'assets/images/re_city_residence.png',
          category: PropertyCategory.residential,
          basePrice: 6500000.0,
          baseHourlyRent: 185000.0,
          maxUnits: 8,
        ),
        RealEstateProperty(
          id: 're_detached_villa',
          name: 'Havuzlu Müstakil Villa',
          subtitle: 'Özel Peyzajlı ve Sonsuzluk Havuzlu Yaşam',
          imageAsset: 'assets/images/re_detached_villa.png',
          category: PropertyCategory.residential,
          basePrice: 24000000.0,
          baseHourlyRent: 690000.0,
          maxUnits: 5,
        ),
        RealEstateProperty(
          id: 're_office_floor',
          name: 'Plaza Ofis Katı',
          subtitle: 'Kurumsal Şirketlere Kiralanan Tam Kat Ofis',
          imageAsset: 'assets/images/re_office_floor.png',
          category: PropertyCategory.commercial,
          basePrice: 75000000.0,
          baseHourlyRent: 2150000.0,
          maxUnits: 6,
        ),
        RealEstateProperty(
          id: 're_boutique_hotel',
          name: 'Akdeniz Butik Otel',
          subtitle: 'Taş Mimarili & Pergola Teraslı Turizm Tesisi',
          imageAsset: 'assets/images/re_boutique_hotel.png',
          category: PropertyCategory.tourism,
          basePrice: 220000000.0,
          baseHourlyRent: 6400000.0,
          maxUnits: 4,
        ),
        RealEstateProperty(
          id: 're_shopping_mall',
          name: 'Modern AVM Merkezi',
          subtitle: 'Cam Atriyumlu Bölgesel Ticaret Kompleksi',
          imageAsset: 'assets/images/re_shopping_mall.png',
          category: PropertyCategory.commercial,
          basePrice: 750000000.0,
          baseHourlyRent: 22000000.0,
          maxUnits: 3,
        ),
        RealEstateProperty(
          id: 're_coastal_resort',
          name: 'Sahil Resort & Marina',
          subtitle: 'Özel İskeleli ve Yat Bağlamalı Tatil Köyü',
          imageAsset: 'assets/images/re_coastal_resort.png',
          category: PropertyCategory.tourism,
          basePrice: 2400000000.0,
          baseHourlyRent: 72000000.0,
          maxUnits: 2,
        ),
        RealEstateProperty(
          id: 're_skyscraper',
          name: 'Finans Merkezi Gökdeleni',
          subtitle: 'Dikey Bahçeli İkonik Küresel Holding Kulesi',
          imageAsset: 'assets/images/re_skyscraper.png',
          category: PropertyCategory.mega,
          basePrice: 8500000000.0,
          baseHourlyRent: 260000000.0,
          maxUnits: 2,
        ),
      ];
}

import 'dart:math';
import 'package:flutter/material.dart';

enum CarClass {
  economy('economy'),
  electric('electric'),
  suv4x4('suv_4x4'),
  classicRetro('classic_retro'),
  jdmStreet('jdm_street'),
  ultraLuxury('ultra_luxury'),
  superSport('super_sport'),
  hyperExotic('hyper_exotic');

  final String rawValue;
  const CarClass(this.rawValue);

  static CarClass fromRaw(String? raw) {
    if (raw == 'italian_super') return CarClass.superSport;
    for (final c in CarClass.values) {
      if (c.rawValue == raw) return c;
    }
    return CarClass.economy;
  }

  String get title {
    switch (this) {
      case CarClass.economy:
        return 'Ekonomik & Şehir';
      case CarClass.electric:
        return 'Elektrikli & EV';
      case CarClass.suv4x4:
        return 'Jeep & 4x4 SUV';
      case CarClass.classicRetro:
        return 'Klasik Retro';
      case CarClass.jdmStreet:
        return 'JDM & Sokak';
      case CarClass.ultraLuxury:
        return 'Ultra Lüks & Makam';
      case CarClass.superSport:
        return 'Süper Spor';
      case CarClass.hyperExotic:
        return 'Hiper Egzotik';
    }
  }

  IconData get icon {
    switch (this) {
      case CarClass.economy:
        return Icons.directions_car_rounded;
      case CarClass.electric:
        return Icons.electric_car_rounded;
      case CarClass.suv4x4:
        return Icons.terrain_rounded;
      case CarClass.classicRetro:
        return Icons.directions_car_filled_rounded;
      case CarClass.jdmStreet:
        return Icons.speed_rounded;
      case CarClass.ultraLuxury:
        return Icons.diamond_rounded;
      case CarClass.superSport:
        return Icons.local_fire_department_rounded;
      case CarClass.hyperExotic:
        return Icons.bolt_rounded;
    }
  }

  Color get themeColor {
    switch (this) {
      case CarClass.economy:
        return const Color(0xFF0EA5E9);
      case CarClass.electric:
        return const Color(0xFF10B981);
      case CarClass.suv4x4:
        return const Color(0xFFD97706);
      case CarClass.classicRetro:
        return const Color(0xFFD18C47);
      case CarClass.jdmStreet:
        return const Color(0xFF3399F2);
      case CarClass.ultraLuxury:
        return const Color(0xFF8B5CF6);
      case CarClass.superSport:
        return const Color(0xFFEB4040);
      case CarClass.hyperExotic:
        return const Color(0xFFAD52F2);
    }
  }

  String get synergyDescription {
    switch (this) {
      case CarClass.economy:
        return '3 Ekonomik: Tüm Araç Satışlarına +%20 Hızlı Devir Primi';
      case CarClass.electric:
        return '3 Elektrikli: Çevre Teşviği ile Satışlara +%20 Ek Prim';
      case CarClass.suv4x4:
        return '3 SUV 4x4: Arazi Talebiyle Satış Değerine +%20 Ek Artış';
      case CarClass.classicRetro:
        return '3 Klasik: Araç Satış Fiyatlarına +%30 Koleksiyon Değeri';
      case CarClass.jdmStreet:
        return '3 JDM: +%100 Prestij Puanı ve Hızlı VIP Müşteri Akını';
      case CarClass.ultraLuxury:
        return '3 Ultra Lüks: Makam Talebiyle +%35 VIP Satış Primi';
      case CarClass.superSport:
        return '3 Süper Spor: Tüm Araç Satışlarında +%25 Net Kâr Primi';
      case CarClass.hyperExotic:
        return '3 Hiper Araç: VIP Müşteriler Vitrindeki Araçlara 2.5x Teklif Yapar!';
    }
  }
}

enum PartCondition {
  original('Orijinal'),
  localPaint('Lokal Boyalı'),
  replaced('Değişen'),
  repaired('İşlemli');

  final String label;
  const PartCondition(this.label);

  Color get color {
    switch (this) {
      case PartCondition.original:
        return Colors.greenAccent;
      case PartCondition.localPaint:
        return Colors.orangeAccent;
      case PartCondition.replaced:
        return Colors.redAccent;
      case PartCondition.repaired:
        return Colors.purpleAccent;
    }
  }
}

class CarPartDetail {
  final String name;
  final PartCondition condition;
  const CarPartDetail({required this.name, required this.condition});
}

class VIPCustomerOffer {
  final String title;
  final String customerName;
  final String? targetCarId;
  final String? targetCarName;
  final double cashOfferAmount;
  final double multiplier;
  final DateTime expiresAt;
  final String descriptionText;

  VIPCustomerOffer({
    required this.title,
    required this.customerName,
    this.targetCarId,
    this.targetCarName,
    required this.cashOfferAmount,
    required this.multiplier,
    required this.expiresAt,
    required this.descriptionText,
  });

  bool get isExpired => !DateTime.now().isBefore(expiresAt);
}

class ShowroomCar {
  final String id;
  final String name;
  final String brand;
  final CarClass carClass;
  final double purchasePrice;
  final double baseMarketValue;
  int engineCondition;
  int bodyCondition;
  bool isRestored;
  bool isRestoring;
  DateTime? restoreFinishTimestamp;
  final int prestigePoints;
  final String? imageAsset;
  final bool isRareCollector;
  bool hasPaidExpertise;
  final String plateNumber;
  final int modelYear;
  final int mileageKm;
  double tramerAmount;
  bool hasHiddenFlaw;
  String? hiddenFlawTitle;
  String expertiseGrade;
  int expertiseStars;
  List<CarPartDetail> bodyParts;

  ShowroomCar({
    String? id,
    required this.name,
    required this.brand,
    required this.carClass,
    required this.purchasePrice,
    required this.baseMarketValue,
    required this.engineCondition,
    required this.bodyCondition,
    this.isRestored = false,
    this.isRestoring = false,
    this.restoreFinishTimestamp,
    required this.prestigePoints,
    this.imageAsset,
    bool? isRareCollector,
    this.hasPaidExpertise = false,
    String? plateNumber,
    int? modelYear,
    int? mileageKm,
    double? tramerAmount,
    this.hasHiddenFlaw = false,
    this.hiddenFlawTitle,
    String? expertiseGrade,
    int? expertiseStars,
    List<CarPartDetail>? bodyParts,
  })  : id = id ?? '${DateTime.now().microsecondsSinceEpoch}_${name.hashCode}',
        isRareCollector = isRareCollector ??
            ShowroomState.rareCollectorCatalog.any((e) => e.$1 == name),
        plateNumber = plateNumber ?? '34 AGY ${100 + Random().nextInt(900)}',
        modelYear = modelYear ?? _defaultYear(carClass),
        mileageKm = mileageKm ?? (25000 + Random().nextInt(110000)),
        tramerAmount = tramerAmount ??
            _defaultTramer((engineCondition + bodyCondition) ~/ 2),
        expertiseGrade = expertiseGrade ??
            _defaultGrade(isRestored, (engineCondition + bodyCondition) ~/ 2),
        expertiseStars = expertiseStars ??
            _defaultStars(isRestored, (engineCondition + bodyCondition) ~/ 2),
        bodyParts = bodyParts ?? _defaultParts(bodyCondition);

  static List<CarPartDetail> _defaultParts(int cond) {
    final rng = Random();
    const names = [
      'Ön Kaput', 'Tavan', 'Bagaj Kapağı', 'Ön Tampon', 'Arka Tampon',
      'Sol Ön Çamurluk', 'Sağ Ön Çamurluk', 'Sol Kapılar', 'Sağ Kapılar', 'Şasi & Podye'
    ];
    return names.map((n) {
      if (n == 'Tavan' || n == 'Şasi & Podye') {
        if (cond < 40) return CarPartDetail(name: n, condition: PartCondition.repaired);
        if (cond < 60) return CarPartDetail(name: n, condition: PartCondition.localPaint);
        return CarPartDetail(name: n, condition: PartCondition.original);
      }
      if (cond >= 85) return CarPartDetail(name: n, condition: PartCondition.original);
      if (cond >= 65) {
        return CarPartDetail(
            name: n,
            condition: rng.nextInt(10) > 6
                ? PartCondition.localPaint
                : PartCondition.original);
      }
      if (cond >= 45) {
        final r = rng.nextInt(10);
        return CarPartDetail(
            name: n,
            condition: r > 5
                ? PartCondition.replaced
                : (r > 2 ? PartCondition.localPaint : PartCondition.original));
      }
      return CarPartDetail(
          name: n,
          condition:
              rng.nextBool() ? PartCondition.replaced : PartCondition.repaired);
    }).toList();
  }

  static int _defaultYear(CarClass cls) {
    final r = Random();
    switch (cls) {
      case CarClass.economy:
        return 2020 + r.nextInt(5);
      case CarClass.electric:
        return 2022 + r.nextInt(4);
      case CarClass.suv4x4:
        return 2019 + r.nextInt(6);
      case CarClass.classicRetro:
        return 1964 + r.nextInt(25);
      case CarClass.jdmStreet:
        return 1993 + r.nextInt(10);
      case CarClass.ultraLuxury:
        return 2021 + r.nextInt(5);
      case CarClass.superSport:
        return 2015 + r.nextInt(10);
      case CarClass.hyperExotic:
        return 2021 + r.nextInt(5);
    }
  }

  /// Eski telifli asset yollarını yeni lisanssız stilize görsellere taşır.
  static String? normalizeImageAsset(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    const legacyMap = {
      'assets/images/car_zmwx4.png': 'assets/images/car_jdm_kurogane.png',
      'assets/images/car_fort_shelbi.png': 'assets/images/car_jdm_kurogane.png',
      'assets/images/car_fortcapture.png': 'assets/images/car_suv_atlas.png',
      'assets/images/car_fortrancirs.png': 'assets/images/car_suv_atlas.png',
      'assets/images/car_alforamiofulia.png': 'assets/images/car_eko_hothatch.png',
      'assets/images/car_morcedesemggt.png': 'assets/images/car_hyp_vermilion.png',
      'assets/images/car_morcedessklas.png': 'assets/images/car_ev_anadolu.png',
    };
    return legacyMap[raw] ?? raw;
  }

  static double _defaultTramer(int avg) {
    final r = Random();
    if (avg >= 85) return 0.0;
    if (avg >= 70) return (10 + r.nextInt(26)) * 1000.0;
    if (avg >= 50) return (45 + r.nextInt(96)) * 1000.0;
    return (180 + r.nextInt(271)) * 1000.0;
  }

  static String _defaultGrade(bool restored, int avg) {
    if (restored || avg >= 90) return 'Koleksiyonluk Kusursuz';
    if (avg >= 70) return 'Temiz & Masrafsız';
    if (avg >= 50) return 'Orta Kondisyon / Onarıma Uygun';
    return 'Ağır Hasarlı & Proje Aracı';
  }

  static int _defaultStars(bool restored, int avg) {
    if (restored || avg >= 90) return 5;
    if (avg >= 70) return 4;
    if (avg >= 50) return 3;
    return 2;
  }

  int get averageCondition => (engineCondition + bodyCondition) ~/ 2;

  double get currentMarketValue {
    if (isRestored) return baseMarketValue;
    final cond = averageCondition.toDouble();
    if (cond >= 90) {
      final ratio = 0.90 + 0.08 * ((cond - 90.0) / 10.0);
      return max(purchasePrice * 1.15, baseMarketValue * ratio);
    } else if (cond >= 75) {
      final ratio = 0.72 + 0.16 * ((cond - 75.0) / 15.0);
      return max(purchasePrice * 1.05, baseMarketValue * ratio);
    } else if (cond >= 50) {
      double factor = 0.80 + 0.12 * ((cond - 50.0) / 25.0);
      if (hasHiddenFlaw) factor -= 0.10;
      return purchasePrice * factor;
    } else {
      double factor = 0.50 + 0.20 * (cond / 50.0);
      if (hasHiddenFlaw) factor -= 0.15;
      return max(purchasePrice * 0.35, purchasePrice * factor);
    }
  }

  double get profitOrLoss => currentMarketValue - purchasePrice;
  bool get isLoss => profitOrLoss < 0;

  /// Ücretli ekspertiz raporu bedeli (alış fiyatının %2'si, min ₺2.500 / maks ₺250.000).
  double get expertiseFee =>
      (hasPaidExpertise || isRestored) ? 0.0 : (purchasePrice * 0.02).clamp(2500.0, 250000.0);

  double get restorationCost {
    if (isRestored) return 0.0;
    final avg = averageCondition;
    final missing = 200 - (engineCondition + bodyCondition);
    if (avg >= 92) {
      return purchasePrice * 0.08;
    } else if (avg >= 75) {
      return max(purchasePrice * 0.15, missing * (purchasePrice * 0.0040));
    } else if (avg >= 50) {
      final flawAdd = hasHiddenFlaw ? (purchasePrice * 0.15) : 0.0;
      return max(
          purchasePrice * 0.30, missing * (purchasePrice * 0.0055) + flawAdd);
    } else {
      final flawAdd = hasHiddenFlaw ? (purchasePrice * 0.25) : 0.0;
      return max(
          purchasePrice * 0.55, missing * (purchasePrice * 0.0080) + flawAdd);
    }
  }

  double get restorationDurationSeconds {
    final avg = averageCondition;
    final classExtra = switch (carClass) {
      CarClass.economy => 0.0,
      CarClass.electric => 15.0,
      CarClass.suv4x4 => 20.0,
      CarClass.classicRetro => 25.0,
      CarClass.jdmStreet => 35.0,
      CarClass.ultraLuxury => 50.0,
      CarClass.superSport => 75.0,
      CarClass.hyperExotic => 120.0,
    };
    if (avg >= 92) return 120.0 + classExtra;
    if (avg >= 75) return 300.0 + classExtra;
    if (avg >= 50) return 600.0 + (hasHiddenFlaw ? 120.0 : 0.0) + classExtra;
    return 1200.0 + (hasHiddenFlaw ? 300.0 : 0.0) + classExtra;
  }

  double remainingRestoreSeconds([DateTime? now]) {
    final finish = restoreFinishTimestamp;
    if (finish == null) return 0.0;
    final diff = finish.difference(now ?? DateTime.now()).inMilliseconds / 1000.0;
    return max(0.0, diff);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'carClass': carClass.rawValue,
        'purchasePrice': purchasePrice,
        'baseMarketValue': baseMarketValue,
        'engineCondition': engineCondition,
        'bodyCondition': bodyCondition,
        'isRestored': isRestored,
        'isRestoring': isRestoring,
        'restoreFinishTimestamp': restoreFinishTimestamp?.toIso8601String(),
        'prestigePoints': prestigePoints,
        'imageAsset': imageAsset,
        'isRareCollector': isRareCollector,
        'hasPaidExpertise': hasPaidExpertise,
        'plateNumber': plateNumber,
        'modelYear': modelYear,
        'mileageKm': mileageKm,
        'tramerAmount': tramerAmount,
        'hasHiddenFlaw': hasHiddenFlaw,
        'hiddenFlawTitle': hiddenFlawTitle,
        'expertiseGrade': expertiseGrade,
        'expertiseStars': expertiseStars,
      };

  factory ShowroomCar.fromJson(Map<String, dynamic> json) => ShowroomCar(
        id: json['id'] as String?,
        name: json['name'] as String? ?? 'Araç',
        brand: json['brand'] as String? ?? 'Marka',
        carClass: CarClass.fromRaw(json['carClass'] as String?),
        purchasePrice: (json['purchasePrice'] as num?)?.toDouble() ?? 50000.0,
        baseMarketValue:
            (json['baseMarketValue'] as num?)?.toDouble() ?? 80000.0,
        engineCondition: (json['engineCondition'] as num?)?.toInt() ?? 80,
        bodyCondition: (json['bodyCondition'] as num?)?.toInt() ?? 80,
        isRestored: json['isRestored'] as bool? ?? false,
        isRestoring: json['isRestoring'] as bool? ?? false,
        restoreFinishTimestamp: json['restoreFinishTimestamp'] != null
            ? DateTime.tryParse(json['restoreFinishTimestamp'] as String)
            : null,
        prestigePoints: (json['prestigePoints'] as num?)?.toInt() ?? 50,
        imageAsset: ShowroomCar.normalizeImageAsset(json['imageAsset'] as String?),
        isRareCollector: json['isRareCollector'] as bool?,
        hasPaidExpertise: json['hasPaidExpertise'] as bool? ?? false,
        plateNumber: json['plateNumber'] as String?,
        modelYear: (json['modelYear'] as num?)?.toInt(),
        mileageKm: (json['mileageKm'] as num?)?.toInt(),
        tramerAmount: (json['tramerAmount'] as num?)?.toDouble(),
        hasHiddenFlaw: json['hasHiddenFlaw'] as bool? ?? false,
        hiddenFlawTitle: json['hiddenFlawTitle'] as String?,
        expertiseGrade: json['expertiseGrade'] as String?,
        expertiseStars: (json['expertiseStars'] as num?)?.toInt(),
      );
}

class ShowroomSlot {
  final int id;
  bool isUnlocked;
  final double unlockCost;
  ShowroomCar? car;

  ShowroomSlot({
    required this.id,
    required this.isUnlocked,
    required this.unlockCost,
    this.car,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'isUnlocked': isUnlocked,
        'unlockCost': unlockCost,
        'car': car?.toJson(),
      };

  factory ShowroomSlot.fromJson(Map<String, dynamic> json) => ShowroomSlot(
        id: (json['id'] as num?)?.toInt() ?? 1,
        isUnlocked: json['isUnlocked'] as bool? ?? false,
        unlockCost: (json['unlockCost'] as num?)?.toDouble() ?? 0.0,
        car: json['car'] is Map<String, dynamic>
            ? ShowroomCar.fromJson(json['car'] as Map<String, dynamic>)
            : null,
      );
}

class ShowroomLicenseInfo {
  final int tier;
  final String title;
  final String subtitle;
  final double cost;
  final Duration duration;

  const ShowroomLicenseInfo({
    required this.tier,
    required this.title,
    required this.subtitle,
    required this.cost,
    required this.duration,
  });

  String get durationLabel {
    if (duration.inMinutes >= 60) {
      final h = duration.inHours;
      final m = duration.inMinutes % 60;
      return m > 0 ? '$h sa $m dk' : '$h saat';
    }
    return '${duration.inMinutes} dk';
  }
}

class ShowroomState {
  static const List<ShowroomLicenseInfo> licenseTiers = [
    ShowroomLicenseInfo(
      tier: 1,
      title: 'Ekonomik Galeri Ruhsatı',
      subtitle: 'Hyundar, Pujo, Renolt, Toyato segmenti',
      cost: 0.0,
      duration: Duration.zero,
    ),
    ShowroomLicenseInfo(
      tier: 2,
      title: 'Orta & Sokak Lisansı',
      subtitle: 'EV, SUV 4x4, Klasik Retro & JDM araçlarını açar',
      cost: 1500000.0,
      duration: Duration(minutes: 30),
    ),
    ShowroomLicenseInfo(
      tier: 3,
      title: 'Ultra Lüks & Nadir Lisansı',
      subtitle: 'Ultra Lüks makam & Nadir Koleksiyon (%12) araçlarını açar',
      cost: 15000000.0,
      duration: Duration(minutes: 60),
    ),
    ShowroomLicenseInfo(
      tier: 4,
      title: 'Süper Spor & Hiper Lisansı',
      subtitle: 'Ferraro, Lamborgini, Bugatto, Koenigzegg & Paganii açar',
      cost: 65000000.0,
      duration: Duration(hours: 2),
    ),
  ];

  static ShowroomLicenseInfo licenseInfoFor(int tier) {
    final safe = tier.clamp(1, 4);
    return licenseTiers[safe - 1];
  }

  List<ShowroomSlot> slots = defaultSlots();
  List<ShowroomCar> inventoryCars = [];
  List<ShowroomCar> marketAuctionCars = [];
  DateTime lastMarketRefreshDate = DateTime.now();
  int totalCarsSold = 0;
  double totalTradeProfit = 0.0;
  int restorationCount = 0;
  int totalAuctionWins = 0;
  int totalBarnFinds = 0;
  int licenseTier = 1;
  int? pendingLicenseTier;
  DateTime? licenseUnlockTimestamp;
  bool isLuxuryShowroomUnlocked = false;
  double luxuryShowroomUnlockCost = 15000000.0;
  VIPCustomerOffer? activeVIPOffer;

  ShowroomState() {
    marketAuctionCars =
        generateSampleAuctionCars(isLuxuryUnlocked: false, licenseTier: 1);
  }

  bool get isLicenseUpgrading =>
      pendingLicenseTier != null && licenseUnlockTimestamp != null;

  ShowroomLicenseInfo? get nextLicenseInfo =>
      licenseTier < 4 ? licenseInfoFor(licenseTier + 1) : null;

  static int requiredLicenseTierFor(CarClass cls) {
    return switch (cls) {
      CarClass.economy => 1,
      CarClass.electric ||
      CarClass.suv4x4 ||
      CarClass.classicRetro ||
      CarClass.jdmStreet =>
        2,
      CarClass.ultraLuxury => 3,
      CarClass.superSport || CarClass.hyperExotic => 4,
    };
  }

  bool isCarClassUnlocked(CarClass cls) {
    return switch (cls) {
      CarClass.economy => true,
      CarClass.electric ||
      CarClass.suv4x4 ||
      CarClass.classicRetro ||
      CarClass.jdmStreet =>
        licenseTier >= 2,
      CarClass.ultraLuxury => licenseTier >= 3 || isLuxuryShowroomUnlocked,
      CarClass.superSport ||
      CarClass.hyperExotic =>
        licenseTier >= 4 || isLuxuryShowroomUnlocked,
    };
  }

  double remainingLicenseSeconds([DateTime? now]) {
    final finish = licenseUnlockTimestamp;
    if (finish == null) return 0.0;
    final diff = finish.difference(now ?? DateTime.now()).inMilliseconds / 1000.0;
    return max(0.0, diff);
  }

  double licenseUpgradeProgress([DateTime? now]) {
    final target = pendingLicenseTier;
    if (target == null || !isLicenseUpgrading) return 0.0;
    final totalSecs = licenseInfoFor(target).duration.inSeconds.toDouble();
    if (totalSecs <= 0) return 1.0;
    final rem = remainingLicenseSeconds(now);
    return (1.0 - (rem / totalSecs)).clamp(0.0, 1.0);
  }

  bool checkAndCompleteLicenseUpgrade([DateTime? now]) {
    final target = pendingLicenseTier;
    final finish = licenseUnlockTimestamp;
    if (target == null || finish == null) return false;
    if ((now ?? DateTime.now()).isBefore(finish)) return false;

    licenseTier = max(licenseTier, target.clamp(1, 4));
    if (licenseTier >= 3) isLuxuryShowroomUnlocked = true;
    pendingLicenseTier = null;
    licenseUnlockTimestamp = null;
    marketAuctionCars = generateSampleAuctionCars(
      isLuxuryUnlocked: isLuxuryShowroomUnlocked,
      licenseTier: licenseTier,
    );
    lastMarketRefreshDate = DateTime.now();
    return true;
  }

  static List<ShowroomSlot> defaultSlots() => [
        ShowroomSlot(id: 1, isUnlocked: true, unlockCost: 0.0),
        ShowroomSlot(id: 2, isUnlocked: true, unlockCost: 0.0),
        ShowroomSlot(id: 3, isUnlocked: false, unlockCost: 1500000.0),
        ShowroomSlot(id: 4, isUnlocked: false, unlockCost: 3200000.0),
        ShowroomSlot(id: 5, isUnlocked: false, unlockCost: 6500000.0),
        ShowroomSlot(id: 6, isUnlocked: false, unlockCost: 12000000.0),
        ShowroomSlot(id: 7, isUnlocked: false, unlockCost: 22000000.0),
        ShowroomSlot(id: 8, isUnlocked: false, unlockCost: 38000000.0),
        ShowroomSlot(id: 9, isUnlocked: false, unlockCost: 65000000.0),
        ShowroomSlot(id: 10, isUnlocked: false, unlockCost: 110000000.0),
      ];

  List<ShowroomCar> get displayedCars =>
      slots.where((s) => s.car != null).map((s) => s.car!).toList();

  int get totalPrestigeScore {
    final base = displayedCars.fold(0, (s, c) => s + c.prestigePoints);
    return activeSynergies.contains(CarClass.jdmStreet) ? base * 2 : base;
  }

  double get totalShowroomValue =>
      displayedCars.fold(0.0, (s, c) => s + c.currentMarketValue);

  List<CarClass> get activeSynergies {
    final counts = <CarClass, int>{};
    for (final c in displayedCars) {
      counts[c.carClass] = (counts[c.carClass] ?? 0) + 1;
    }
    return counts.entries
        .where((e) => e.value >= 3)
        .map((e) => e.key)
        .toList();
  }

  double get synergySaleMultiplier {
    double mult = 1.0;
    if (activeSynergies.contains(CarClass.economy)) mult += 0.20;
    if (activeSynergies.contains(CarClass.electric)) mult += 0.20;
    if (activeSynergies.contains(CarClass.suv4x4)) mult += 0.20;
    if (activeSynergies.contains(CarClass.classicRetro)) mult += 0.30;
    if (activeSynergies.contains(CarClass.ultraLuxury)) mult += 0.35;
    if (activeSynergies.contains(CarClass.superSport)) mult += 0.25;
    return mult;
  }

  bool checkAndCompleteRestorations() {
    bool didComplete = false;
    final now = DateTime.now();

    void finishCar(ShowroomCar car) {
      car.isRestoring = false;
      car.isRestored = true;
      car.engineCondition = 100;
      car.bodyCondition = 100;
      car.hasHiddenFlaw = false;
      car.hiddenFlawTitle = null;
      car.tramerAmount = 0.0;
      car.expertiseGrade = 'Koleksiyonluk Kusursuz';
      car.expertiseStars = 5;
      car.bodyParts = car.bodyParts
          .map((p) => CarPartDetail(name: p.name, condition: PartCondition.original))
          .toList();
      car.restoreFinishTimestamp = null;
      restorationCount += 1;
    }

    for (final car in inventoryCars) {
      if (car.isRestoring &&
          car.restoreFinishTimestamp != null &&
          !now.isBefore(car.restoreFinishTimestamp!)) {
        finishCar(car);
        didComplete = true;
      }
    }
    for (final slot in slots) {
      final car = slot.car;
      if (car != null &&
          car.isRestoring &&
          car.restoreFinishTimestamp != null &&
          !now.isBefore(car.restoreFinishTimestamp!)) {
        finishCar(car);
        didComplete = true;
      }
    }
    return didComplete;
  }

  static const List<(String, String, CarClass, double, int, String?)>
      standardCatalog = [
    // Ekonomik & Şehir (4)
    (
      'Hyundar i30-N Hatch',
      'Hyundar',
      CarClass.economy,
      385000.0,
      28,
      'assets/images/car_eko_hatch.png'
    ),
    (
      'Pujo 2008 Urban',
      'Pujo',
      CarClass.economy,
      520000.0,
      34,
      'assets/images/car_eko_compact.png'
    ),
    (
      'Renolt Klio RS',
      'Renolt',
      CarClass.economy,
      780000.0,
      45,
      'assets/images/car_eko_hothatch.png'
    ),
    (
      'Toyato Korola 1.6',
      'Toyato',
      CarClass.economy,
      460000.0,
      30,
      'assets/images/car_eko_sedan.png'
    ),

    // Elektrikli & Fütüristik (3)
    (
      'Toggo T10X EV',
      'Toggo',
      CarClass.electric,
      1650000.0,
      62,
      'assets/images/car_ev_anadolu.png'
    ),
    (
      'Teslo Model S Plaid',
      'Teslo',
      CarClass.electric,
      2250000.0,
      74,
      'assets/images/car_ev_ion.png'
    ),
    (
      'Porsch Taykan Turbo-E',
      'Porsch',
      CarClass.electric,
      3100000.0,
      88,
      'assets/images/car_ev_taykan.png'
    ),

    // Jeep & 4x4 SUV (3)
    (
      'Lend Defendor 4x4',
      'Lend Rovr',
      CarClass.suv4x4,
      1950000.0,
      68,
      'assets/images/car_suv_atlas.png'
    ),
    (
      'Jeeb Wranglar Rubi',
      'Jeeb',
      CarClass.suv4x4,
      2450000.0,
      76,
      'assets/images/car_suv_wranglar.png'
    ),
    (
      'Marcedes G-Klas 63',
      'Marcedes',
      CarClass.suv4x4,
      3400000.0,
      92,
      'assets/images/car_suv_gklas.png'
    ),

    // Klasik Retro (3)
    (
      'Fort Mustank 69 Fastback',
      'Fort',
      CarClass.classicRetro,
      2900000.0,
      78,
      'assets/images/car_classic_valiant.png'
    ),
    (
      'Chevro Kamaro SS 69',
      'Chevro',
      CarClass.classicRetro,
      3900000.0,
      95,
      'assets/images/car_classic_kamaro.png'
    ),
    (
      'Marcedes 300SL Martı',
      'Marcedes',
      CarClass.classicRetro,
      4800000.0,
      110,
      'assets/images/car_classic_300sl.png'
    ),

    // JDM & Sokak (3)
    (
      'Nissun Skyliner R34',
      'Nissun',
      CarClass.jdmStreet,
      3600000.0,
      96,
      'assets/images/car_jdm_kurogane.png'
    ),
    (
      'Toyato Supre MK4',
      'Toyato',
      CarClass.jdmStreet,
      2850000.0,
      82,
      'assets/images/car_jdm_supre.png'
    ),
    (
      'Mazdo RX-7 Spirit',
      'Mazdo',
      CarClass.jdmStreet,
      4400000.0,
      108,
      'assets/images/car_jdm_rx7.png'
    ),
  ];

  static const List<(String, String, CarClass, double, int, String?)>
      luxuryCatalog = [
    // Ultra Lüks & Makam (4)
    (
      'Rolce-Royse Phantom V12',
      'Rolce-Royse',
      CarClass.ultraLuxury,
      9500000.0,
      135,
      'assets/images/car_lux_phantom.png'
    ),
    (
      'Marcedes Maybak S680',
      'Marcedes',
      CarClass.ultraLuxury,
      14500000.0,
      165,
      'assets/images/car_lux_maybak.png'
    ),
    (
      'Bently FlySpur W12',
      'Bently',
      CarClass.ultraLuxury,
      11800000.0,
      150,
      'assets/images/car_lux_flyspur.png'
    ),
    (
      'DMW M8 Competition',
      'DMW',
      CarClass.ultraLuxury,
      18500000.0,
      185,
      'assets/images/car_lux_m8.png'
    ),

    // Süper Spor (4)
    (
      'Lamborgini Huracano',
      'Lamborgini',
      CarClass.superSport,
      22000000.0,
      195,
      'assets/images/car_sup_huracano.png'
    ),
    (
      'Porsch 911 GT3 RS',
      'Porsch',
      CarClass.superSport,
      17500000.0,
      170,
      'assets/images/car_sup_gt3rs.png'
    ),
    (
      'Ferraro Roma Spider',
      'Ferraro',
      CarClass.superSport,
      27500000.0,
      220,
      'assets/images/car_sup_roma.png'
    ),
    (
      'Lamborgini Aventadore SVJ',
      'Lamborgini',
      CarClass.superSport,
      36000000.0,
      255,
      'assets/images/car_sup_aventadore.png'
    ),

    // Hiper Egzotik (4)
    (
      'Ferraro LaFerraro V12',
      'Ferraro',
      CarClass.hyperExotic,
      85000000.0,
      360,
      'assets/images/car_hyp_vermilion.png'
    ),
    (
      'Bugatto Chiron Sport',
      'Bugatto',
      CarClass.hyperExotic,
      125000000.0,
      430,
      'assets/images/car_hyp_chiron.png'
    ),
    (
      'Koenigzegg Jesko Carbon',
      'Koenigzegg',
      CarClass.hyperExotic,
      150000000.0,
      490,
      'assets/images/car_hyp_jesko.png'
    ),
    (
      'Paganii Huayra BC',
      'Paganii',
      CarClass.hyperExotic,
      110000000.0,
      400,
      'assets/images/car_hyp_huayra.png'
    ),
  ];

  /// Pazarda çok nadir (%12 şans) düşen yüksek prestijli Özel Koleksiyon araçları.
  static const List<(String, String, CarClass, double, int, String?)>
      rareCollectorCatalog = [
    (
      'Toyato Supre Turuncu Özel',
      'Toyato',
      CarClass.jdmStreet,
      18500000.0,
      260,
      'assets/images/car_rare_supre_turuncu.png'
    ),
    (
      'Nissun Skyliner Gümüş-Mavi',
      'Nissun',
      CarClass.jdmStreet,
      24500000.0,
      310,
      'assets/images/car_rare_r34_gumus.png'
    ),
    (
      'Kızıl Şimşek Özel',
      'Şimşek',
      CarClass.superSport,
      38000000.0,
      390,
      'assets/images/car_rare_kizil_simsek.png'
    ),
  ];

  static List<ShowroomCar> generateSampleAuctionCars({
    bool isLuxuryUnlocked = false,
    int? licenseTier,
  }) {
    final rng = Random();
    final effectiveTier =
        (licenseTier ?? (isLuxuryUnlocked ? 4 : 2)).clamp(1, 4);

    final pool = [
      ...standardCatalog,
      if (effectiveTier >= 3 || isLuxuryUnlocked) ...luxuryCatalog,
    ].where((item) {
      return switch (item.$3) {
        CarClass.economy => true,
        CarClass.electric ||
        CarClass.suv4x4 ||
        CarClass.classicRetro ||
        CarClass.jdmStreet =>
          effectiveTier >= 2,
        CarClass.ultraLuxury => effectiveTier >= 3 || isLuxuryUnlocked,
        CarClass.superSport ||
        CarClass.hyperExotic =>
          effectiveTier >= 4 || isLuxuryUnlocked,
      };
    }).toList();

    final withImages = pool.where((e) => e.$6 != null).toList()..shuffle(rng);
    final remaining = pool.where((e) => e.$6 == null).toList()..shuffle(rng);

    // Nadir koleksiyon araçları her ruhsat kademesinde açıktır (%12 nadir şansla düşer!).
    final chosen = <(String, String, CarClass, double, int, String?)>[];
    if (rareCollectorCatalog.isNotEmpty && rng.nextDouble() < 0.12) {
      chosen.add(rareCollectorCatalog[rng.nextInt(rareCollectorCatalog.length)]);
    }

    // İlk pazarda en az 2 görselli araç garanti edilir; toplam 6 ilan sunulur.
    for (final item in [...withImages.take(4), ...remaining.take(2)]) {
      if (chosen.length >= 6) break;
      chosen.add(item);
    }
    if (chosen.length < 6) {
      final fallback = [...withImages, ...remaining];
      for (int i = 0; chosen.length < 6 && fallback.isNotEmpty; i++) {
        chosen.add(fallback[i % fallback.length]);
      }
    }
    chosen.shuffle(rng);

    final profiles = [
      (92, 99, 90, 98, 0.70, false),
      (76, 89, 74, 88, 0.50, false),
      (52, 72, 48, 70, 0.35, true),
      (20, 44, 18, 42, 0.22, true),
    ]..shuffle(rng);

    final result = <ShowroomCar>[];
    for (int i = 0; i < chosen.length; i++) {
      final item = chosen[i];
      final p = profiles[i % profiles.length];
      final eng = p.$1 + rng.nextInt(p.$2 - p.$1 + 1);
      final body = p.$3 + rng.nextInt(p.$4 - p.$3 + 1);
      final hasFlaw = p.$6 && rng.nextBool() && (eng < 55 || body < 50);
      const flaws = [
        'Şanzıman Senkromeç Arızası',
        'Karter & Subap Yağ Kaçağı',
        'Gizli Şasi Onarımı',
      ];
      result.add(ShowroomCar(
        name: item.$1,
        brand: item.$2,
        carClass: item.$3,
        purchasePrice: item.$4 * p.$5,
        baseMarketValue: item.$4,
        engineCondition: eng,
        bodyCondition: body,
        prestigePoints: item.$5,
        imageAsset: item.$6,
        hasHiddenFlaw: hasFlaw,
        hiddenFlawTitle: hasFlaw ? flaws[rng.nextInt(flaws.length)] : null,
      ));
    }
    return result;
  }

  Map<String, dynamic> toJson() => {
        'slots': slots.map((s) => s.toJson()).toList(),
        'inventoryCars': inventoryCars.map((c) => c.toJson()).toList(),
        'marketAuctionCars': marketAuctionCars.map((c) => c.toJson()).toList(),
        'lastMarketRefreshDate': lastMarketRefreshDate.toIso8601String(),
        'totalCarsSold': totalCarsSold,
        'totalTradeProfit': totalTradeProfit,
        'restorationCount': restorationCount,
        'totalAuctionWins': totalAuctionWins,
        'totalBarnFinds': totalBarnFinds,
        'licenseTier': licenseTier,
        'pendingLicenseTier': pendingLicenseTier,
        'licenseUnlockTimestamp': licenseUnlockTimestamp?.toIso8601String(),
        'isLuxuryShowroomUnlocked': isLuxuryShowroomUnlocked,
      };

  factory ShowroomState.fromJson(Map<String, dynamic> json) {
    final s = ShowroomState();
    final slotsJson = json['slots'] as List?;
    if (slotsJson != null && slotsJson.isNotEmpty) {
      s.slots = slotsJson
          .whereType<Map<String, dynamic>>()
          .map(ShowroomSlot.fromJson)
          .toList();
    }
    final invJson = json['inventoryCars'] as List?;
    if (invJson != null) {
      s.inventoryCars = invJson
          .whereType<Map<String, dynamic>>()
          .map(ShowroomCar.fromJson)
          .toList();
    }
    final mktJson = json['marketAuctionCars'] as List?;
    if (mktJson != null && mktJson.isNotEmpty) {
      s.marketAuctionCars = mktJson
          .whereType<Map<String, dynamic>>()
          .map(ShowroomCar.fromJson)
          .toList();
    }
    if (json['lastMarketRefreshDate'] is String) {
      s.lastMarketRefreshDate =
          DateTime.tryParse(json['lastMarketRefreshDate'] as String) ??
              DateTime.now();
    }
    s.totalCarsSold = (json['totalCarsSold'] as num?)?.toInt() ?? 0;
    s.totalTradeProfit =
        (json['totalTradeProfit'] as num?)?.toDouble() ?? 0.0;
    s.restorationCount = (json['restorationCount'] as num?)?.toInt() ?? 0;
    s.totalAuctionWins = (json['totalAuctionWins'] as num?)?.toInt() ?? 0;
    s.totalBarnFinds = (json['totalBarnFinds'] as num?)?.toInt() ?? 0;
    s.isLuxuryShowroomUnlocked =
        json['isLuxuryShowroomUnlocked'] as bool? ?? false;
    final savedTier = (json['licenseTier'] as num?)?.toInt();
    s.licenseTier = savedTier != null
        ? savedTier.clamp(1, 4)
        : (s.isLuxuryShowroomUnlocked ? 4 : 1);
    s.pendingLicenseTier = (json['pendingLicenseTier'] as num?)?.toInt();
    if (json['licenseUnlockTimestamp'] is String) {
      s.licenseUnlockTimestamp =
          DateTime.tryParse(json['licenseUnlockTimestamp'] as String);
    }
    return s;
  }
}

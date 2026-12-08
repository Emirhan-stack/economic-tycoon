import 'dart:math';
import 'package:flutter/material.dart';

enum CarClass {
  classicRetro('classic_retro'),
  jdmStreet('jdm_street'),
  italianSuper('italian_super'),
  hyperExotic('hyper_exotic');

  final String rawValue;
  const CarClass(this.rawValue);

  static CarClass fromRaw(String? raw) {
    for (final c in CarClass.values) {
      if (c.rawValue == raw) return c;
    }
    return CarClass.classicRetro;
  }

  String get title {
    switch (this) {
      case CarClass.classicRetro:
        return 'Klasik Retro';
      case CarClass.jdmStreet:
        return 'JDM & Sokak';
      case CarClass.italianSuper:
        return 'İtalyan Süper Spor';
      case CarClass.hyperExotic:
        return 'Hiper Egzotik';
    }
  }

  IconData get icon {
    switch (this) {
      case CarClass.classicRetro:
        return Icons.directions_car_rounded;
      case CarClass.jdmStreet:
        return Icons.speed_rounded;
      case CarClass.italianSuper:
        return Icons.local_fire_department_rounded;
      case CarClass.hyperExotic:
        return Icons.electric_car_rounded;
    }
  }

  Color get themeColor {
    switch (this) {
      case CarClass.classicRetro:
        return const Color(0xFFD18C47);
      case CarClass.jdmStreet:
        return const Color(0xFF3399F2);
      case CarClass.italianSuper:
        return const Color(0xFFEB4040);
      case CarClass.hyperExotic:
        return const Color(0xFFAD52F2);
    }
  }

  String get synergyDescription {
    switch (this) {
      case CarClass.classicRetro:
        return '3 Klasik: Araç Satış Fiyatlarına +%30 Koleksiyon Değeri';
      case CarClass.jdmStreet:
        return '3 JDM: +%100 Prestij Puanı ve Hızlı VIP Müşteri Akını';
      case CarClass.italianSuper:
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
      case CarClass.classicRetro:
        return 1964 + r.nextInt(25);
      case CarClass.jdmStreet:
        return 1993 + r.nextInt(10);
      case CarClass.italianSuper:
        return 2005 + r.nextInt(14);
      case CarClass.hyperExotic:
        return 2019 + r.nextInt(6);
    }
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
      CarClass.classicRetro => 0.0,
      CarClass.jdmStreet => 30.0,
      CarClass.italianSuper => 60.0,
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
        imageAsset: json['imageAsset'] as String?,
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

class ShowroomState {
  List<ShowroomSlot> slots = defaultSlots();
  List<ShowroomCar> inventoryCars = [];
  List<ShowroomCar> marketAuctionCars = [];
  DateTime lastMarketRefreshDate = DateTime.now();
  int totalCarsSold = 0;
  double totalTradeProfit = 0.0;
  int restorationCount = 0;
  int totalAuctionWins = 0;
  int totalBarnFinds = 0;
  bool isLuxuryShowroomUnlocked = false;
  double luxuryShowroomUnlockCost = 15000000.0;
  VIPCustomerOffer? activeVIPOffer;

  ShowroomState() {
    marketAuctionCars = generateSampleAuctionCars(isLuxuryUnlocked: false);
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

  int get totalPrestigeScore =>
      displayedCars.fold(0, (s, c) => s + c.prestigePoints);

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
    if (activeSynergies.contains(CarClass.classicRetro)) mult += 0.30;
    if (activeSynergies.contains(CarClass.italianSuper)) mult += 0.25;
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

  static List<ShowroomCar> generateSampleAuctionCars({
    bool isLuxuryUnlocked = false,
  }) {
    final rng = Random();
    const standard = [
      ('DMW S4', 'DMW', CarClass.jdmStreet, 43740.0, 45, 'assets/images/car_zmwx4.png'),
      ('Fort Shelbi GR500', 'Fort', CarClass.jdmStreet, 51016.0, 55, 'assets/images/car_fort_shelbi.png'),
      ('Fort FF-150', 'Fort', CarClass.classicRetro, 35880.0, 35, 'assets/images/car_fortcapture.png'),
      ('Fort Raptore', 'Fort', CarClass.classicRetro, 51193.0, 50, 'assets/images/car_fortrancirs.png'),
      ('Alfo Romeus Julia', 'Alfo Romeus', CarClass.classicRetro, 16939.0, 40, 'assets/images/car_alforamiofulia.png'),
      ('DMW M4 Competition', 'DMW', CarClass.jdmStreet, 95000.0, 70, null),
      ('Teslo Model S Plaid', 'Teslo', CarClass.jdmStreet, 88000.0, 75, null),
      ('Auddi A8', 'Auddi', CarClass.classicRetro, 124705.0, 65, null),
      ('Nissun Silvia S15 Spec-R', 'Nissun', CarClass.jdmStreet, 1850000.0, 65, null),
      ('Mazda RX-7 FD Spirit R', 'Mazda', CarClass.jdmStreet, 3400000.0, 55, null),
      ('1967 Mustang Fastback', 'Ford', CarClass.classicRetro, 3400000.0, 60, null),
      ('Skyline GT-R R34 V-Spec', 'Nissan', CarClass.jdmStreet, 5200000.0, 80, null),
      ('Supra MK4 RZ Twin Turbo', 'Toyota', CarClass.jdmStreet, 4100000.0, 70, null),
    ];

    const luxury = [
      ('Marcedes SMS OMG GT', 'Marcedes', CarClass.italianSuper, 158193.0, 110, 'assets/images/car_morcedesemggt.png'),
      ('Marcedes-Benc S-Class', 'Marcedes-Benc', CarClass.italianSuper, 82723.0, 90, 'assets/images/car_morcedessklas.png'),
      ('Lamborgini Huracano', 'Lamborgini', CarClass.italianSuper, 18500000.0, 160, null),
      ('Ferraro Californio Spider', 'Ferraro', CarClass.italianSuper, 22000000.0, 175, null),
      ('Porsch 911 GT3 RS', 'Porsch', CarClass.classicRetro, 16000000.0, 145, null),
      ('Lamborgini Aventadore SVJ', 'Lamborgini', CarClass.italianSuper, 34000000.0, 240, null),
      ('F40 LM Competizione', 'Ferrari', CarClass.italianSuper, 36000000.0, 220, null),
      ('Chiron Pur Sport Edition', 'Bugatti', CarClass.hyperExotic, 120000000.0, 420, null),
      ('Jesko Attack Carbon', 'Koenigsegg', CarClass.hyperExotic, 145000000.0, 480, null),
      ('Huayra BC Roadster', 'Pagani', CarClass.hyperExotic, 105000000.0, 380, null),
    ];

    final pool = isLuxuryUnlocked ? [...standard, ...luxury] : [...standard];
    pool.shuffle(rng);
    final chosen = pool.take(4).toList();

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
    return s;
  }
}

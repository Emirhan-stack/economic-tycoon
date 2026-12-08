import 'dart:math' as math;
import 'package:flutter/material.dart';

enum BusinessLocation {
  quietAlley('quietAlley'),
  busyAvenue('busyAvenue'),
  shoppingMall('shoppingMall'),
  capitalPlaza('capitalPlaza');

  final String rawValue;
  const BusinessLocation(this.rawValue);

  static BusinessLocation fromRaw(String? raw) {
    for (final loc in BusinessLocation.values) {
      if (loc.rawValue == raw) return loc;
    }
    return BusinessLocation.quietAlley;
  }

  String get title {
    switch (this) {
      case BusinessLocation.quietAlley:
        return 'Kuytu Mahalle';
      case BusinessLocation.busyAvenue:
        return 'İşlek Cadde';
      case BusinessLocation.shoppingMall:
        return 'AVM & Rezidans';
      case BusinessLocation.capitalPlaza:
        return 'Başkent Vadisi';
    }
  }

  String get fullTitle {
    switch (this) {
      case BusinessLocation.quietAlley:
        return 'Kuytu Mahalle / Ara Sokak';
      case BusinessLocation.busyAvenue:
        return 'İşlek Cadde / Çarşı';
      case BusinessLocation.shoppingMall:
        return 'AVM & Prestij Rezidans';
      case BusinessLocation.capitalPlaza:
        return 'Başkent & Finans Vadisi';
    }
  }

  IconData get icon {
    switch (this) {
      case BusinessLocation.quietAlley:
        return Icons.home_rounded;
      case BusinessLocation.busyAvenue:
        return Icons.storefront_rounded;
      case BusinessLocation.shoppingMall:
        return Icons.apartment_rounded;
      case BusinessLocation.capitalPlaza:
        return Icons.account_balance_rounded;
    }
  }

  double get multiplier {
    switch (this) {
      case BusinessLocation.quietAlley:
        return 1.0;
      case BusinessLocation.busyAvenue:
        return 2.8;
      case BusinessLocation.shoppingMall:
        return 6.5;
      case BusinessLocation.capitalPlaza:
        return 15.0;
    }
  }

  double get rentAndTaxRate {
    switch (this) {
      case BusinessLocation.quietAlley:
        return 0.05;
      case BusinessLocation.busyAvenue:
        return 0.12;
      case BusinessLocation.shoppingMall:
        return 0.20;
      case BusinessLocation.capitalPlaza:
        return 0.25;
    }
  }

  double get costFactor {
    switch (this) {
      case BusinessLocation.quietAlley:
        return 0.0;
      case BusinessLocation.busyAvenue:
        return 0.5;
      case BusinessLocation.shoppingMall:
        return 1.8;
      case BusinessLocation.capitalPlaza:
        return 5.0;
    }
  }

  String get descriptionText {
    switch (this) {
      case BusinessLocation.quietAlley:
        return 'Düşük kira, mütevazı mahalle müşteri kitlesi (1.0x).';
      case BusinessLocation.busyAvenue:
        return 'Yoğun yaya trafiği ve esnaf sirkülasyonu (2.8x ciro).';
      case BusinessLocation.shoppingMall:
        return 'Yüksek harcama yapan lüks müşteri profili (6.5x ciro).';
      case BusinessLocation.capitalPlaza:
        return 'Şehrin kalbi, kurumsal devasa nakit akışı (15.0x ciro).';
    }
  }
}

class BusinessItem {
  final String id;
  final String name;
  final IconData icon;
  final double cost;
  final double incomeBonusPerHour;
  bool isPurchased;

  BusinessItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.cost,
    required this.incomeBonusPerHour,
    this.isPurchased = false,
  });

  double get incomeBonusPerSecond => incomeBonusPerHour / 3600.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'isPurchased': isPurchased,
      };
}

class BusinessBranchOption {
  final String name;
  final IconData icon;
  final String descriptionText;
  final List<BusinessItem> items;

  BusinessBranchOption({
    required this.name,
    required this.icon,
    required this.descriptionText,
    required this.items,
  });
}

class IdleBusiness {
  final String id;
  final String name;
  final String category;
  final IconData icon;
  int level;
  final double baseCost;
  final double baseIncomePerHour;
  final double costMultiplier;
  BusinessLocation selectedLocation;
  String? selectedBranch;
  final List<BusinessBranchOption>? branchOptions;
  final List<BusinessItem> items;
  DateTime? upgradeFinishTimestamp;
  int? targetUpgradeLevel;
  String? assignedExecutiveId;
  double totalRevenueGenerated;

  IdleBusiness({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    this.level = 0,
    required this.baseCost,
    required this.baseIncomePerHour,
    this.costMultiplier = 1.15,
    this.selectedLocation = BusinessLocation.quietAlley,
    this.selectedBranch,
    this.branchOptions,
    this.items = const [],
    this.upgradeFinishTimestamp,
    this.targetUpgradeLevel,
    this.assignedExecutiveId,
    this.totalRevenueGenerated = 0.0,
  });

  bool get isUpgrading {
    final finish = upgradeFinishTimestamp;
    if (finish == null) return false;
    return finish.isAfter(DateTime.now());
  }

  bool get isUnderConstruction => isUpgrading;

  double remainingUpgradeSeconds([DateTime? now]) {
    final finish = upgradeFinishTimestamp;
    if (finish == null) return 0;
    final diff = finish.difference(now ?? DateTime.now()).inMilliseconds / 1000.0;
    return math.max(0.0, diff);
  }

  bool get isUnlocked => level > 0 || isUpgrading;

  double get upgradeCost {
    if (level == 0) return baseCost;
    return baseCost * math.pow(costMultiplier, level);
  }

  double upgradeDuration(int targetLvl) {
    switch (targetLvl) {
      case 1:
        return 0.0;
      case 2:
        return 120.0;
      case 3:
        return 300.0;
      case 4:
        return 600.0;
      case 5:
        return 1200.0;
      case 6:
        return 2100.0;
      case 7:
        return 3000.0;
      default:
        return 3600.0;
    }
  }

  List<BusinessItem> get activeItems {
    if (selectedBranch != null && branchOptions != null) {
      for (final opt in branchOptions!) {
        if (opt.name == selectedBranch) return opt.items;
      }
    }
    return items;
  }

  double get itemsIncomeBonusPerHour {
    double total = 0.0;
    for (final item in activeItems) {
      if (item.isPurchased) total += item.incomeBonusPerHour;
    }
    return total;
  }

  double get grossIncomePerHour {
    if (level <= 0) return 0.0;
    final levelMultiplier = 1.0 + (level - 1) * 0.40;
    final locMultiplier = selectedLocation.multiplier;
    final baseWithLevel = baseIncomePerHour * levelMultiplier * locMultiplier;
    final itemsHourly = itemsIncomeBonusPerHour * locMultiplier;
    return baseWithLevel + itemsHourly;
  }

  double get rentAndTaxPerHour =>
      grossIncomePerHour * selectedLocation.rentAndTaxRate;

  double get totalIncomePerHour =>
      math.max(0.0, grossIncomePerHour - rentAndTaxPerHour);

  double get totalIncomePerSecond => totalIncomePerHour / 3600.0;

  void startUpgrade({double speedDiscount = 0.0}) {
    final nextLvl = level == 0 ? 1 : level + 1;
    final rawDuration = upgradeDuration(nextLvl);
    final duration = rawDuration * (1.0 - speedDiscount.clamp(0.0, 0.7));
    if (duration <= 0) {
      level = nextLvl;
      upgradeFinishTimestamp = null;
      targetUpgradeLevel = null;
    } else {
      targetUpgradeLevel = nextLvl;
      upgradeFinishTimestamp =
          DateTime.now().add(Duration(milliseconds: (duration * 1000).round()));
    }
  }

  bool checkAndCompleteUpgrade() {
    final target = targetUpgradeLevel;
    final finish = upgradeFinishTimestamp;
    if (target == null || finish == null) return false;
    if (!DateTime.now().isBefore(finish)) {
      level = target;
      upgradeFinishTimestamp = null;
      targetUpgradeLevel = null;
      return true;
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'level': level,
        'selectedLocation': selectedLocation.rawValue,
        'selectedBranch': selectedBranch,
        'upgradeFinishTimestamp': upgradeFinishTimestamp?.toIso8601String(),
        'targetUpgradeLevel': targetUpgradeLevel,
        'assignedExecutiveId': assignedExecutiveId,
        'totalRevenueGenerated': totalRevenueGenerated,
        'purchasedItemIds': [
          for (final i in items)
            if (i.isPurchased) i.id,
          if (branchOptions != null)
            for (final b in branchOptions!)
              for (final i in b.items)
                if (i.isPurchased) i.id,
        ],
      };

  void applySavedJson(Map<String, dynamic> json) {
    level = (json['level'] as num?)?.toInt() ?? 0;
    selectedLocation =
        BusinessLocation.fromRaw(json['selectedLocation'] as String?);
    selectedBranch = json['selectedBranch'] as String? ?? selectedBranch;
    final ts = json['upgradeFinishTimestamp'] as String?;
    upgradeFinishTimestamp = ts != null ? DateTime.tryParse(ts) : null;
    targetUpgradeLevel = (json['targetUpgradeLevel'] as num?)?.toInt();
    assignedExecutiveId = json['assignedExecutiveId'] as String?;
    totalRevenueGenerated =
        (json['totalRevenueGenerated'] as num?)?.toDouble() ?? 0.0;

    final purchasedIds =
        ((json['purchasedItemIds'] as List?) ?? []).cast<String>().toSet();
    for (final item in items) {
      if (purchasedIds.contains(item.id)) item.isPurchased = true;
    }
    if (branchOptions != null) {
      for (final b in branchOptions!) {
        for (final item in b.items) {
          if (purchasedIds.contains(item.id)) item.isPurchased = true;
        }
      }
    }
  }

  static List<IdleBusiness> defaultBusinesses() => [
        IdleBusiness(
          id: 'grocery',
          name: 'Perakende & Gıda Girişimi',
          category: 'Gıda & Perakende',
          icon: Icons.shopping_basket_rounded,
          baseCost: 3500.0,
          baseIncomePerHour: 100.0,
          costMultiplier: 1.14,
          selectedBranch: 'Mahalle Manavı',
          branchOptions: [
            BusinessBranchOption(
              name: 'Mahalle Manavı',
              icon: Icons.eco_rounded,
              descriptionText:
                  'Düşük sermaye, hızlı dönüş, taze meyve/sebze tezgâhları',
              items: [
                BusinessItem(
                    id: 'g1',
                    name: 'Soğutmalı Meyve-Sebze Tezgâhı',
                    icon: Icons.kitchen_rounded,
                    cost: 1800.0,
                    incomeBonusPerHour: 30.0),
                BusinessItem(
                    id: 'g2',
                    name: 'Elektronik Terazi & Barkod',
                    icon: Icons.scale_rounded,
                    cost: 3600.0,
                    incomeBonusPerHour: 60.0),
                BusinessItem(
                    id: 'g3',
                    name: 'Doğal Ege Köy Ürünleri Reyonu',
                    icon: Icons.spa_rounded,
                    cost: 7500.0,
                    incomeBonusPerHour: 140.0),
                BusinessItem(
                    id: 'g4',
                    name: 'Elektrikli Paket Servis Motoru',
                    icon: Icons.pedal_bike_rounded,
                    cost: 15000.0,
                    incomeBonusPerHour: 280.0),
              ],
            ),
            BusinessBranchOption(
              name: 'Mahalle Bakkalı',
              icon: Icons.storefront_rounded,
              descriptionText:
                  'Dengeli paketli ürünler, temel gıda ve güvenilir esnaf bağı',
              items: [
                BusinessItem(
                    id: 'b1',
                    name: 'Cam Kapaklı Meşrubat Dolabı',
                    icon: Icons.local_cafe_rounded,
                    cost: 2200.0,
                    incomeBonusPerHour: 35.0),
                BusinessItem(
                    id: 'b2',
                    name: 'Fiyat Okuyucu & Barkod Sistemi',
                    icon: Icons.qr_code_scanner_rounded,
                    cost: 4200.0,
                    incomeBonusPerHour: 70.0),
                BusinessItem(
                    id: 'b3',
                    name: 'Şarküteri & Peynir Tezgâhı',
                    icon: Icons.restaurant_rounded,
                    cost: 8500.0,
                    incomeBonusPerHour: 160.0),
                BusinessItem(
                    id: 'b4',
                    name: 'Mahalle İçi Veresiye & Sipariş Hattı',
                    icon: Icons.phone_rounded,
                    cost: 17000.0,
                    incomeBonusPerHour: 310.0),
              ],
            ),
            BusinessBranchOption(
              name: 'Mini Süpermarket',
              icon: Icons.shopping_cart_rounded,
              descriptionText:
                  'Geniş reyon hacmi, ileride süpermarket zincirine evrilme potansiyeli',
              items: [
                BusinessItem(
                    id: 'm1',
                    name: 'Çift Hatlı Otomatik Kasa Bandı',
                    icon: Icons.credit_card_rounded,
                    cost: 3000.0,
                    incomeBonusPerHour: 50.0),
                BusinessItem(
                    id: 'm2',
                    name: 'Merkezi Soğutma & Klima Ağı',
                    icon: Icons.ac_unit_rounded,
                    cost: 5500.0,
                    incomeBonusPerHour: 95.0),
                BusinessItem(
                    id: 'm3',
                    name: 'Unlu Mamüller Fırın Reyonu',
                    icon: Icons.local_fire_department_rounded,
                    cost: 11000.0,
                    incomeBonusPerHour: 210.0),
                BusinessItem(
                    id: 'm4',
                    name: 'Genişletilmiş Depo & Tedarik Ağı',
                    icon: Icons.inventory_2_rounded,
                    cost: 22000.0,
                    incomeBonusPerHour: 420.0),
              ],
            ),
          ],
        ),
        IdleBusiness(
          id: 'stationery',
          name: 'Kırtasiye & Dijital Baskı',
          category: 'Eğitim & Hizmet',
          icon: Icons.edit_note_rounded,
          baseCost: 12000.0,
          baseIncomePerHour: 250.0,
          costMultiplier: 1.15,
          selectedBranch: 'Okul Kırtasiyesi',
          branchOptions: [
            BusinessBranchOption(
              name: 'Okul Kırtasiyesi',
              icon: Icons.menu_book_rounded,
              descriptionText:
                  'Okul kitapları, fotokopi, defter ve hobi/sanat reyonları',
              items: [
                BusinessItem(
                    id: 's1',
                    name: 'Renkli Lazer Dijital Fotokopi',
                    icon: Icons.print_rounded,
                    cost: 7000.0,
                    incomeBonusPerHour: 80.0),
                BusinessItem(
                    id: 's2',
                    name: 'Okul Kırtasiye Yıllık Anlaşması',
                    icon: Icons.description_rounded,
                    cost: 14000.0,
                    incomeBonusPerHour: 160.0),
                BusinessItem(
                    id: 's3',
                    name: 'Öğrenci Proje & Hobi Reyonu',
                    icon: Icons.view_in_ar_rounded,
                    cost: 28000.0,
                    incomeBonusPerHour: 320.0),
              ],
            ),
            BusinessBranchOption(
              name: 'Kurumsal Dijital Baskı',
              icon: Icons.adf_scanner_rounded,
              descriptionText:
                  'Kurumsal matbaa, endüstriyel ozalit ve 3D prototipleme',
              items: [
                BusinessItem(
                    id: 's4',
                    name: 'Endüstriyel Geniş Format Plotter',
                    icon: Icons.print_rounded,
                    cost: 8000.0,
                    incomeBonusPerHour: 100.0),
                BusinessItem(
                    id: 's5',
                    name: 'Promosyon & Kurumsal Matbaa',
                    icon: Icons.newspaper_rounded,
                    cost: 16000.0,
                    incomeBonusPerHour: 190.0),
                BusinessItem(
                    id: 's6',
                    name: '3D Prototip & Model Atölyesi',
                    icon: Icons.layers_rounded,
                    cost: 32000.0,
                    incomeBonusPerHour: 380.0),
              ],
            ),
          ],
        ),
        IdleBusiness(
          id: 'transport',
          name: 'Ulaşım & Seyahat Hattı',
          category: 'Ulaşım & Taşımacılık',
          icon: Icons.directions_car_rounded,
          baseCost: 40000.0,
          baseIncomePerHour: 650.0,
          costMultiplier: 1.15,
          selectedBranch: 'Sarı Taksi Durağı',
          branchOptions: [
            BusinessBranchOption(
              name: 'Sarı Taksi Durağı',
              icon: Icons.local_taxi_rounded,
              descriptionText:
                  'Bireysel yolcu döngüsü, bahşiş ve havalimanı transferleri',
              items: [
                BusinessItem(
                    id: 't1',
                    name: 'Sarı Sedan Taksi Aracı',
                    icon: Icons.directions_car_filled_rounded,
                    cost: 22000.0,
                    incomeBonusPerHour: 220.0),
                BusinessItem(
                    id: 't2',
                    name: 'Dijital Akıllı Taksimetre & POS',
                    icon: Icons.speed_rounded,
                    cost: 45000.0,
                    incomeBonusPerHour: 450.0),
                BusinessItem(
                    id: 't3',
                    name: 'Havalimanı Merkezi Durak Hakkı',
                    icon: Icons.location_on_rounded,
                    cost: 90000.0,
                    incomeBonusPerHour: 900.0),
              ],
            ),
            BusinessBranchOption(
              name: 'Minibüs Hattı',
              icon: Icons.directions_bus_rounded,
              descriptionText:
                  'Yüksek yolcu kapasitesi, kesintisiz durak doluluğu',
              items: [
                BusinessItem(
                    id: 'm1_tr',
                    name: '18 Kişilik Modern Minibüs',
                    icon: Icons.directions_bus_filled_rounded,
                    cost: 25000.0,
                    incomeBonusPerHour: 250.0),
                BusinessItem(
                    id: 'm2_tr',
                    name: 'Yoğun Güzergah Hat İhalesi',
                    icon: Icons.alt_route_rounded,
                    cost: 50000.0,
                    incomeBonusPerHour: 500.0),
                BusinessItem(
                    id: 'm3_tr',
                    name: 'Havalı Korna & Ses Sistemi',
                    icon: Icons.volume_up_rounded,
                    cost: 95000.0,
                    incomeBonusPerHour: 1000.0),
              ],
            ),
            BusinessBranchOption(
              name: 'VIP Transfer Filosu',
              icon: Icons.airport_shuttle_rounded,
              descriptionText:
                  'Lüks otel müşterileri, diplomatik ve VIP transfer rotaları',
              items: [
                BusinessItem(
                    id: 'v1',
                    name: 'Karartmalı Lüks VIP Minibüs',
                    icon: Icons.airport_shuttle_rounded,
                    cost: 30000.0,
                    incomeBonusPerHour: 300.0),
                BusinessItem(
                    id: 'v2',
                    name: '5 Yıldızlı Otel Taşıma Sözleşmesi',
                    icon: Icons.hotel_rounded,
                    cost: 60000.0,
                    incomeBonusPerHour: 650.0),
                BusinessItem(
                    id: 'v3',
                    name: 'Şehirlerarası Özel VIP Rota Ağı',
                    icon: Icons.public_rounded,
                    cost: 120000.0,
                    incomeBonusPerHour: 1300.0),
              ],
            ),
          ],
        ),
        IdleBusiness(
          id: 'farm',
          name: 'Organik Tarım Çiftliği & Besicilik',
          category: 'Tarım & Hayvancılık',
          icon: Icons.agriculture_rounded,
          baseCost: 110000.0,
          baseIncomePerHour: 950.0,
          costMultiplier: 1.16,
          items: [
            BusinessItem(
                id: 'f1',
                name: 'Akıllı Damla Sulama Serası',
                icon: Icons.water_drop_rounded,
                cost: 65000.0,
                incomeBonusPerHour: 250.0),
            BusinessItem(
                id: 'f2',
                name: 'Yeni Nesil Traktör Filosu',
                icon: Icons.agriculture_rounded,
                cost: 130000.0,
                incomeBonusPerHour: 550.0),
            BusinessItem(
                id: 'f3',
                name: 'Otomatik Süt Sağım Ünitesi',
                icon: Icons.air_rounded,
                cost: 250000.0,
                incomeBonusPerHour: 1100.0),
          ],
        ),
        IdleBusiness(
          id: 'cafe',
          name: '3. Nesil Kafe & Gurme Restoran',
          category: 'Gastronomi & Hizmet',
          icon: Icons.local_cafe_rounded,
          baseCost: 280000.0,
          baseIncomePerHour: 1400.0,
          costMultiplier: 1.16,
          items: [
            BusinessItem(
                id: 'c1',
                name: 'İtalyan Çift Gruplu Espresso Makineleri',
                icon: Icons.local_fire_department_rounded,
                cost: 140000.0,
                incomeBonusPerHour: 350.0),
            BusinessItem(
                id: 'c2',
                name: 'Fransız Pastane Vitrini',
                icon: Icons.cake_rounded,
                cost: 300000.0,
                incomeBonusPerHour: 650.0),
            BusinessItem(
                id: 'c3',
                name: 'Boğaz Manzaralı Açık Teras',
                icon: Icons.beach_access_rounded,
                cost: 600000.0,
                incomeBonusPerHour: 1200.0),
            BusinessItem(
                id: 'c4',
                name: 'Franchise (Bayilik) Ağı',
                icon: Icons.apartment_rounded,
                cost: 1200000.0,
                incomeBonusPerHour: 2500.0),
          ],
        ),
        IdleBusiness(
          id: 'auto_gallery',
          name: 'Oto Galeri & Lüks Showroom',
          category: 'Otomotiv Ticareti',
          icon: Icons.directions_car_filled_rounded,
          baseCost: 1800000.0,
          baseIncomePerHour: 0.0,
          costMultiplier: 1.17,
          items: [
            BusinessItem(
                id: 'ag1',
                name: 'Oto Ekspertiz & Muayene İstasyonu',
                icon: Icons.build_rounded,
                cost: 950000.0,
                incomeBonusPerHour: 0.0),
            BusinessItem(
                id: 'ag2',
                name: 'Cam Kaplı Lüks Showroom Katı',
                icon: Icons.auto_awesome_rounded,
                cost: 2200000.0,
                incomeBonusPerHour: 0.0),
            BusinessItem(
                id: 'ag3',
                name: 'İthal Süper Spor Araç Satış Lisansı',
                icon: Icons.electric_car_rounded,
                cost: 4500000.0,
                incomeBonusPerHour: 0.0),
          ],
        ),
        IdleBusiness(
          id: 'tech_company',
          name: 'Teknoloji & Mobil Yazılım Şirketi',
          category: 'Bilişim & İnovasyon',
          icon: Icons.laptop_mac_rounded,
          baseCost: 6500000.0,
          baseIncomePerHour: 150000.0,
          costMultiplier: 1.17,
          items: [
            BusinessItem(
                id: 'tc1',
                name: 'Global Mobil Oyun Lansmanı',
                icon: Icons.sports_esports_rounded,
                cost: 3500000.0,
                incomeBonusPerHour: 120000.0),
            BusinessItem(
                id: 'tc2',
                name: 'Kurumsal Yapay Zeka SaaS Platformu',
                icon: Icons.psychology_rounded,
                cost: 8000000.0,
                incomeBonusPerHour: 280000.0),
            BusinessItem(
                id: 'tc3',
                name: 'Silikon Vadisi Ar-Ge Merkezi',
                icon: Icons.public_rounded,
                cost: 18000000.0,
                incomeBonusPerHour: 650000.0),
          ],
        ),
        IdleBusiness(
          id: 'factory',
          name: 'Endüstriyel İmalat Fabrikası',
          category: 'Ağır Sanayi & İmalat',
          icon: Icons.precision_manufacturing_rounded,
          baseCost: 20000000.0,
          baseIncomePerHour: 450000.0,
          costMultiplier: 1.18,
          items: [
            BusinessItem(
                id: 'fa1',
                name: 'CNC Robotik Montaj Bandı',
                icon: Icons.build_circle_rounded,
                cost: 12000000.0,
                incomeBonusPerHour: 380000.0),
            BusinessItem(
                id: 'fa2',
                name: 'Avrupa İhracat Konteyner Sözleşmesi',
                icon: Icons.inventory_2_rounded,
                cost: 25000000.0,
                incomeBonusPerHour: 850000.0),
            BusinessItem(
                id: 'fa3',
                name: 'Yarı İletken & Mikroçip Laboratuvarı',
                icon: Icons.memory_rounded,
                cost: 50000000.0,
                incomeBonusPerHour: 1800000.0),
          ],
        ),
        IdleBusiness(
          id: 'logistics',
          name: 'Lojistik & Tır Taşımacılığı Filosu',
          category: 'Uluslararası Taşımacılık',
          icon: Icons.local_shipping_rounded,
          baseCost: 50000000.0,
          baseIncomePerHour: 1100000.0,
          costMultiplier: 1.18,
          items: [
            BusinessItem(
                id: 'lg1',
                name: '40 Araçlık Çekici Tır Filosu',
                icon: Icons.local_shipping_rounded,
                cost: 28000000.0,
                incomeBonusPerHour: 950000.0),
            BusinessItem(
                id: 'lg2',
                name: 'Gümrüklü Soğuk Zincir Dağıtım Merkezi',
                icon: Icons.warehouse_rounded,
                cost: 60000000.0,
                incomeBonusPerHour: 2200000.0),
            BusinessItem(
                id: 'lg3',
                name: 'Otonom Rota & Uydu Takip Ağı',
                icon: Icons.satellite_alt_rounded,
                cost: 120000000.0,
                incomeBonusPerHour: 4500000.0),
          ],
        ),
        IdleBusiness(
          id: 'construction',
          name: 'İnşaat & Rezidans Müteahhitliği',
          category: 'Gayrimenkul Geliştirme',
          icon: Icons.domain_rounded,
          baseCost: 120000000.0,
          baseIncomePerHour: 2800000.0,
          costMultiplier: 1.19,
          items: [
            BusinessItem(
                id: 'cn1',
                name: 'Kule Vinç & Ağır Şantiye Parkı',
                icon: Icons.construction_rounded,
                cost: 65000000.0,
                incomeBonusPerHour: 2200000.0),
            BusinessItem(
                id: 'cn2',
                name: 'Levent 50 Katlı Lüks Rezidans Kulesi',
                icon: Icons.location_city_rounded,
                cost: 140000000.0,
                incomeBonusPerHour: 5000000.0),
            BusinessItem(
                id: 'cn3',
                name: 'Sahil Şeridi AVM & Marina Projesi',
                icon: Icons.waves_rounded,
                cost: 300000000.0,
                incomeBonusPerHour: 11000000.0),
          ],
        ),
        IdleBusiness(
          id: 'film_media',
          name: 'Film Yapım & Dijital Medya Devi',
          category: 'Medya & Sinema',
          icon: Icons.movie_creation_rounded,
          baseCost: 280000000.0,
          baseIncomePerHour: 6500000.0,
          costMultiplier: 1.19,
          items: [
            BusinessItem(
                id: 'fm1',
                name: 'Dev Prodüksiyon Film Platosu',
                icon: Icons.videocam_rounded,
                cost: 150000000.0,
                incomeBonusPerHour: 5000000.0),
            BusinessItem(
                id: 'fm2',
                name: 'Küresel Dijital Dizi/Film Platformu',
                icon: Icons.live_tv_rounded,
                cost: 320000000.0,
                incomeBonusPerHour: 11000000.0),
            BusinessItem(
                id: 'fm3',
                name: 'Gişe Rekortmeni Sinema Serisi',
                icon: Icons.star_rounded,
                cost: 680000000.0,
                incomeBonusPerHour: 24000000.0),
          ],
        ),
        IdleBusiness(
          id: 'energy',
          name: 'Güneş & Rüzgar Santralleri',
          category: 'Yeşil Enerji & Şebeke',
          icon: Icons.bolt_rounded,
          baseCost: 600000000.0,
          baseIncomePerHour: 14000000.0,
          costMultiplier: 1.20,
          items: [
            BusinessItem(
                id: 'en1',
                name: '100 MW Kapasiteli Rüzgar Türbin Parkı',
                icon: Icons.wind_power_rounded,
                cost: 320000000.0,
                incomeBonusPerHour: 11000000.0),
            BusinessItem(
                id: 'en2',
                name: 'Mega Güneş Paneli Tarlaları',
                icon: Icons.wb_sunny_rounded,
                cost: 700000000.0,
                incomeBonusPerHour: 25000000.0),
            BusinessItem(
                id: 'en3',
                name: 'Endüstriyel Mega Batarya Depolaması',
                icon: Icons.battery_charging_full_rounded,
                cost: 1400000000.0,
                incomeBonusPerHour: 50000000.0),
          ],
        ),
        IdleBusiness(
          id: 'football_club',
          name: 'Süper Lig Futbol & Spor Kulübü',
          category: 'Spor & Gösteri Dünyası',
          icon: Icons.sports_soccer_rounded,
          baseCost: 1200000000.0,
          baseIncomePerHour: 30000000.0,
          costMultiplier: 1.20,
          items: [
            BusinessItem(
                id: 'fc1',
                name: '60.000 Kişilik Akıllı Hibrit Stadyum',
                icon: Icons.stadium_rounded,
                cost: 700000000.0,
                incomeBonusPerHour: 22000000.0),
            BusinessItem(
                id: 'fc2',
                name: 'Dünya Yıldızı Forvet & Şampiyonlar Kadrosu',
                icon: Icons.verified_user_rounded,
                cost: 1500000000.0,
                incomeBonusPerHour: 55000000.0),
            BusinessItem(
                id: 'fc3',
                name: 'Global TV Yayın Hakları & Şampiyonluk',
                icon: Icons.emoji_events_rounded,
                cost: 3200000000.0,
                incomeBonusPerHour: 115000000.0),
          ],
        ),
        IdleBusiness(
          id: 'oil_refinery',
          name: 'Petrol Rafinerisi & Doğalgaz Sondajı',
          category: 'Petrol & Ağır Emtia',
          icon: Icons.oil_barrel_rounded,
          baseCost: 2500000000.0,
          baseIncomePerHour: 65000000.0,
          costMultiplier: 1.21,
          items: [
            BusinessItem(
                id: 'or1',
                name: 'Açık Deniz Sondaj Platformu',
                icon: Icons.water_rounded,
                cost: 1400000000.0,
                incomeBonusPerHour: 45000000.0),
            BusinessItem(
                id: 'or2',
                name: 'Ham Petrol İşleme & Kraking Kulesi',
                icon: Icons.factory_rounded,
                cost: 3000000000.0,
                incomeBonusPerHour: 100000000.0),
            BusinessItem(
                id: 'or3',
                name: 'Süpertanker Ham Petrol Filosu',
                icon: Icons.directions_boat_rounded,
                cost: 6000000000.0,
                incomeBonusPerHour: 200000000.0),
          ],
        ),
        IdleBusiness(
          id: 'private_bank',
          name: 'Özel Yatırım Bankası & Finans Devi',
          category: 'Bankacılık & Varlık Yönetimi',
          icon: Icons.account_balance_rounded,
          baseCost: 5500000000.0,
          baseIncomePerHour: 150000000.0,
          costMultiplier: 1.21,
          items: [
            BusinessItem(
                id: 'pb1',
                name: 'Uluslararası Bankacılık & Swift Lisansı',
                icon: Icons.security_rounded,
                cost: 3000000000.0,
                incomeBonusPerHour: 100000000.0),
            BusinessItem(
                id: 'pb2',
                name: 'Merkez Bankası Hazine Bono Masası',
                icon: Icons.payments_rounded,
                cost: 6500000000.0,
                incomeBonusPerHour: 220000000.0),
            BusinessItem(
                id: 'pb3',
                name: 'Küresel Özel Sermaye (Private Equity) Fonu',
                icon: Icons.trending_up_rounded,
                cost: 13000000000.0,
                incomeBonusPerHour: 450000000.0),
          ],
        ),
        IdleBusiness(
          id: 'airline',
          name: 'Uluslararası Havayolu Şirketi',
          category: 'Havacılık & Zirve',
          icon: Icons.flight_rounded,
          baseCost: 12000000000.0,
          baseIncomePerHour: 350000000.0,
          costMultiplier: 1.22,
          items: [
            BusinessItem(
                id: 'al1',
                name: 'Geniş Gövdeli Kıtalararası Jet Uçak Filosu',
                icon: Icons.flight_takeoff_rounded,
                cost: 7000000000.0,
                incomeBonusPerHour: 250000000.0),
            BusinessItem(
                id: 'al2',
                name: 'Londra - New York - Tokyo Prestij Slotları',
                icon: Icons.public_rounded,
                cost: 15000000000.0,
                incomeBonusPerHour: 550000000.0),
            BusinessItem(
                id: 'al3',
                name: 'Özel Havalimanı Terminali & Lüks Hangar',
                icon: Icons.workspace_premium_rounded,
                cost: 30000000000.0,
                incomeBonusPerHour: 1100000000.0),
          ],
        ),
      ];
}

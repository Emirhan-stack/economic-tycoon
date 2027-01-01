import 'package:economic_tycoon/engines/casino_engine.dart';
import 'package:economic_tycoon/engines/economy_manager.dart';
import 'package:economic_tycoon/models/asset_type.dart';
import 'package:economic_tycoon/models/bank_loan_models.dart';
import 'package:economic_tycoon/models/daily_quest_models.dart';
import 'package:economic_tycoon/models/real_estate_models.dart';
import 'package:economic_tycoon/models/showroom_models.dart';
import 'package:economic_tycoon/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Theme mode and haptic preference persist across updates', () async {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    expect(manager.themeMode, ThemeMode.system);
    expect(manager.hapticEnabled, isTrue);

    await manager.setThemeMode(ThemeMode.light);
    await manager.setHapticEnabled(false);

    expect(manager.themeMode, ThemeMode.light);
    expect(manager.hapticEnabled, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('economic_tycoon_theme_mode'), 'light');
    expect(prefs.getBool('economic_tycoon_haptic_enabled'), isFalse);
  });

  test('Tap, market buy/sell, limit orders and activity log work cleanly', () {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    final tapRes = manager.tapToEarn();
    expect(tapRes.amount, greaterThan(0));
    expect(manager.totalTapsCount, 1);
    expect(manager.totalTapEarnings, closeTo(tapRes.amount, 0.001));

    final tapQuest = manager.dailyQuestState.quests
        .firstWhere((q) => q.type == DailyQuestType.tapCount);
    expect(tapQuest.currentCount, 1);

    manager.playerCash = 100000.0;
    manager.buyAsset(AssetType.currency, 10.0);
    expect(manager.portfolio[AssetType.currency], 10.0);
    expect(manager.totalTradesCount, 1);
    expect(manager.activityLog, isNotEmpty);

    final orderRes = manager.placeLimitOrder(
      asset: AssetType.currency,
      isBuy: false,
      targetPrice: 9999.0,
      quantity: 5.0,
    );
    expect(orderRes.success, isTrue);
    expect(manager.limitOrders.length, 1);

    manager.cancelLimitOrder(manager.limitOrders.first.id);
    expect(manager.limitOrders, isEmpty);

    manager.sellAsset(AssetType.currency, 10.0);
    expect(manager.portfolio[AssetType.currency], 0.0);
    expect(manager.totalTradesCount, 2);
  });

  test('Bank loan borrow, payoff and IPO progression behave accurately', () {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    final pkg = LoanPackageTier.predefinedTiers.first;
    final loanRes = manager.borrowLoan(pkg, 100000.0);
    expect(loanRes.success, isTrue);
    expect(manager.bankState.activeLoans.length, 1);
    expect(manager.playerCash, closeTo(100000.0, 0.01));

    manager.playerCash += 50000.0;
    final payoffRes =
        manager.payOffLoanEarly(manager.bankState.activeLoans.first.id);
    expect(payoffRes.success, isTrue);
    expect(manager.bankState.activeLoans, isEmpty);

    // Below IPO threshold should fail
    expect(manager.canPerformIpo, isFalse);
    expect(manager.performIpo().success, isFalse);

    // Above IPO threshold should succeed and boost multiplier
    manager.playerCash = manager.nextIpoRequirement + 1000.0;
    manager.updateNetWorth();
    expect(manager.canPerformIpo, isTrue);

    final ipoRes = manager.performIpo();
    expect(ipoRes.success, isTrue);
    expect(manager.ipoCount, 1);
    expect(manager.ipoMultiplier, closeTo(1.35, 0.001));
  });

  test('Bank loan 5-layer limits enforce score, ceiling, installment, cooldown and default locks', () {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    // 1. Starter Findeks should be 900 (Fleet 1100 locked, KOBI 600 open)
    expect(manager.bankState.creditScore, 900);
    final fleetTier = LoanPackageTier.predefinedTiers[1];
    expect(manager.borrowLoan(fleetTier, 100000.0).success, isFalse);

    // 2. Debt ceiling blocks over-borrowing beyond 250K starter limit
    final kobiTier = LoanPackageTier.predefinedTiers.first;
    expect(manager.borrowLoan(kobiTier, 300000.0).success, isFalse);

    // 3. Valid starter loan succeeds and triggers cooldown
    expect(manager.borrowLoan(kobiTier, 100000.0).success, isTrue);
    expect(manager.bankState.cooldownRemainingSeconds, greaterThan(0));
    expect(manager.borrowLoan(kobiTier, 50000.0).success, isFalse);

    // 4. Bypass cooldown to verify active loan count limit (max 2)
    manager.bankState.lastLoanTakenAt =
        DateTime.now().subtract(const Duration(minutes: 5));
    expect(manager.borrowLoan(kobiTier, 50000.0).success, isTrue);
    manager.bankState.lastLoanTakenAt =
        DateTime.now().subtract(const Duration(minutes: 5));
    expect(manager.borrowLoan(kobiTier, 20000.0).success, isFalse);

    // 5. Defaulted loan blocks borrowing even when slots open
    manager.bankState.activeLoans.removeLast();
    manager.bankState.activeLoans.first.isDefaulted = true;
    expect(manager.borrowLoan(kobiTier, 20000.0).success, isFalse);
  });

  test('Real estate buying, renovation, construction synergy, tenant strategy and selling work', () {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    // 1. Insufficient funds fails
    expect(manager.buyRealEstate('re_studio_flat').success, isFalse);

    // 2. Construction business provides purchase discount & buying updates net worth + rent
    final constructionBiz = manager.clickerState.businesses
        .firstWhere((b) => b.id == 'construction');
    constructionBiz.level = 1;
    expect(manager.realEstateConstructionDiscount, closeTo(0.08, 0.001));

    manager.playerCash = 5000000.0;
    final buyRes = manager.buyRealEstate('re_studio_flat');
    expect(buyRes.success, isTrue);
    final studio = manager.realEstateState.findById('re_studio_flat')!;
    expect(studio.ownedUnits, 1);
    expect(manager.totalRealEstateValue, greaterThan(0.0));
    expect(manager.totalRealEstateHourlyRent, greaterThan(0.0));
    expect(manager.effectivePassiveIncomePerHour,
        greaterThanOrEqualTo(manager.totalRealEstateHourlyRent));

    // 3. Renovation increases hourly rent and appraisal value
    final rentBefore = manager.totalRealEstateHourlyRent;
    final valBefore = studio.unitAppraisalValue;
    expect(manager.renovateRealEstate('re_studio_flat').success, isTrue);
    expect(studio.renovationLevel, 1);
    expect(manager.totalRealEstateHourlyRent, greaterThan(rentBefore));
    expect(studio.unitAppraisalValue, greaterThan(valBefore));

    // 4. Short-term tenant strategy applies 1.35x multiplier
    final rentCorporate = manager.totalRealEstateHourlyRent;
    manager.setRealEstateTenantStrategy(
        're_studio_flat', TenantStrategy.shortTerm);
    expect(manager.totalRealEstateHourlyRent,
        closeTo(rentCorporate * 1.35, 1.0));

    // 5. Selling refunds appraisal value and resets renovation when last unit sold
    final cashBeforeSell = manager.playerCash;
    final expectedProceeds = studio.unitAppraisalValue;
    final sellRes = manager.sellRealEstate('re_studio_flat');
    expect(sellRes.success, isTrue);
    expect(studio.ownedUnits, 0);
    expect(studio.renovationLevel, 0);
    expect(manager.playerCash, closeTo(cashBeforeSell + expectedProceeds, 0.01));
  });

  test('Risk Odası slot and leveraged prediction log activity and update cash', () {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    manager.playerCash = 500000.0;
    final slotRes = manager.playSlotSpin(10000.0);
    expect(slotRes, isNotNull);
    expect(manager.activityLog.first.title, contains('Slot'));

    final flipRes = manager.playMarketCoinFlip(
      20000.0,
      MarketBetSide.bull,
      risk: PredictionRisk.leveraged3x,
    );
    expect(flipRes, isNotNull);
    if (flipRes!.won) {
      expect(flipRes.multiplier, closeTo(3.0, 0.001));
      expect(flipRes.netProfit, closeTo(40000.0, 0.01));
    } else {
      expect(flipRes.netProfit, closeTo(-20000.0, 0.01));
    }
  });

  test('Showroom 8 car classes, 28 fictional vehicles and legacy migration work', () {
    expect(CarClass.values.length, 8);
    expect(ShowroomState.standardCatalog.length, 16);
    expect(ShowroomState.luxuryCatalog.length, 12);

    // Eski italian_super sınıfı ve telifli dosya yolları geriye dönük uyumlu taşınmalı
    expect(CarClass.fromRaw('italian_super'), CarClass.superSport);
    expect(
      ShowroomCar.normalizeImageAsset('assets/images/car_alforamiofulia.png'),
      'assets/images/car_eko_hothatch.png',
    );
    expect(
      ShowroomCar.normalizeImageAsset('assets/images/car_zmwx4.png'),
      'assets/images/car_jdm_kurogane.png',
    );

    final cars = ShowroomState.generateSampleAuctionCars(isLuxuryUnlocked: true);
    expect(cars.length, 6);
    expect(cars.where((c) => c.imageAsset != null).length, greaterThanOrEqualTo(2));
  });

  test('Gallery/RealEstate dual-mode navigation and tutorial state persist cleanly',
      () async {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    expect(manager.isRealEstateNavMode, isFalse);
    expect(manager.hasSeenGallerySwitchTutorial, isFalse);

    await manager.toggleGalleryRealEstateMode();
    expect(manager.isRealEstateNavMode, isTrue);

    await manager.markGallerySwitchTutorialSeen();
    expect(manager.hasSeenGallerySwitchTutorial, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('economic_tycoon_nav_re_mode'), isTrue);
    expect(prefs.getBool('economic_tycoon_seen_gallery_switch_tutorial'), isTrue);

    await manager.resetGallerySwitchTutorial();
    expect(manager.hasSeenGallerySwitchTutorial, isFalse);
  });

  test('Save export and import restore player state safely', () async {
    final source = EconomyManager();
    addTearDown(source.dispose);
    source.playerCash = 777500.0;
    source.setProfileIdentity(
      newPlayerName: 'Kaan',
      newHoldingName: 'Kaan Ventures',
    );
    final raw = source.exportSaveJson();

    final restored = EconomyManager();
    addTearDown(restored.dispose);
    final badRes = await restored.importSaveJson('bozuk veri');
    expect(badRes.success, isFalse);

    final okRes = await restored.importSaveJson(raw);
    expect(okRes.success, isTrue);
    expect(restored.playerCash, closeTo(777500.0, 0.01));
    expect(restored.playerName, 'Kaan');
    expect(restored.holdingName, 'Kaan Ventures');
  });

  test('Notification toggle and sound option persist across updates', () async {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    expect(manager.notificationsEnabled, isTrue);
    expect(manager.notificationSound, NotificationSoundOption.vaultChime);

    await manager.setNotificationsEnabled(false);
    await manager.setNotificationSound(NotificationSoundOption.vipBell);

    expect(manager.notificationsEnabled, isFalse);
    expect(manager.notificationSound, NotificationSoundOption.vipBell);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('economic_tycoon_notifications_enabled'), isFalse);
    expect(prefs.getString('economic_tycoon_notification_sound'), 'vip_bell');
  });

  test('Sound toggle and 4-step starter tutorial progress & rewards persist',
      () async {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    expect(manager.soundEnabled, isTrue);
    await manager.setSoundEnabled(false);
    expect(manager.soundEnabled, isFalse);

    expect(manager.starterTutorialStep, 0);
    expect(manager.isStarterTutorialActive, isTrue);

    // Step 0 -> 5 taps -> +500 TL & step 1
    final cashStart = manager.playerCash;
    for (int i = 0; i < 5; i++) {
      manager.tapToEarn();
    }
    await Future<void>.delayed(Duration.zero);
    expect(manager.starterTutorialStep, 1);
    expect(manager.playerCash, greaterThanOrEqualTo(cashStart + 500.0));

    // Step 1 -> market buy -> +1000 TL & step 2
    manager.playerCash = 50000.0;
    manager.buyAsset(AssetType.currency, 1.0);
    await Future<void>.delayed(Duration.zero);
    expect(manager.starterTutorialStep, 2);

    // Step 2 -> toggle Galeri <-> Emlak -> step 3
    await manager.toggleGalleryRealEstateMode();
    expect(manager.starterTutorialStep, 3);
    expect(manager.hasSeenGallerySwitchTutorial, isTrue);

    // Step 3 -> complete holding step -> +10000 TL & step 4 (done)
    final cashBeforeGrad = manager.playerCash;
    await manager.completeStarterTutorialHoldingStep();
    expect(manager.starterTutorialStep, 4);
    expect(manager.isStarterTutorialActive, isFalse);
    expect(manager.playerCash, closeTo(cashBeforeGrad + 10000.0, 0.01));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('economic_tycoon_sound_enabled'), isFalse);
    expect(prefs.getInt('economic_tycoon_starter_tutorial_step'), 4);

    await manager.resetStarterTutorial();
    expect(manager.starterTutorialStep, 0);
    expect(manager.starterTutorialTapProgress, 0);
    expect(manager.hasSeenGallerySwitchTutorial, isFalse);
  });

  test('Showroom 4-tier license progression, timers and Holding synergy work',
      () {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    final s = manager.clickerState.showroomState;
    expect(s.licenseTier, 1);
    expect(s.isCarClassUnlocked(CarClass.economy), isTrue);
    expect(s.isCarClassUnlocked(CarClass.jdmStreet), isFalse);
    expect(s.isCarClassUnlocked(CarClass.hyperExotic), isFalse);

    // 30m license wait for tier 2
    expect(ShowroomState.licenseInfoFor(2).duration, const Duration(minutes: 30));
    expect(ShowroomState.licenseInfoFor(3).duration, const Duration(minutes: 60));
    expect(ShowroomState.licenseInfoFor(4).duration, const Duration(hours: 2));

    manager.playerCash = 5000000.0;
    final startRes = manager.startShowroomLicenseUpgrade();
    expect(startRes.success, isTrue);
    expect(s.isLicenseUpgrading, isTrue);
    expect(s.pendingLicenseTier, 2);

    // Complete after 31 minutes
    final finished = s.checkAndCompleteLicenseUpgrade(
      DateTime.now().add(const Duration(minutes: 31)),
    );
    expect(finished, isTrue);
    expect(s.licenseTier, 2);
    expect(s.isCarClassUnlocked(CarClass.jdmStreet), isTrue);

    // Holding auto_gallery business gives sale & restoration synergy
    final galBiz = manager.clickerState.businesses
        .firstWhere((b) => b.id == 'auto_gallery');
    galBiz.level = 2;
    expect(manager.autoGallerySaleBonusMultiplier, closeTo(1.10, 0.001));
    expect(manager.autoGalleryRestoreSpeedDiscount, closeTo(0.10, 0.001));

    // Rare collector car auto-detection
    final rareItem = ShowroomState.rareCollectorCatalog.first;
    final rareCar = ShowroomCar(
      name: rareItem.$1,
      brand: rareItem.$2,
      carClass: rareItem.$3,
      purchasePrice: rareItem.$4,
      baseMarketValue: rareItem.$4,
      engineCondition: 95,
      bodyCondition: 95,
      prestigePoints: rareItem.$5,
      imageAsset: rareItem.$6,
    );
    expect(rareCar.isRareCollector, isTrue);

    // Paid expertise charges 2% fee (min 2500) and unlocks report
    final marketCar = s.marketAuctionCars.first;
    expect(marketCar.hasPaidExpertise, isFalse);
    final expFee = marketCar.expertiseFee;
    expect(expFee, greaterThanOrEqualTo(2500.0));
    final cashBeforeExp = manager.playerCash;
    final expRes = manager.payForCarExpertise(marketCar.id);
    expect(expRes.success, isTrue);
    expect(marketCar.hasPaidExpertise, isTrue);
    expect(manager.playerCash, closeTo(cashBeforeExp - expFee, 0.01));
    expect(marketCar.expertiseFee, 0.0);
  });
}

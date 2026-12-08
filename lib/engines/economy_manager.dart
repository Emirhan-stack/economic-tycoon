import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/achievement_models.dart';
import '../models/asset_type.dart';
import '../models/bank_loan_models.dart';
import '../models/business_models.dart';
import '../models/clicker_state.dart';
import '../models/daily_streak_models.dart';
import '../models/executive_models.dart';
import '../models/game_time.dart';
import '../models/luxury_prestige_models.dart';
import '../models/market_news_event.dart';
import '../models/market_trend.dart';
import '../models/showroom_models.dart';
import '../models/wealth_level.dart';
import 'casino_engine.dart';
import 'economy_engine.dart';

class CardTransactionBadge {
  final String id;
  final String title;
  final double amount;
  final bool isBuy;
  final IconData icon;

  CardTransactionBadge({
    required this.title,
    required this.amount,
    required this.isBuy,
    required this.icon,
  }) : id = '${DateTime.now().microsecondsSinceEpoch}';
}

class TapResult {
  final double amount;
  final bool isCritical;
  final double multiplier;

  const TapResult({
    required this.amount,
    required this.isCritical,
    required this.multiplier,
  });
}

class OfflineEarningsReport {
  final double elapsedSeconds;
  final double totalEarned;
  final int activeBusinessesCount;

  const OfflineEarningsReport({
    required this.elapsedSeconds,
    required this.totalEarned,
    required this.activeBusinessesCount,
  });

  String get formattedElapsedTime {
    final totalMins = elapsedSeconds ~/ 60;
    final hours = totalMins ~/ 60;
    final minutes = totalMins % 60;
    if (hours >= 12) return '$hours saat (Maks. 12 saat birikti)';
    if (hours > 0) return '$hours saat $minutes dakika';
    if (minutes > 0) return '$minutes dakika';
    return '1 dakikadan az';
  }
}

class EconomyManager extends ChangeNotifier {
  static const String _storageKey = 'economic_tycoon_save_v2';
  static const String _themeModeKey = 'economic_tycoon_theme_mode';

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  final EconomyEngine _engine = EconomyEngine();
  final CasinoEngine casinoEngine = CasinoEngine();
  final Random _rng = Random();

  Timer? _timer;
  Timer? _secondTimer;
  int _ticksSinceLastNews = 0;
  int _autoSaveCounter = 0;

  Map<AssetType, AssetState> assetStates = {};
  MarketTrend activeTrend = MarketTrend.neutral;
  int trendRemainingSeconds = 60;
  MarketNewsEvent? latestNews;
  bool isRunning = false;

  GameTimeState gameTime = GameTimeState();
  int gameSpeedMultiplier = 1;

  IdleClickerState clickerState = IdleClickerState();

  ParodyPost? activeParodyPost;
  List<ParodyPost> parodyFeedHistory = [];

  double playerCash = 0.0;
  final ValueNotifier<double> cashNotifier = ValueNotifier<double>(0.0);
  final ValueNotifier<double> netWorthNotifier = ValueNotifier<double>(0.0);
  Map<AssetType, double> portfolio = {};
  Map<AssetType, double> portfolioCostBasis = {};
  double totalNetWorth = 0.0;
  WealthLevel wealthLevel = WealthLevel.current(0.0);

  WealthLevel? levelUpCelebration;
  String? monthlyDividendNotice;
  String? loanAlertNotice;
  CardTransactionBadge? lastTransactionBadge;
  GameAchievement? freshAchievementNotice;
  OfflineEarningsReport? pendingOfflineReport;

  DateTime lastBusinessHourlyPayoutDate = DateTime.now();

  BankSystemState bankState = BankSystemState();
  ExecutivePool executivePool = ExecutivePool();
  AchievementManager achievementManager = AchievementManager();
  LuxuryPrestigeState luxuryState = LuxuryPrestigeState();
  DailyStreakState streakState = DailyStreakState();

  EconomyManager() {
    for (final asset in AssetType.values) {
      portfolio[asset] = 0.0;
      portfolioCostBasis[asset] = 0.0;
    }

    final initialPost = ParodyPost.generateRandom(_rng);
    activeParodyPost = initialPost;
    parodyFeedHistory = [initialPost];
    assetStates = _engine.currentStates;
    activeTrend = _engine.activeTrend;
    updateNetWorth();

    loadGame();
    _loadThemePreference();
    streakState.checkStatus().then((_) => notifyListeners());
  }

  Future<void> _loadThemePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themeModeKey);
      final parsed = switch (saved) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      if (parsed != _themeMode) {
        _themeMode = parsed;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      await prefs.setString(_themeModeKey, raw);
    } catch (_) {}
  }

  CustomCardSkin? get activeCustomSkin => achievementManager.activeCustomSkin;

  double get realFinancialPortfolioValue {
    double val = 0.0;
    for (final entry in portfolio.entries) {
      final price =
          assetStates[entry.key]?.currentPrice ?? entry.key.initialPrice;
      val += price * entry.value;
    }
    return val;
  }

  bool get isClickPowerCapped =>
      clickerState.clickLevel >= wealthLevel.maxClickLevelCap;

  int get remainingClickPowerLevelsToCap =>
      max(0, wealthLevel.maxClickLevelCap - clickerState.clickLevel);

  void startEngine() {
    if (isRunning) return;
    isRunning = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _tick());

    _secondTimer?.cancel();
    _secondTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final hasActiveTimers =
          clickerState.businesses.any((b) => b.isUnderConstruction) ||
              clickerState.showroomState.inventoryCars
                  .any((c) => c.isRestoring) ||
              clickerState.showroomState.displayedCars
                  .any((c) => c.isRestoring);
      final completed = checkAndCompleteUpgrades();
      if (hasActiveTimers && !completed) {
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void stopEngine() {
    isRunning = false;
    _timer?.cancel();
    _timer = null;
    _secondTimer?.cancel();
    _secondTimer = null;
    saveGame();
    notifyListeners();
  }

  void setGameSpeed(int mult) {
    gameSpeedMultiplier = mult;
    notifyListeners();
  }

  void _tick() {
    _ticksSinceLastNews += 1;
    _autoSaveCounter += 1;

    final advanceMinutes = 5 * gameSpeedMultiplier;
    final res = gameTime.advance(minutes: advanceMinutes);

    checkAndCompleteUpgrades();
    if (executivePool.checkAndRotateCandidates()) {
      saveGame();
    }

    // Gerçek zamanlı saatlik işletme cirosu
    final now = DateTime.now();
    final realElapsed =
        now.difference(lastBusinessHourlyPayoutDate).inSeconds;
    final realHoursPassed = realElapsed ~/ 3600;
    if (realHoursPassed >= 1) {
      final hourlyGain = effectivePassiveIncomePerHour * realHoursPassed;
      lastBusinessHourlyPayoutDate = lastBusinessHourlyPayoutDate
          .add(Duration(seconds: realHoursPassed * 3600));
      if (hourlyGain > 0) {
        playerCash += hourlyGain;
        for (final b in clickerState.businesses) {
          if (b.level > 0 && b.id != 'auto_gallery') {
            b.totalRevenueGenerated +=
                getBusinessPassiveIncomePerHour(b) * realHoursPassed;
          }
        }
        postTransactionBadge(
          title: 'Saatlik Ciro',
          amount: hourlyGain,
          isBuy: false,
          icon: Icons.apartment_rounded,
        );
        saveGame();
      }
    }

    if (res.didMonthChange) {
      _distributeMonthlyDividendsAndRent();

      final loanRes = bankState.processMonthlyInstallments(playerCash);
      playerCash = loanRes.updatedCash;
      if (loanRes.defaultedLoans.isNotEmpty) {
        loanAlertNotice =
            '⚠️ Kredi taksiti ödenemedi! Findeks notunuz düştü.';
        Future.delayed(const Duration(seconds: 5), () {
          loanAlertNotice = null;
          notifyListeners();
        });
      }

      executivePool.processMonthlySalariesAndXP(
        playerCash,
        (newCash) => playerCash = newCash,
      );
    }

    checkAchievements();

    MarketNewsEvent? incomingNews;
    if (_ticksSinceLastNews >= 12 && _rng.nextDouble() < 0.20) {
      final parody = ParodyPost.generateRandom(_rng);
      activeParodyPost = parody;
      parodyFeedHistory.insert(0, parody);
      if (parodyFeedHistory.length > 10) {
        parodyFeedHistory.removeLast();
      }

      final shortText = parody.content.length > 45
          ? '${parody.content.substring(0, 45)}...'
          : parody.content;
      incomingNews = MarketNewsEvent(
        title: '${parody.authorName}: "$shortText"',
        description: parody.impactSummary,
        icon: parody.avatarIcon,
        impacts: parody.impacts,
      );
      _ticksSinceLastNews = 0;
    }

    final tickResult = _engine.updateMarket(incomingNews: incomingNews);
    assetStates = tickResult.states;
    activeTrend = tickResult.activeTrend;
    trendRemainingSeconds = tickResult.trendRemainingTicks * 3;
    if (tickResult.newsEvent != null) {
      latestNews = tickResult.newsEvent;
    }

    updateNetWorth();

    if (_autoSaveCounter >= 10) {
      _autoSaveCounter = 0;
      saveGame();
    }

    notifyListeners();
  }

  void triggerRandomNews() {
    final parody = ParodyPost.generateRandom(_rng);
    activeParodyPost = parody;
    parodyFeedHistory.insert(0, parody);
    if (parodyFeedHistory.length > 10) {
      parodyFeedHistory.removeLast();
    }
    final shortText = parody.content.length > 45
        ? '${parody.content.substring(0, 45)}...'
        : parody.content;
    final news = MarketNewsEvent(
      title: '${parody.authorName}: "$shortText"',
      description: parody.impactSummary,
      icon: parody.avatarIcon,
      impacts: parody.impacts,
    );
    final tickResult = _engine.updateMarket(incomingNews: news);
    assetStates = tickResult.states;
    activeTrend = tickResult.activeTrend;
    latestNews = news;
    updateNetWorth();
    notifyListeners();
  }

  void _distributeMonthlyDividendsAndRent() {
    double liquidAssetsValue = 0.0;
    for (final entry in portfolio.entries) {
      if (entry.key.category == AssetCategory.stock ||
          entry.key.category == AssetCategory.fund) {
        final price =
            assetStates[entry.key]?.currentPrice ?? entry.key.initialPrice;
        liquidAssetsValue += entry.value * price;
      }
    }
    final dividendAmount = liquidAssetsValue * 0.01;
    if (dividendAmount > 50) {
      playerCash += dividendAmount;
      monthlyDividendNotice =
          'Yeni Ay Temettüsü: ₺${dividendAmount.round()} Hesabınıza Yattı!';
      Future.delayed(const Duration(seconds: 4), () {
        monthlyDividendNotice = null;
        notifyListeners();
      });
    }
  }

  // MARK: - Clicker
  TapResult tapToEarn() {
    final base = clickerState.cashPerClick;
    final multiplier = wealthLevel.tapMultiplier;
    final isCritical = _rng.nextDouble() < 0.10;
    final critMultiplier = isCritical ? (2.0 + _rng.nextDouble()) : 1.0;
    final earned = base * multiplier * critMultiplier;

    final prevLevel = wealthLevel.level;
    playerCash += earned;
    updateNetWorth();
    if (wealthLevel.level != prevLevel) {
      notifyListeners();
    }

    return TapResult(
      amount: earned,
      isCritical: isCritical,
      multiplier: multiplier * critMultiplier,
    );
  }

  void upgradeClickPower({int count = 1}) {
    final maxCap = wealthLevel.maxClickLevelCap;
    final current = clickerState.clickLevel;
    if (current >= maxCap) return;

    final allowedCount = min(count, maxCap - current);
    if (allowedCount <= 0) return;

    final cost = clickerState.upgradeCost(count: allowedCount);
    if (playerCash < cost) return;

    playerCash -= cost;
    clickerState.upgradeClick(count: allowedCount);
    updateNetWorth();
    saveGame();

    postTransactionBadge(
      title: 'Tıklama Gücü +$allowedCount',
      amount: cost,
      isBuy: true,
      icon: Icons.touch_app_rounded,
    );
    HapticFeedback.heavyImpact();
    notifyListeners();
  }

  void upgradeClickPowerMax() {
    final maxCap = wealthLevel.maxClickLevelCap;
    final current = clickerState.clickLevel;
    if (current >= maxCap) return;

    final res = clickerState.maxAffordableUpgrades(playerCash);
    final allowedCount = min(res.count, maxCap - current);
    if (allowedCount <= 0) return;

    final realCost = clickerState.upgradeCost(count: allowedCount);
    if (playerCash < realCost) return;

    playerCash -= realCost;
    clickerState.upgradeClick(count: allowedCount);
    updateNetWorth();
    saveGame();

    postTransactionBadge(
      title: 'Maks Tıklama +$allowedCount',
      amount: realCost,
      isBuy: true,
      icon: Icons.touch_app_rounded,
    );
    HapticFeedback.heavyImpact();
    notifyListeners();
  }

  // MARK: - İşletmeler & Yöneticiler
  double getBusinessPassiveIncomePerHour(IdleBusiness business) {
    final base = business.totalIncomePerHour;
    if (business.assignedExecutiveId != null) {
      for (final exec in executivePool.hiredExecutives) {
        if (exec.id == business.assignedExecutiveId) {
          return base * (1.0 + exec.revenueMultiplierBonus);
        }
      }
    }
    return base;
  }

  double get effectivePassiveIncomePerHour {
    return clickerState.businesses
        .where((b) => b.id != 'auto_gallery' && b.level > 0)
        .fold(0.0, (s, b) => s + getBusinessPassiveIncomePerHour(b));
  }

  double getBusinessUpgradeCost(IdleBusiness business) {
    final rawCost = business.upgradeCost;
    if (business.assignedExecutiveId != null) {
      for (final exec in executivePool.hiredExecutives) {
        if (exec.id == business.assignedExecutiveId) {
          return rawCost * max(0.40, 1.0 - exec.costDiscountPercent);
        }
      }
    }
    return rawCost;
  }

  void unlockOrUpgradeBusiness(String id) {
    final idx = clickerState.businesses.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    final b = clickerState.businesses[idx];
    if (b.isUnderConstruction) return;
    final cost = getBusinessUpgradeCost(b);
    if (playerCash < cost) return;

    final isFirst = b.level == 0;
    final nextLvl = isFirst ? 1 : b.level + 1;
    double speedDiscount = 0.0;
    if (b.assignedExecutiveId != null) {
      for (final exec in executivePool.hiredExecutives) {
        if (exec.id == b.assignedExecutiveId) {
          speedDiscount = exec.speedAndLocationDiscount;
        }
      }
    }

    playerCash -= cost;
    b.startUpgrade(speedDiscount: speedDiscount);
    updateNetWorth();
    saveGame();

    postTransactionBadge(
      title: isFirst ? '${b.name} Açıldı' : '${b.name} Sv.$nextLvl',
      amount: cost,
      isBuy: true,
      icon: b.icon,
    );
    HapticFeedback.mediumImpact();
    notifyListeners();
  }

  void changeBusinessLocation(String id, BusinessLocation location) {
    final idx = clickerState.businesses.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    final b = clickerState.businesses[idx];
    double relocationCost = b.baseCost * location.costFactor;
    if (b.assignedExecutiveId != null) {
      for (final exec in executivePool.hiredExecutives) {
        if (exec.id == b.assignedExecutiveId) {
          relocationCost *= (1.0 - exec.speedAndLocationDiscount);
        }
      }
    }

    if (relocationCost > 0) {
      if (playerCash < relocationCost) return;
      playerCash -= relocationCost;
      postTransactionBadge(
        title: 'Lokasyon: ${location.title}',
        amount: relocationCost,
        isBuy: true,
        icon: location.icon,
      );
    }
    b.selectedLocation = location;
    updateNetWorth();
    checkAchievements();
    saveGame();
    notifyListeners();
  }

  void selectBusinessBranch(String id, String branchName) {
    clickerState.selectBranch(id, branchName);
    updateNetWorth();
    saveGame();
    notifyListeners();
  }

  void buyBusinessItem(String businessId, String itemId) {
    final bIdx = clickerState.businesses.indexWhere((b) => b.id == businessId);
    if (bIdx == -1) return;
    final b = clickerState.businesses[bIdx];
    final itemIdx = b.activeItems.indexWhere((i) => i.id == itemId);
    if (itemIdx == -1) return;
    final item = b.activeItems[itemIdx];
    if (item.isPurchased || playerCash < item.cost) return;

    playerCash -= item.cost;
    item.isPurchased = true;
    updateNetWorth();
    saveGame();

    postTransactionBadge(
      title: item.name,
      amount: item.cost,
      isBuy: true,
      icon: item.icon,
    );
    notifyListeners();
  }

  bool checkAndCompleteUpgrades() {
    bool didAny = false;
    for (final b in clickerState.businesses) {
      if (b.checkAndCompleteUpgrade()) didAny = true;
    }
    if (clickerState.showroomState.checkAndCompleteRestorations()) {
      didAny = true;
    }
    if (DateTime.now()
            .difference(clickerState.showroomState.lastMarketRefreshDate)
            .inSeconds >
        300) {
      refreshAuctionMarket();
    }
    if (clickerState.showroomState.activeVIPOffer != null &&
        clickerState.showroomState.activeVIPOffer!.isExpired) {
      clickerState.showroomState.activeVIPOffer = null;
      didAny = true;
    }
    if (clickerState.showroomState.activeVIPOffer == null &&
        clickerState.showroomState.displayedCars.isNotEmpty &&
        _rng.nextInt(100) < 2) {
      triggerVIPOffer();
    }
    if (didAny) {
      updateNetWorth();
      saveGame();
      notifyListeners();
    }
    return didAny;
  }

  // MARK: - Oto Galeri & Showroom
  void triggerVIPOffer() {
    final cars = clickerState.showroomState.displayedCars;
    if (cars.isEmpty) return;
    final target = cars[_rng.nextInt(cars.length)];
    final mult = 1.25 + _rng.nextDouble() * 0.45;
    final offerPrice = target.currentMarketValue * mult;
    clickerState.showroomState.activeVIPOffer = VIPCustomerOffer(
      title: 'VIP Koleksiyoner Teklifi',
      customerName: 'Gizli Koleksiyoner',
      targetCarId: target.id,
      targetCarName: target.name,
      cashOfferAmount: offerPrice,
      multiplier: mult,
      expiresAt: DateTime.now().add(const Duration(seconds: 60)),
      descriptionText:
          '${target.name} için piyasanın %${((mult - 1) * 100).round()} üzerinde peşin teklif!',
    );
    notifyListeners();
  }

  void acceptVIPOffer() {
    final offer = clickerState.showroomState.activeVIPOffer;
    if (offer == null || offer.isExpired) {
      clickerState.showroomState.activeVIPOffer = null;
      notifyListeners();
      return;
    }
    if (offer.targetCarId != null) {
      for (final slot in clickerState.showroomState.slots) {
        if (slot.car?.id == offer.targetCarId) {
          final car = slot.car!;
          slot.car = null;
          playerCash += offer.cashOfferAmount;
          clickerState.showroomState.totalCarsSold += 1;
          clickerState.showroomState.totalTradeProfit +=
              (offer.cashOfferAmount - car.purchasePrice);
          postTransactionBadge(
            title: 'VIP Satış: ${car.name}',
            amount: offer.cashOfferAmount,
            isBuy: false,
            icon: Icons.workspace_premium_rounded,
          );
          break;
        }
      }
    }
    clickerState.showroomState.activeVIPOffer = null;
    updateNetWorth();
    saveGame();
    notifyListeners();
  }

  void declineVIPOffer() {
    clickerState.showroomState.activeVIPOffer = null;
    notifyListeners();
  }

  void refreshAuctionMarket() {
    clickerState.showroomState.marketAuctionCars =
        ShowroomState.generateSampleAuctionCars(
      isLuxuryUnlocked: clickerState.showroomState.isLuxuryShowroomUnlocked,
    );
    clickerState.showroomState.lastMarketRefreshDate = DateTime.now();
    notifyListeners();
  }

  void buyAuctionCar(ShowroomCar car) {
    if (playerCash < car.purchasePrice) return;
    playerCash -= car.purchasePrice;
    clickerState.showroomState.inventoryCars.add(car);
    clickerState.showroomState.marketAuctionCars
        .removeWhere((c) => c.id == car.id);
    updateNetWorth();
    saveGame();
    postTransactionBadge(
      title: car.name,
      amount: car.purchasePrice,
      isBuy: true,
      icon: Icons.directions_car_rounded,
    );
    notifyListeners();
  }

  void startCarRestoration(String carId) {
    void restore(ShowroomCar car) {
      final cost = car.restorationCost;
      if (car.isRestored || car.isRestoring || playerCash < cost) return;
      playerCash -= cost;
      car.isRestoring = true;
      car.restoreFinishTimestamp = DateTime.now().add(
          Duration(seconds: car.restorationDurationSeconds.round()));
      updateNetWorth();
      saveGame();
      notifyListeners();
    }

    for (final car in clickerState.showroomState.inventoryCars) {
      if (car.id == carId) {
        restore(car);
        return;
      }
    }
    for (final slot in clickerState.showroomState.slots) {
      if (slot.car?.id == carId) {
        restore(slot.car!);
        return;
      }
    }
  }

  bool placeCarInShowroom(String carId, int slotId) {
    final invIdx =
        clickerState.showroomState.inventoryCars.indexWhere((c) => c.id == carId);
    final slotIdx =
        clickerState.showroomState.slots.indexWhere((s) => s.id == slotId);
    if (invIdx == -1 || slotIdx == -1) return false;
    final slot = clickerState.showroomState.slots[slotIdx];
    if (!slot.isUnlocked || slot.car != null) return false;

    slot.car = clickerState.showroomState.inventoryCars.removeAt(invIdx);
    updateNetWorth();
    checkAchievements();
    saveGame();
    notifyListeners();
    return true;
  }

  void removeCarFromShowroom(int slotId) {
    final slotIdx =
        clickerState.showroomState.slots.indexWhere((s) => s.id == slotId);
    if (slotIdx == -1) return;
    final car = clickerState.showroomState.slots[slotIdx].car;
    if (car == null) return;
    clickerState.showroomState.slots[slotIdx].car = null;
    clickerState.showroomState.inventoryCars.add(car);
    updateNetWorth();
    saveGame();
    notifyListeners();
  }

  void sellShowroomCar(String carId) {
    final mult = clickerState.showroomState.synergySaleMultiplier;

    final invIdx =
        clickerState.showroomState.inventoryCars.indexWhere((c) => c.id == carId);
    if (invIdx != -1) {
      final car = clickerState.showroomState.inventoryCars.removeAt(invIdx);
      final salePrice = car.currentMarketValue * mult;
      playerCash += salePrice;
      clickerState.showroomState.totalCarsSold += 1;
      clickerState.showroomState.totalTradeProfit +=
          (salePrice - car.purchasePrice);
      updateNetWorth();
      saveGame();
      postTransactionBadge(
        title: '${car.name} Satıldı',
        amount: salePrice,
        isBuy: false,
        icon: Icons.directions_car_rounded,
      );
      notifyListeners();
      return;
    }

    for (final slot in clickerState.showroomState.slots) {
      if (slot.car?.id == carId) {
        final car = slot.car!;
        slot.car = null;
        final salePrice = car.currentMarketValue * mult;
        playerCash += salePrice;
        clickerState.showroomState.totalCarsSold += 1;
        clickerState.showroomState.totalTradeProfit +=
            (salePrice - car.purchasePrice);
        updateNetWorth();
        saveGame();
        postTransactionBadge(
          title: '${car.name} Satıldı',
          amount: salePrice,
          isBuy: false,
          icon: Icons.directions_car_rounded,
        );
        notifyListeners();
        return;
      }
    }
  }

  void unlockShowroomSlot(int slotId) {
    final idx =
        clickerState.showroomState.slots.indexWhere((s) => s.id == slotId);
    if (idx == -1) return;
    final slot = clickerState.showroomState.slots[idx];
    if (slot.isUnlocked || playerCash < slot.unlockCost) return;
    playerCash -= slot.unlockCost;
    slot.isUnlocked = true;
    updateNetWorth();
    saveGame();
    notifyListeners();
  }

  void unlockLuxuryShowroom() {
    final cost = clickerState.showroomState.luxuryShowroomUnlockCost;
    if (clickerState.showroomState.isLuxuryShowroomUnlocked ||
        playerCash < cost) {
      return;
    }
    playerCash -= cost;
    clickerState.showroomState.isLuxuryShowroomUnlocked = true;
    refreshAuctionMarket();
    updateNetWorth();
    saveGame();
    notifyListeners();
  }

  ShowroomCar? runBarnFindExpedition({double expeditionCost = 500000.0}) {
    if (playerCash < expeditionCost) return null;
    playerCash -= expeditionCost;
    final pool = ShowroomState.generateSampleAuctionCars(isLuxuryUnlocked: true);
    final found = pool.first;
    found.engineCondition = 25 + _rng.nextInt(30);
    found.bodyCondition = 25 + _rng.nextInt(30);
    clickerState.showroomState.inventoryCars.add(found);
    clickerState.showroomState.totalBarnFinds += 1;
    updateNetWorth();
    checkAchievements();
    saveGame();
    notifyListeners();
    return found;
  }

  bool winLiveAuctionCar(ShowroomCar car, double bidAmount) {
    if (playerCash < bidAmount) return false;
    playerCash -= bidAmount;
    clickerState.showroomState.inventoryCars.add(car);
    clickerState.showroomState.totalAuctionWins += 1;
    updateNetWorth();
    checkAchievements();
    saveGame();
    notifyListeners();
    return true;
  }

  // MARK: - Banka & Kredi
  ({bool success, String message}) borrowLoan(
      LoanPackageTier package, double amount) {
    final res = bankState.borrow(package: package, amount: amount);
    if (res.success) {
      playerCash += amount;
      updateNetWorth();
      saveGame();
      checkAchievements();
      notifyListeners();
    }
    return (success: res.success, message: res.message);
  }

  ({bool success, String message}) payOffLoanEarly(String loanId) {
    final res = bankState.payOffLoanEarly(loanId, playerCash);
    if (res.success) {
      playerCash = res.updatedCash;
      updateNetWorth();
      saveGame();
      checkAchievements();
      notifyListeners();
    }
    return (success: res.success, message: res.message);
  }

  // MARK: - Yöneticiler
  ({bool success, String message}) hireExecutive(String candidateId) {
    final res = executivePool.hire(candidateId, playerCash);
    if (res.success) {
      playerCash = res.updatedCash;
      updateNetWorth();
      saveGame();
      checkAchievements();
      notifyListeners();
    }
    return (success: res.success, message: res.message);
  }

  void assignExecutive(String executiveId, String businessId) {
    for (final b in clickerState.businesses) {
      if (b.assignedExecutiveId == executiveId) {
        b.assignedExecutiveId = null;
      }
      if (b.id == businessId) {
        b.assignedExecutiveId = executiveId;
      }
    }
    executivePool.assign(executiveId, businessId);
    saveGame();
    checkAchievements();
    notifyListeners();
  }

  void unassignExecutive(String businessId) {
    executivePool.unassign(businessId);
    for (final b in clickerState.businesses) {
      if (b.id == businessId) b.assignedExecutiveId = null;
    }
    saveGame();
    notifyListeners();
  }

  ({bool success, String message}) forceRefreshScoutPool() {
    final res = executivePool.forceRefresh(playerCash);
    if (res.success) {
      playerCash = res.updatedCash;
      updateNetWorth();
      saveGame();
      notifyListeners();
    }
    return (success: res.success, message: res.message);
  }

  // MARK: - Başarımlar & Lüks Varlıklar & Günlük Seri & Casino
  void checkAchievements() {
    final hyperCount = clickerState.showroomState.displayedCars
        .where((c) => c.carClass == CarClass.hyperExotic)
        .length;
    final plazaCount = clickerState.businesses
        .where((b) =>
            b.selectedLocation == BusinessLocation.capitalPlaza && b.level > 0)
        .length;

    final newlyUnlocked = achievementManager.evaluate(
      cash: playerCash,
      netWorth: totalNetWorth,
      creditScore: bankState.creditScore,
      hyperCarsInShowroom: hyperCount,
      auctionWins: clickerState.showroomState.totalAuctionWins,
      barnFinds: clickerState.showroomState.totalBarnFinds,
      capitalPlazaBusinesses: plazaCount,
      hiredExecutivesCount: executivePool.hiredExecutives.length,
      loansPaidEarlyCount: bankState.successfulLoansCount,
    );

    if (newlyUnlocked.isNotEmpty) {
      final first = newlyUnlocked.first;
      freshAchievementNotice = first;
      Future.delayed(const Duration(seconds: 4), () {
        if (freshAchievementNotice?.id == first.id) {
          freshAchievementNotice = null;
          notifyListeners();
        }
      });
    }
  }

  void selectCardSkin(String? skinId) {
    achievementManager.activeSkinId = skinId;
    saveGame();
    notifyListeners();
  }

  bool buyLuxuryAsset(String assetId) {
    final res = luxuryState.buy(assetId, playerCash);
    if (!res.success) return false;
    playerCash = res.updatedCash;
    updateNetWorth();
    saveGame();
    notifyListeners();
    return true;
  }

  Future<StreakDayReward?> claimDailyStreak() async {
    final reward = await streakState.claimToday();
    if (reward == null) return null;
    playerCash += reward.cashBonus;
    updateNetWorth();
    saveGame();
    notifyListeners();
    return reward;
  }

  SlotSpinResult? playSlotSpin(double betAmount) {
    if (betAmount <= 0 || playerCash < betAmount) return null;
    final res = casinoEngine.spinSlot(betAmount);
    playerCash += res.netProfit;
    updateNetWorth();
    saveGame();
    notifyListeners();
    return res;
  }

  CoinFlipResult? playMarketCoinFlip(double betAmount, MarketBetSide choice) {
    if (betAmount <= 0 || playerCash < betAmount) return null;
    final res = casinoEngine.playMarketFlip(betAmount, choice);
    playerCash += res.netProfit;
    updateNetWorth();
    saveGame();
    notifyListeners();
    return res;
  }

  void claimOfflineEarnings() {
    final report = pendingOfflineReport;
    if (report == null) return;
    playerCash += report.totalEarned;
    lastBusinessHourlyPayoutDate = DateTime.now();
    pendingOfflineReport = null;
    updateNetWorth();
    saveGame();
    notifyListeners();
  }

  void dismissOfflineEarnings() {
    lastBusinessHourlyPayoutDate = DateTime.now();
    pendingOfflineReport = null;
    notifyListeners();
  }

  // MARK: - Borsa Al/Sat
  void buyAsset(AssetType asset, double quantity) {
    if (quantity <= 0) return;
    final state = assetStates[asset];
    if (state == null) return;

    final effectivePrice = asset.buyPrice(state.currentPrice);
    final totalCost = effectivePrice * quantity;
    if (playerCash < totalCost) return;

    playerCash -= totalCost;
    final currentOwned = portfolio[asset] ?? 0.0;
    final currentCost = portfolioCostBasis[asset] ?? effectivePrice;
    final newTotalQty = currentOwned + quantity;
    final newAvgCost = currentOwned > 0
        ? ((currentOwned * currentCost) + (quantity * effectivePrice)) /
            newTotalQty
        : effectivePrice;

    portfolio[asset] = newTotalQty;
    portfolioCostBasis[asset] = newAvgCost;

    _engine.processPlayerTransaction(
        asset: asset, amount: quantity, isBuy: true);
    assetStates = _engine.currentStates;
    updateNetWorth();
    saveGame();

    HapticFeedback.mediumImpact();
    postTransactionBadge(
      title: '${asset.displayName.split(' ').first} Alındı',
      amount: totalCost,
      isBuy: true,
      icon: asset.icon,
    );
    notifyListeners();
  }

  void sellAsset(AssetType asset, double quantity) {
    if (quantity <= 0) return;
    final state = assetStates[asset];
    if (state == null) return;

    final owned = portfolio[asset] ?? 0.0;
    if (owned < quantity) return;

    final effectivePrice = asset.sellPrice(state.currentPrice);
    final totalRevenue = effectivePrice * quantity;
    final remaining = owned - quantity;
    if (remaining <= 0.0001) {
      portfolio[asset] = 0.0;
      portfolioCostBasis[asset] = 0.0;
    } else {
      portfolio[asset] = remaining;
    }
    playerCash += totalRevenue;

    _engine.processPlayerTransaction(
        asset: asset, amount: quantity, isBuy: false);
    assetStates = _engine.currentStates;
    updateNetWorth();
    saveGame();

    HapticFeedback.lightImpact();
    postTransactionBadge(
      title: '${asset.displayName.split(' ').first} Satıldı',
      amount: totalRevenue,
      isBuy: false,
      icon: asset.icon,
    );
    notifyListeners();
  }

  void buyMax(AssetType asset) {
    final state = assetStates[asset];
    if (state == null || state.currentPrice <= 0) return;
    final effectivePrice = asset.buyPrice(state.currentPrice);
    final maxQuantity =
        (playerCash / effectivePrice * 100).floorToDouble() / 100.0;
    if (maxQuantity > 0) buyAsset(asset, maxQuantity);
  }

  void sellAll(AssetType asset) {
    final owned = portfolio[asset] ?? 0.0;
    if (owned > 0) sellAsset(asset, owned);
  }

  double getCostBasis(AssetType asset) => portfolioCostBasis[asset] ?? 0.0;

  ({double profitAmount, double profitPercentage})? getUnrealizedPL(
      AssetType asset) {
    final owned = portfolio[asset] ?? 0.0;
    if (owned <= 0.0001) return null;
    final state = assetStates[asset];
    if (state == null) return null;
    final avgCost = portfolioCostBasis[asset] ?? 0.0;
    if (avgCost <= 0.0001) return null;

    final currentSellPrice = asset.sellPrice(state.currentPrice);
    final totalInvested = owned * avgCost;
    final totalCurrent = owned * currentSellPrice;
    final profitAmount = totalCurrent - totalInvested;
    final profitPercentage = ((currentSellPrice - avgCost) / avgCost) * 100.0;
    return (profitAmount: profitAmount, profitPercentage: profitPercentage);
  }

  void postTransactionBadge({
    required String title,
    required double amount,
    required bool isBuy,
    required IconData icon,
  }) {
    final badge = CardTransactionBadge(
      title: title,
      amount: amount,
      isBuy: isBuy,
      icon: icon,
    );
    lastTransactionBadge = badge;
    notifyListeners();

    Future.delayed(const Duration(seconds: 3), () {
      if (lastTransactionBadge?.id == badge.id) {
        lastTransactionBadge = null;
        notifyListeners();
      }
    });
  }

  void updateNetWorth() {
    final prevLevel = wealthLevel.level;
    totalNetWorth = playerCash +
        realFinancialPortfolioValue +
        clickerState.showroomState.totalShowroomValue +
        luxuryState.totalLuxuryAssetValue;
    wealthLevel = WealthLevel.current(totalNetWorth);
    cashNotifier.value = playerCash;
    netWorthNotifier.value = totalNetWorth;

    if (wealthLevel.level > prevLevel) {
      levelUpCelebration = wealthLevel;
      Future.delayed(const Duration(seconds: 4), () {
        if (levelUpCelebration?.level == wealthLevel.level) {
          levelUpCelebration = null;
          notifyListeners();
        }
      });
    }
  }

  Future<void> saveGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'playerCash': playerCash,
        'portfolio': portfolio.map((k, v) => MapEntry(k.rawValue, v)),
        'portfolioCostBasis':
            portfolioCostBasis.map((k, v) => MapEntry(k.rawValue, v)),
        'clickerState': clickerState.toJson(),
        'gameTime': gameTime.toJson(),
        'savedPrices':
            assetStates.map((k, v) => MapEntry(k.rawValue, v.currentPrice)),
        'lastActiveTimestamp': DateTime.now().toIso8601String(),
        'lastBusinessHourlyPayoutDate':
            lastBusinessHourlyPayoutDate.toIso8601String(),
        'bankState': bankState.toJson(),
        'executivePool': executivePool.toJson(),
        'achievementManager': achievementManager.toJson(),
        'luxuryState': luxuryState.toJson(),
      };
      await prefs.setString(_storageKey, jsonEncode(data));
    } catch (_) {}
  }

  Future<void> loadGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;

      final json = jsonDecode(raw) as Map<String, dynamic>;
      playerCash = (json['playerCash'] as num?)?.toDouble() ?? 0.0;

      final savedPortfolio = json['portfolio'] as Map<String, dynamic>?;
      if (savedPortfolio != null) {
        for (final entry in savedPortfolio.entries) {
          final asset = AssetType.fromRaw(entry.key);
          if (asset != null) {
            portfolio[asset] = (entry.value as num).toDouble();
          }
        }
      }

      final savedBasis = json['portfolioCostBasis'] as Map<String, dynamic>?;
      if (savedBasis != null) {
        for (final entry in savedBasis.entries) {
          final asset = AssetType.fromRaw(entry.key);
          if (asset != null) {
            portfolioCostBasis[asset] = (entry.value as num).toDouble();
          }
        }
      }

      if (json['clickerState'] is Map<String, dynamic>) {
        clickerState =
            IdleClickerState.fromJson(json['clickerState'] as Map<String, dynamic>);
      }

      if (json['gameTime'] is Map<String, dynamic>) {
        gameTime =
            GameTimeState.fromJson(json['gameTime'] as Map<String, dynamic>);
      }

      if (json['bankState'] is Map<String, dynamic>) {
        bankState =
            BankSystemState.fromJson(json['bankState'] as Map<String, dynamic>);
      }

      if (json['executivePool'] is Map<String, dynamic>) {
        executivePool =
            ExecutivePool.fromJson(json['executivePool'] as Map<String, dynamic>);
      }

      if (json['achievementManager'] is Map<String, dynamic>) {
        achievementManager = AchievementManager.fromJson(
            json['achievementManager'] as Map<String, dynamic>);
      }

      if (json['luxuryState'] is Map<String, dynamic>) {
        luxuryState = LuxuryPrestigeState.fromJson(
            json['luxuryState'] as Map<String, dynamic>);
      }

      if (json['lastBusinessHourlyPayoutDate'] is String) {
        lastBusinessHourlyPayoutDate =
            DateTime.tryParse(json['lastBusinessHourlyPayoutDate'] as String) ??
                DateTime.now();
      }

      final savedPrices = json['savedPrices'] as Map<String, dynamic>?;
      if (savedPrices != null) {
        final Map<AssetType, double> parsed = {};
        for (final entry in savedPrices.entries) {
          final asset = AssetType.fromRaw(entry.key);
          if (asset != null) {
            parsed[asset] = (entry.value as num).toDouble();
          }
        }
        _engine.loadSavedPrices(parsed);
        assetStates = _engine.currentStates;
      }

      // Çevrimdışı gelir kontrolü
      if (json['lastActiveTimestamp'] is String) {
        final lastActive =
            DateTime.tryParse(json['lastActiveTimestamp'] as String);
        if (lastActive != null) {
          final elapsed =
              DateTime.now().difference(lastActive).inSeconds.toDouble();
          final cappedHours = min(elapsed / 3600.0, 12.0);
          final hourly = effectivePassiveIncomePerHour;
          final earned = hourly * cappedHours;
          if (elapsed >= 120 && earned >= 10) {
            final activeCount = clickerState.businesses
                .where((b) => b.level > 0 && b.id != 'auto_gallery')
                .length;
            pendingOfflineReport = OfflineEarningsReport(
              elapsedSeconds: elapsed,
              totalEarned: earned,
              activeBusinessesCount: activeCount,
            );
          }
        }
      }

      updateNetWorth();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> resetGame() async {
    playerCash = 0.0;
    for (final asset in AssetType.values) {
      portfolio[asset] = 0.0;
      portfolioCostBasis[asset] = 0.0;
    }
    clickerState = IdleClickerState();
    gameTime = GameTimeState();
    bankState = BankSystemState();
    executivePool = ExecutivePool();
    achievementManager = AchievementManager();
    luxuryState = LuxuryPrestigeState();
    lastBusinessHourlyPayoutDate = DateTime.now();
    _engine.resetToInitialPrices();
    assetStates = _engine.currentStates;
    activeTrend = _engine.activeTrend;
    updateNetWorth();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _secondTimer?.cancel();
    cashNotifier.dispose();
    netWorthNotifier.dispose();
    super.dispose();
  }
}

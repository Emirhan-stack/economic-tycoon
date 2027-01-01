import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity_log_models.dart';
import '../models/achievement_models.dart';
import '../models/asset_type.dart';
import '../models/bank_loan_models.dart';
import '../models/business_models.dart';
import '../models/clicker_state.dart';
import '../models/daily_quest_models.dart';
import '../models/daily_streak_models.dart';
import '../models/executive_models.dart';
import '../models/game_time.dart';
import '../models/luxury_prestige_models.dart';
import '../models/market_news_event.dart';
import '../models/market_order_models.dart';
import '../models/market_trend.dart';
import '../models/real_estate_models.dart';
import '../models/showroom_models.dart';
import '../models/wealth_level.dart';
import '../services/home_widget_service.dart';
import '../services/notification_service.dart';
import '../services/sound_service.dart';
import '../utils/formatters.dart';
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
  static const String _hapticKey = 'economic_tycoon_haptic_enabled';
  static const String _soundEnabledKey = 'economic_tycoon_sound_enabled';
  static const String _navRealEstateKey = 'economic_tycoon_nav_re_mode';
  static const String _galleryTutorialKey =
      'economic_tycoon_seen_gallery_switch_tutorial';
  static const String _starterTutorialStepKey =
      'economic_tycoon_starter_tutorial_step';
  static const String _starterTutorialTapsKey =
      'economic_tycoon_starter_tutorial_taps';
  static const String _notificationsEnabledKey =
      'economic_tycoon_notifications_enabled';
  static const String _notificationSoundKey =
      'economic_tycoon_notification_sound';

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  bool _hapticEnabled = true;
  bool get hapticEnabled => _hapticEnabled;

  bool _soundEnabled = true;
  bool get soundEnabled => _soundEnabled;

  bool _isRealEstateNavMode = false;
  bool get isRealEstateNavMode => _isRealEstateNavMode;

  bool _hasSeenGallerySwitchTutorial = false;
  bool get hasSeenGallerySwitchTutorial => _hasSeenGallerySwitchTutorial;

  /// 0: Kazanç (5 tık), 1: Piyasa (1 alım), 2: Galeri ⇄ Emlak, 3: İşletme, 4: Tamamlandı
  int _starterTutorialStep = 0;
  int get starterTutorialStep => _starterTutorialStep;

  int _starterTutorialTapProgress = 0;
  int get starterTutorialTapProgress => _starterTutorialTapProgress;

  bool get isStarterTutorialActive => _starterTutorialStep < 4;

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  NotificationSoundOption _notificationSound =
      NotificationSoundOption.vaultChime;
  NotificationSoundOption get notificationSound => _notificationSound;

  String playerName = 'Patron';
  String holdingName = 'Anadolu Holding';

  int ipoCount = 0;
  double get ipoMultiplier => 1.0 + (ipoCount * 0.35);
  double get nextIpoRequirement => 50000000.0 * pow(4, ipoCount);
  bool get canPerformIpo => totalNetWorth >= nextIpoRequirement;

  int totalTapsCount = 0;
  double totalTapEarnings = 0.0;
  int totalTradesCount = 0;
  double totalTradeVolume = 0.0;
  double biggestSingleProfit = 0.0;

  DailyQuestState dailyQuestState = DailyQuestState();
  List<LimitOrder> limitOrders = [];
  List<ActivityLogEntry> activityLog = [];
  String? limitOrderNotice;

  final EconomyEngine _engine = EconomyEngine();
  final CasinoEngine casinoEngine = CasinoEngine();
  final Random _rng = Random();

  Timer? _timer;
  Timer? _secondTimer;
  final List<Timer> _noticeTimers = [];
  bool _isDisposed = false;
  bool _hasUserChangedTheme = false;
  bool _hasUserChangedHaptic = false;
  bool _hasUserChangedSound = false;
  bool _hasUserChangedNavMode = false;
  bool _hasUserChangedTutorial = false;
  bool _hasUserChangedStarterTutorial = false;
  bool _hasUserChangedNotifications = false;
  bool _hasUserChangedNotificationSound = false;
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
  final ValueNotifier<int> dailyQuestVersionNotifier = ValueNotifier<int>(0);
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
  DateTime? lastSavedAt;

  BankSystemState bankState = BankSystemState();
  ExecutivePool executivePool = ExecutivePool();
  AchievementManager achievementManager = AchievementManager();
  LuxuryPrestigeState luxuryState = LuxuryPrestigeState();
  RealEstateState realEstateState = RealEstateState();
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
    _loadUserPreferences();
    streakState.checkStatus().then((_) => notifyListeners());
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  void _scheduleNoticeTimer(Duration duration, VoidCallback action) {
    late final Timer timer;
    timer = Timer(duration, () {
      _noticeTimers.remove(timer);
      if (_isDisposed) return;
      action();
    });
    _noticeTimers.add(timer);
  }

  Future<void> _loadUserPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_isDisposed) return;
      final saved = prefs.getString(_themeModeKey);
      final parsed = switch (saved) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      final savedHaptic = prefs.getBool(_hapticKey) ?? true;
      final savedSound = prefs.getBool(_soundEnabledKey) ?? true;
      final savedNavRealEstate = prefs.getBool(_navRealEstateKey) ?? false;
      final savedTutorialSeen = prefs.getBool(_galleryTutorialKey) ?? false;
      final hasStepKey = prefs.containsKey(_starterTutorialStepKey);
      final savedStarterStep = hasStepKey
          ? (prefs.getInt(_starterTutorialStepKey) ?? 0).clamp(0, 4)
          : (savedTutorialSeen ? 4 : 0);
      final savedStarterTaps =
          (prefs.getInt(_starterTutorialTapsKey) ?? 0).clamp(0, 5);
      final savedNotifEnabled = prefs.getBool(_notificationsEnabledKey) ?? true;
      final savedNotifSound =
          NotificationSoundOption.fromRaw(prefs.getString(_notificationSoundKey));
      bool changed = false;
      if (!_hasUserChangedTheme && parsed != _themeMode) {
        _themeMode = parsed;
        changed = true;
      }
      if (!_hasUserChangedHaptic && savedHaptic != _hapticEnabled) {
        _hapticEnabled = savedHaptic;
        changed = true;
      }
      if (!_hasUserChangedSound) {
        SoundService.enabled = savedSound;
        if (savedSound != _soundEnabled) {
          _soundEnabled = savedSound;
          changed = true;
        }
      }
      if (!_hasUserChangedNavMode &&
          savedNavRealEstate != _isRealEstateNavMode) {
        _isRealEstateNavMode = savedNavRealEstate;
        changed = true;
      }
      if (!_hasUserChangedTutorial &&
          savedTutorialSeen != _hasSeenGallerySwitchTutorial) {
        _hasSeenGallerySwitchTutorial = savedTutorialSeen;
        changed = true;
      }
      if (!_hasUserChangedStarterTutorial &&
          (savedStarterStep != _starterTutorialStep ||
              savedStarterTaps != _starterTutorialTapProgress)) {
        _starterTutorialStep = savedStarterStep;
        _starterTutorialTapProgress = savedStarterTaps;
        changed = true;
      }
      if (!_hasUserChangedNotifications &&
          savedNotifEnabled != _notificationsEnabled) {
        _notificationsEnabled = savedNotifEnabled;
        changed = true;
      }
      if (!_hasUserChangedNotificationSound &&
          savedNotifSound != _notificationSound) {
        _notificationSound = savedNotifSound;
        changed = true;
      }
      if (changed) notifyListeners();
    } catch (_) {}
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _hasUserChangedNotifications = true;
    if (enabled) {
      await NotificationService.requestPermissions();
    }
    if (_notificationsEnabled != enabled) {
      _notificationsEnabled = enabled;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_notificationsEnabledKey, enabled);
    } catch (_) {}
    if (!enabled) {
      await NotificationService.cancelAll();
    } else {
      await _scheduleOfflineVaultNotification();
    }
  }

  Future<void> setNotificationSound(NotificationSoundOption sound) async {
    _hasUserChangedNotificationSound = true;
    if (_notificationSound != sound) {
      _notificationSound = sound;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_notificationSoundKey, sound.rawValue);
    } catch (_) {}
    if (_notificationsEnabled) {
      await _scheduleOfflineVaultNotification();
    }
  }

  Future<void> sendTestNotification() async {
    hapticLight();
    await NotificationService.showTest(sound: _notificationSound);
  }

  Future<void> _scheduleOfflineVaultNotification() async {
    final hourly = effectivePassiveIncomePerHour;
    if (!_notificationsEnabled || hourly <= 0) {
      await NotificationService.cancel(NotificationService.idOfflineVaultFull);
      return;
    }
    await NotificationService.schedule(
      id: NotificationService.idOfflineVaultFull,
      title: '$holdingName • Kasa Doldu!',
      body:
          '12 saatlik çevrimdışı kazancın birikti. Kasayı toplamak için oyuna dön!',
      delay: const Duration(hours: 12),
      enabled: _notificationsEnabled,
      sound: _notificationSound,
    );
  }

  Future<void> setRealEstateNavMode(bool isRealEstate) async {
    _hasUserChangedNavMode = true;
    if (_isRealEstateNavMode != isRealEstate) {
      _isRealEstateNavMode = isRealEstate;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_navRealEstateKey, isRealEstate);
    } catch (_) {}
  }

  Future<void> toggleGalleryRealEstateMode() async {
    hapticMedium();
    await setRealEstateNavMode(!_isRealEstateNavMode);
    if (_starterTutorialStep == 2) {
      await _advanceStarterTutorialFromGallerySwitch();
    }
  }

  Future<void> _persistStarterTutorial() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_starterTutorialStepKey, _starterTutorialStep);
      await prefs.setInt(
          _starterTutorialTapsKey, _starterTutorialTapProgress);
      await prefs.setBool(_galleryTutorialKey, _hasSeenGallerySwitchTutorial);
    } catch (_) {}
  }

  Future<void> _advanceStarterTutorialFromTap() async {
    if (_starterTutorialStep != 0) return;
    _hasUserChangedStarterTutorial = true;
    _starterTutorialTapProgress = min(5, _starterTutorialTapProgress + 1);
    if (_starterTutorialTapProgress >= 5) {
      const reward = 500.0;
      playerCash += reward;
      _starterTutorialStep = 1;
      unawaited(SoundService.playCashSell());
      _addActivity(
        title: 'Rehber Adım 1 Tamam',
        subtitle: '5 dokunuş bonusu',
        amount: reward,
        isPositive: true,
        category: ActivityCategory.reward,
      );
      postTransactionBadge(
        title: 'Rehber Ödülü',
        amount: reward,
        isBuy: false,
        icon: Icons.school_rounded,
      );
      updateNetWorth();
    }
    notifyListeners();
    await _persistStarterTutorial();
  }

  Future<void> _advanceStarterTutorialFromMarketBuy() async {
    if (_starterTutorialStep != 1) return;
    _hasUserChangedStarterTutorial = true;
    const reward = 1000.0;
    playerCash += reward;
    _starterTutorialStep = 2;
    unawaited(SoundService.playCashSell());
    _addActivity(
      title: 'Rehber Adım 2 Tamam',
      subtitle: 'İlk piyasa yatırımı bonusu',
      amount: reward,
      isPositive: true,
      category: ActivityCategory.reward,
    );
    postTransactionBadge(
      title: 'Yatırım Bonusu',
      amount: reward,
      isBuy: false,
      icon: Icons.trending_up_rounded,
    );
    updateNetWorth();
    notifyListeners();
    await _persistStarterTutorial();
  }

  Future<void> _advanceStarterTutorialFromGallerySwitch() async {
    if (_starterTutorialStep != 2) return;
    _hasUserChangedStarterTutorial = true;
    _hasUserChangedTutorial = true;
    _hasSeenGallerySwitchTutorial = true;
    _starterTutorialStep = 3;
    notifyListeners();
    await _persistStarterTutorial();
  }

  Future<void> completeStarterTutorialHoldingStep() async {
    if (_starterTutorialStep != 3) return;
    _hasUserChangedStarterTutorial = true;
    _hasUserChangedTutorial = true;
    _hasSeenGallerySwitchTutorial = true;
    const reward = 10000.0;
    playerCash += reward;
    _starterTutorialStep = 4;
    unawaited(SoundService.playLevelUp());
    hapticHeavy();
    _addActivity(
      title: 'Başlangıç Rehberi Tamamlandı!',
      subtitle: 'Holding kurulum sermayesi',
      amount: reward,
      isPositive: true,
      category: ActivityCategory.reward,
    );
    postTransactionBadge(
      title: 'Mezuniyet Ödülü!',
      amount: reward,
      isBuy: false,
      icon: Icons.workspace_premium_rounded,
    );
    updateNetWorth();
    saveGame();
    notifyListeners();
    await _persistStarterTutorial();
  }

  Future<void> skipStarterTutorial() async {
    _hasUserChangedStarterTutorial = true;
    _hasUserChangedTutorial = true;
    _hasSeenGallerySwitchTutorial = true;
    _starterTutorialStep = 4;
    notifyListeners();
    await _persistStarterTutorial();
  }

  Future<void> resetStarterTutorial() async {
    _hasUserChangedStarterTutorial = true;
    _hasUserChangedTutorial = true;
    _hasSeenGallerySwitchTutorial = false;
    _starterTutorialStep = 0;
    _starterTutorialTapProgress = 0;
    notifyListeners();
    await _persistStarterTutorial();
  }

  Future<void> markGallerySwitchTutorialSeen() async {
    _hasUserChangedTutorial = true;
    if (!_hasSeenGallerySwitchTutorial) {
      _hasSeenGallerySwitchTutorial = true;
      notifyListeners();
    }
    if (_starterTutorialStep == 2) {
      _hasUserChangedStarterTutorial = true;
      _starterTutorialStep = 3;
      notifyListeners();
    }
    await _persistStarterTutorial();
  }

  Future<void> resetGallerySwitchTutorial() async {
    await resetStarterTutorial();
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _hasUserChangedSound = true;
    SoundService.enabled = enabled;
    if (_soundEnabled != enabled) {
      _soundEnabled = enabled;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_soundEnabledKey, enabled);
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _hasUserChangedTheme = true;
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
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

  Future<void> setHapticEnabled(bool enabled) async {
    _hasUserChangedHaptic = true;
    if (_hapticEnabled != enabled) {
      _hapticEnabled = enabled;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_hapticKey, enabled);
    } catch (_) {}
  }

  void hapticLight() {
    if (_hapticEnabled) HapticFeedback.lightImpact();
  }

  void hapticMedium() {
    if (_hapticEnabled) HapticFeedback.mediumImpact();
  }

  void hapticHeavy() {
    if (_hapticEnabled) HapticFeedback.heavyImpact();
  }

  void hapticSelection() {
    if (_hapticEnabled) HapticFeedback.selectionClick();
  }

  void setProfileIdentity({
    required String newPlayerName,
    required String newHoldingName,
  }) {
    final trimmedPlayer = newPlayerName.trim();
    final trimmedHolding = newHoldingName.trim();
    if (trimmedPlayer.isNotEmpty) playerName = trimmedPlayer;
    if (trimmedHolding.isNotEmpty) holdingName = trimmedHolding;
    saveGame();
    notifyListeners();
  }

  void _addActivity({
    required String title,
    required String subtitle,
    required double amount,
    required bool isPositive,
    required ActivityCategory category,
  }) {
    activityLog.insert(
      0,
      ActivityLogEntry(
        title: title,
        subtitle: subtitle,
        amount: amount,
        isPositive: isPositive,
        category: category,
      ),
    );
    if (activityLog.length > 40) {
      activityLog.removeRange(40, activityLog.length);
    }
  }

  Future<void> syncHomeWidget() async {
    await HomeWidgetService.syncSnapshot(
      holdingName: holdingName,
      cash: playerCash,
      netWorth: totalNetWorth,
      hourlyIncome: effectivePassiveIncomePerHour,
      marketTrendName: activeTrend.displayName,
    );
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
              clickerState.showroomState.isLicenseUpgrading ||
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
    if (dailyQuestState.ensureCurrentDay(ipoMultiplier)) {
      _notifyDailyQuestChanged();
    }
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
        final rentMult = realEstateRentBonusMultiplier;
        for (final prop in realEstateState.properties) {
          if (prop.isOwned) {
            prop.totalRentCollected +=
                prop.hourlyRent * rentMult * realHoursPassed;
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
        _scheduleNoticeTimer(const Duration(seconds: 5), () {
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

    _evaluateLimitOrders();
    realEstateState.tickMarket(activeTrend, _rng);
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
      _addActivity(
        title: 'Aylık Temettü',
        subtitle: 'Hisse & Fon getirisi',
        amount: dividendAmount,
        isPositive: true,
        category: ActivityCategory.market,
      );
      _scheduleNoticeTimer(const Duration(seconds: 4), () {
        monthlyDividendNotice = null;
        notifyListeners();
      });
    }
  }

  void _notifyDailyQuestChanged() {
    dailyQuestVersionNotifier.value += 1;
  }

  // MARK: - Clicker
  TapResult tapToEarn() {
    final base = clickerState.cashPerClick;
    final multiplier = wealthLevel.tapMultiplier * ipoMultiplier;
    final isCritical = _rng.nextDouble() < 0.10;
    final critMultiplier = isCritical ? (2.0 + _rng.nextDouble()) : 1.0;
    final earned = base * multiplier * critMultiplier;

    final prevLevel = wealthLevel.level;
    playerCash += earned;
    totalTapsCount += 1;
    totalTapEarnings += earned;
    final dayChanged = dailyQuestState.ensureCurrentDay(ipoMultiplier);
    final questProgressed =
        dailyQuestState.recordProgress(DailyQuestType.tapCount);
    final justCompletedTapQuest = questProgressed &&
        dailyQuestState.quests.any(
          (q) => q.type == DailyQuestType.tapCount && q.isCompleted,
        );
    if (dayChanged || questProgressed) {
      _notifyDailyQuestChanged();
    }
    updateNetWorth();
    unawaited(SoundService.playTap());
    if (_starterTutorialStep == 0) {
      unawaited(_advanceStarterTutorialFromTap());
    } else if (wealthLevel.level != prevLevel ||
        dayChanged ||
        justCompletedTapQuest) {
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
    unawaited(SoundService.playBuy());
    hapticHeavy();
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
    unawaited(SoundService.playBuy());
    hapticHeavy();
    notifyListeners();
  }

  // MARK: - İşletmeler & Yöneticiler
  double getBusinessPassiveIncomePerHour(IdleBusiness business) {
    final base = business.totalIncomePerHour * ipoMultiplier;
    if (business.assignedExecutiveId != null) {
      for (final exec in executivePool.hiredExecutives) {
        if (exec.id == business.assignedExecutiveId) {
          return base * (1.0 + exec.revenueMultiplierBonus);
        }
      }
    }
    return base;
  }

  double get realEstateConstructionDiscount {
    for (final b in clickerState.businesses) {
      if (b.id == 'construction') {
        return RealEstateState.constructionDiscountRate(b.level);
      }
    }
    return 0.0;
  }

  double get realEstateRentBonusMultiplier {
    double mult = ipoMultiplier;
    final hasMansion = luxuryState.assets.any(
      (a) => a.id == 'luxury_bosphorus_mansion' && a.isPurchased,
    );
    if (hasMansion) mult *= 1.15;
    return mult;
  }

  double get totalRealEstateValue => realEstateState.totalPortfolioValue;

  double get totalRealEstateHourlyRent =>
      realEstateState.totalHourlyRent * realEstateRentBonusMultiplier;

  double get effectivePassiveIncomePerHour {
    final businessIncome = clickerState.businesses
        .where((b) => b.id != 'auto_gallery' && b.level > 0)
        .fold(0.0, (s, b) => s + getBusinessPassiveIncomePerHour(b));
    return businessIncome + totalRealEstateHourlyRent;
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
    dailyQuestState.ensureCurrentDay(ipoMultiplier);
    dailyQuestState.recordProgress(DailyQuestType.upgradeBusiness);
    _addActivity(
      title: isFirst ? '${b.name} Açıldı' : '${b.name} Sv.$nextLvl',
      subtitle: 'İşletme yatırımı',
      amount: cost,
      isPositive: false,
      category: ActivityCategory.business,
    );
    updateNetWorth();
    saveGame();

    final remSecs = b.remainingUpgradeSeconds().round();
    if (_notificationsEnabled && remSecs >= 5) {
      unawaited(NotificationService.schedule(
        id: NotificationService.idUpgradeComplete,
        title: '${b.name} Tamamlandı!',
        body: 'Sv.$nextLvl inşaatı bitti, saatlik gelirin arttı.',
        delay: Duration(seconds: remSecs),
        enabled: _notificationsEnabled,
        sound: _notificationSound,
      ));
    }

    postTransactionBadge(
      title: isFirst ? '${b.name} Açıldı' : '${b.name} Sv.$nextLvl',
      amount: cost,
      isBuy: true,
      icon: b.icon,
    );
    unawaited(SoundService.playBuy());
    hapticMedium();
    if (_starterTutorialStep == 3) {
      unawaited(completeStarterTutorialHoldingStep());
    }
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
    unawaited(SoundService.playBuy());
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
    if (clickerState.showroomState.checkAndCompleteLicenseUpgrade()) {
      didAny = true;
      postTransactionBadge(
        title: 'Galeri Lisansı Onaylandı!',
        amount: 0,
        isBuy: false,
        icon: Icons.workspace_premium_rounded,
      );
      unawaited(SoundService.playLevelUp());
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
          unawaited(SoundService.playCashSell());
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

  /// Holding'deki Oto Galeri şirketinin seviyesi tüm araç satışlarına bonus verir.
  double get autoGallerySaleBonusMultiplier {
    for (final b in clickerState.businesses) {
      if (b.id == 'auto_gallery' && b.level > 0) {
        return 1.0 + min(0.50, b.level * 0.05);
      }
    }
    return 1.0;
  }

  /// Holding'deki Oto Galeri şirketinin seviyesi araç restorasyon süresini kısaltır.
  double get autoGalleryRestoreSpeedDiscount {
    for (final b in clickerState.businesses) {
      if (b.id == 'auto_gallery' && b.level > 0) {
        return min(0.45, b.level * 0.05);
      }
    }
    return 0.0;
  }

  void refreshAuctionMarket() {
    clickerState.showroomState.marketAuctionCars =
        ShowroomState.generateSampleAuctionCars(
      isLuxuryUnlocked: clickerState.showroomState.isLuxuryShowroomUnlocked,
      licenseTier: clickerState.showroomState.licenseTier,
    );
    clickerState.showroomState.lastMarketRefreshDate = DateTime.now();
    notifyListeners();
  }

  ({bool success, String message}) payForCarExpertise(String carId) {
    ShowroomCar? target;
    for (final c in clickerState.showroomState.marketAuctionCars) {
      if (c.id == carId) {
        target = c;
        break;
      }
    }
    if (target == null) {
      for (final c in clickerState.showroomState.inventoryCars) {
        if (c.id == carId) {
          target = c;
          break;
        }
      }
    }
    if (target == null) {
      for (final slot in clickerState.showroomState.slots) {
        if (slot.car?.id == carId) {
          target = slot.car;
          break;
        }
      }
    }
    if (target == null) {
      return (success: false, message: 'Araç bulunamadı.');
    }
    if (target.hasPaidExpertise || target.isRestored) {
      return (success: true, message: 'Ekspertiz raporu zaten açık.');
    }
    final fee = target.expertiseFee;
    if (playerCash < fee) {
      hapticLight();
      unawaited(SoundService.playError());
      return (
        success: false,
        message: 'Ekspertiz için ${Formatters.formatShort(fee)} gerekli.',
      );
    }

    playerCash -= fee;
    target.hasPaidExpertise = true;
    _addActivity(
      title: 'Ekspertiz: ${target.name}',
      subtitle: '10 nokta kaporta & mekanik rapor',
      amount: fee,
      isPositive: false,
      category: ActivityCategory.business,
    );
    postTransactionBadge(
      title: 'Ekspertiz Alındı',
      amount: fee,
      isBuy: true,
      icon: Icons.fact_check_rounded,
    );
    unawaited(SoundService.playBuy());
    hapticMedium();
    updateNetWorth();
    saveGame();
    notifyListeners();
    return (success: true, message: 'Ekspertiz raporu hazır!');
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
    hapticMedium();
    unawaited(SoundService.playBuy());
    notifyListeners();
  }

  void startCarRestoration(String carId) {
    void restore(ShowroomCar car) {
      final cost = car.restorationCost;
      if (car.isRestored || car.isRestoring || playerCash < cost) return;
      playerCash -= cost;
      car.isRestoring = true;
      final speedFactor = 1.0 - autoGalleryRestoreSpeedDiscount;
      final durationSec = max(15.0, car.restorationDurationSeconds * speedFactor);
      car.restoreFinishTimestamp =
          DateTime.now().add(Duration(seconds: durationSec.round()));
      updateNetWorth();
      saveGame();
      final remRestore = car.remainingRestoreSeconds().round();
      if (_notificationsEnabled && remRestore >= 5) {
        unawaited(NotificationService.schedule(
          id: NotificationService.idRestorationComplete,
          title: 'Restorasyon Hazır: ${car.name}',
          body: 'Aracın kusursuz hale geldi! Vitrine koyup kârla satabilirsin.',
          delay: Duration(seconds: remRestore),
          enabled: _notificationsEnabled,
          sound: _notificationSound,
        ));
      }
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
    hapticMedium();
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
    final mult = clickerState.showroomState.synergySaleMultiplier *
        autoGallerySaleBonusMultiplier;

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
      unawaited(SoundService.playCashSell());
      hapticMedium();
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
        unawaited(SoundService.playCashSell());
        hapticMedium();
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

  ({bool success, String message}) startShowroomLicenseUpgrade() {
    final s = clickerState.showroomState;
    if (s.isLicenseUpgrading) {
      unawaited(SoundService.playError());
      return (success: false, message: 'Ruhsat onayı zaten devam ediyor.');
    }
    final next = s.nextLicenseInfo;
    if (next == null) {
      return (success: false, message: 'En üst galeri lisansı zaten açık.');
    }
    if (playerCash < next.cost) {
      unawaited(SoundService.playError());
      return (
        success: false,
        message: 'Yetersiz bakiye (${Formatters.formatShort(next.cost)} gerekli).',
      );
    }

    playerCash -= next.cost;
    s.pendingLicenseTier = next.tier;
    s.licenseUnlockTimestamp = DateTime.now().add(next.duration);
    _addActivity(
      title: '${next.title} Başvurusu',
      subtitle: 'Onay süresi: ${next.durationLabel}',
      amount: next.cost,
      isPositive: false,
      category: ActivityCategory.business,
    );
    postTransactionBadge(
      title: '${next.title} Başlatıldı',
      amount: next.cost,
      isBuy: true,
      icon: Icons.workspace_premium_rounded,
    );
    unawaited(SoundService.playBuy());
    hapticMedium();
    updateNetWorth();
    saveGame();

    if (_notificationsEnabled) {
      unawaited(NotificationService.schedule(
        id: NotificationService.idShowroomLicenseComplete,
        title: '${next.title} Onaylandı!',
        body: 'Yeni araç segmentleri Oto Galeri pazarında seni bekliyor.',
        delay: next.duration,
        enabled: _notificationsEnabled,
        sound: _notificationSound,
      ));
    }

    notifyListeners();
    return (
      success: true,
      message: '${next.title} başvurusu alındı! Onay süresi: ${next.durationLabel}.',
    );
  }

  void unlockLuxuryShowroom() {
    final s = clickerState.showroomState;
    if (s.licenseTier < 3) {
      startShowroomLicenseUpgrade();
      return;
    }
    final cost = s.luxuryShowroomUnlockCost;
    if (s.isLuxuryShowroomUnlocked || playerCash < cost) {
      return;
    }
    playerCash -= cost;
    s.isLuxuryShowroomUnlocked = true;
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
    final res = bankState.borrow(
      package: package,
      amount: amount,
      playerNetWorth: totalNetWorth,
      hourlyPassiveIncome: effectivePassiveIncomePerHour,
    );
    if (res.success) {
      playerCash += amount;
      _addActivity(
        title: package.title,
        subtitle: 'Kredi kullanımı',
        amount: amount,
        isPositive: true,
        category: ActivityCategory.bank,
      );
      updateNetWorth();
      saveGame();
      checkAchievements();
      unawaited(SoundService.playCashSell());
      notifyListeners();
    } else {
      unawaited(SoundService.playError());
    }
    return (success: res.success, message: res.message);
  }

  ({bool success, String message}) payOffLoanEarly(String loanId) {
    final res = bankState.payOffLoanEarly(loanId, playerCash);
    if (res.success) {
      final paid = playerCash - res.updatedCash;
      playerCash = res.updatedCash;
      _addActivity(
        title: 'Kredi Erken Kapama',
        subtitle: '+45 Findeks Puanı',
        amount: paid,
        isPositive: false,
        category: ActivityCategory.bank,
      );
      updateNetWorth();
      saveGame();
      checkAchievements();
      unawaited(SoundService.playBuy());
      notifyListeners();
    } else {
      unawaited(SoundService.playError());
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
      unawaited(SoundService.playBuy());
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
      unawaited(SoundService.playLevelUp());
      _scheduleNoticeTimer(const Duration(seconds: 4), () {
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
    unawaited(SoundService.playBuy());
    notifyListeners();
    return true;
  }

  Future<StreakDayReward?> claimDailyStreak() async {
    final reward = await streakState.claimToday();
    if (reward == null) return null;
    playerCash += reward.cashBonus;
    _addActivity(
      title: 'Günlük Giriş Ödülü',
      subtitle: '${reward.day}. Gün serisi',
      amount: reward.cashBonus,
      isPositive: true,
      category: ActivityCategory.reward,
    );
    updateNetWorth();
    saveGame();
    unawaited(SoundService.playCashSell());
    if (_notificationsEnabled) {
      unawaited(NotificationService.schedule(
        id: NotificationService.idDailyStreakReminder,
        title: 'Günlük Giriş Ödülü Hazır!',
        body: 'Serini bozmadan ${reward.day + 1}. gün bonusunu al.',
        delay: const Duration(hours: 24),
        enabled: _notificationsEnabled,
        sound: _notificationSound,
      ));
    }
    notifyListeners();
    return reward;
  }

  bool claimDailyQuest(String questId) {
    dailyQuestState.ensureCurrentDay(ipoMultiplier);
    final idx = dailyQuestState.quests.indexWhere((q) => q.id == questId);
    if (idx == -1) return false;
    final quest = dailyQuestState.quests[idx];
    if (!quest.isCompleted || quest.isClaimed) return false;

    quest.isClaimed = true;
    playerCash += quest.rewardCash;
    _addActivity(
      title: 'Görev Ödülü: ${quest.title}',
      subtitle: quest.description,
      amount: quest.rewardCash,
      isPositive: true,
      category: ActivityCategory.reward,
    );
    postTransactionBadge(
      title: 'Görev Tamam',
      amount: quest.rewardCash,
      isBuy: false,
      icon: Icons.task_alt_rounded,
    );
    unawaited(SoundService.playCashSell());
    hapticMedium();
    _notifyDailyQuestChanged();
    updateNetWorth();
    saveGame();
    notifyListeners();
    return true;
  }

  ({bool success, String message}) performIpo() {
    if (!canPerformIpo) {
      unawaited(SoundService.playError());
      return (
        success: false,
        message:
            'Halka arz için ${Formatters.formatShort(nextIpoRequirement)} toplam servet gerekli.',
      );
    }
    ipoCount += 1;
    final starterCash = 10000.0 * ipoMultiplier;
    final bonusWorth = totalNetWorth;

    playerCash = starterCash;
    for (final asset in AssetType.values) {
      portfolio[asset] = 0.0;
      portfolioCostBasis[asset] = 0.0;
    }
    clickerState = IdleClickerState();
    gameTime = GameTimeState();
    bankState = BankSystemState();
    executivePool = ExecutivePool();
    luxuryState = LuxuryPrestigeState();
    realEstateState = RealEstateState();
    limitOrders = [];
    lastBusinessHourlyPayoutDate = DateTime.now();
    _engine.resetToInitialPrices();
    assetStates = _engine.currentStates;
    activeTrend = _engine.activeTrend;

    dailyQuestState = DailyQuestState(quests: DailyQuestState.defaultQuestsForToday(ipoMultiplier));
    _notifyDailyQuestChanged();
    _addActivity(
      title: 'Halka Arz (IPO #$ipoCount)',
      subtitle: '${Formatters.formatShort(bonusWorth)} değerlemeyle borsaya açıldı • Çarpan: ${ipoMultiplier.toStringAsFixed(2)}x',
      amount: starterCash,
      isPositive: true,
      category: ActivityCategory.ipo,
    );
    unawaited(SoundService.playLevelUp());
    hapticHeavy();
    updateNetWorth();
    saveGame();
    notifyListeners();
    return (
      success: true,
      message:
          'Tebrikler! $holdingName Halka Arz #$ipoCount tamamlandı! Kalıcı gelir çarpanın: ${ipoMultiplier.toStringAsFixed(2)}x',
    );
  }

  // MARK: - Gayrimenkul
  ({bool success, String message}) buyRealEstate(String propertyId) {
    final res = realEstateState.buyUnit(
      propertyId,
      playerCash,
      discountRate: realEstateConstructionDiscount,
    );
    if (!res.success || res.property == null) {
      unawaited(SoundService.playError());
      return (success: false, message: res.message);
    }
    playerCash -= res.cost;
    _addActivity(
      title: '${res.property!.name} Alındı',
      subtitle: 'Gayrimenkul portföyü (${res.property!.ownedUnits}/${res.property!.maxUnits})',
      amount: res.cost,
      isPositive: false,
      category: ActivityCategory.realEstate,
    );
    postTransactionBadge(
      title: 'Mülk Alındı',
      amount: res.cost,
      isBuy: true,
      icon: Icons.real_estate_agent_rounded,
    );
    unawaited(SoundService.playBuy());
    hapticMedium();
    updateNetWorth();
    saveGame();
    notifyListeners();
    return (success: true, message: res.message);
  }

  ({bool success, String message}) sellRealEstate(String propertyId) {
    final res = realEstateState.sellUnit(propertyId);
    if (!res.success || res.property == null) {
      unawaited(SoundService.playError());
      return (success: false, message: res.message);
    }
    playerCash += res.proceeds;
    _addActivity(
      title: '${res.property!.name} Satıldı',
      subtitle: 'Ekspertiz satış geliri',
      amount: res.proceeds,
      isPositive: true,
      category: ActivityCategory.realEstate,
    );
    postTransactionBadge(
      title: 'Mülk Satışı',
      amount: res.proceeds,
      isBuy: false,
      icon: Icons.real_estate_agent_rounded,
    );
    unawaited(SoundService.playCashSell());
    hapticMedium();
    updateNetWorth();
    saveGame();
    notifyListeners();
    return (success: true, message: res.message);
  }

  ({bool success, String message}) renovateRealEstate(String propertyId) {
    final res = realEstateState.upgradeRenovation(
      propertyId,
      playerCash,
      discountRate: realEstateConstructionDiscount,
    );
    if (!res.success || res.property == null) {
      unawaited(SoundService.playError());
      return (success: false, message: res.message);
    }
    playerCash -= res.cost;
    _addActivity(
      title: '${res.property!.name} Tadilat',
      subtitle: res.property!.renovationLabel,
      amount: res.cost,
      isPositive: false,
      category: ActivityCategory.realEstate,
    );
    postTransactionBadge(
      title: 'Tadilat Tamam',
      amount: res.cost,
      isBuy: true,
      icon: Icons.construction_rounded,
    );
    unawaited(SoundService.playBuy());
    hapticMedium();
    updateNetWorth();
    saveGame();
    notifyListeners();
    return (success: true, message: res.message);
  }

  void setRealEstateTenantStrategy(String propertyId, TenantStrategy strategy) {
    if (!realEstateState.setTenantStrategy(propertyId, strategy)) return;
    hapticSelection();
    saveGame();
    notifyListeners();
  }

  SlotSpinResult? playSlotSpin(double betAmount) {
    if (betAmount <= 0 || playerCash < betAmount) return null;
    final res = casinoEngine.spinSlot(betAmount);
    playerCash += res.netProfit;
    final won = res.netProfit > 0;
    _addActivity(
      title: won ? 'Borsa Slot Kazancı' : 'Borsa Slot',
      subtitle: res.isJackpot
          ? 'Büyük İkramiye (x${res.payoutMultiplier.toStringAsFixed(0)})'
          : (won
              ? 'Çarpan: x${res.payoutMultiplier.toStringAsFixed(0)}'
              : 'Risk Odası turu'),
      amount: won ? res.netProfit : betAmount,
      isPositive: won,
      category: ActivityCategory.market,
    );
    if (res.isJackpot) {
      unawaited(SoundService.playLevelUp());
      hapticHeavy();
      postTransactionBadge(
        title: 'Büyük İkramiye!',
        amount: res.netProfit,
        isBuy: false,
        icon: Icons.diamond_rounded,
      );
    } else if (won) {
      unawaited(SoundService.playCashSell());
      hapticMedium();
    } else {
      unawaited(SoundService.playSlotSpin());
      hapticLight();
    }
    updateNetWorth();
    saveGame();
    notifyListeners();
    return res;
  }

  CoinFlipResult? playMarketCoinFlip(
    double betAmount,
    MarketBetSide choice, {
    PredictionRisk risk = PredictionRisk.classic2x,
  }) {
    if (betAmount <= 0 || playerCash < betAmount) return null;
    final res = casinoEngine.playMarketFlip(betAmount, choice, risk: risk);
    playerCash += res.netProfit;
    _addActivity(
      title: res.won ? 'Tahmin Kazancı (${risk.multiplier.toStringAsFixed(0)}x)' : 'Yön Tahmini',
      subtitle: '${choice.label} • ${res.won ? 'İsabetli' : 'Ters yön'}',
      amount: res.won ? res.netProfit : betAmount,
      isPositive: res.won,
      category: ActivityCategory.market,
    );
    if (res.won) {
      unawaited(SoundService.playCashSell());
      hapticMedium();
      postTransactionBadge(
        title: '${risk.multiplier.toStringAsFixed(0)}x Tahmin!',
        amount: res.netProfit,
        isBuy: false,
        icon: Icons.trending_up_rounded,
      );
    } else {
      unawaited(SoundService.playSlotSpin());
      hapticLight();
    }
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
    unawaited(SoundService.playCashSell());
    updateNetWorth();
    saveGame();
    notifyListeners();
  }

  void dismissOfflineEarnings() {
    lastBusinessHourlyPayoutDate = DateTime.now();
    pendingOfflineReport = null;
    notifyListeners();
  }

  // MARK: - Borsa Al/Sat & Limit Emirler
  ({bool success, String message}) placeLimitOrder({
    required AssetType asset,
    required bool isBuy,
    required double targetPrice,
    required double quantity,
  }) {
    if (targetPrice <= 0 || quantity <= 0) {
      unawaited(SoundService.playError());
      return (success: false, message: 'Geçersiz hedef fiyat veya miktar.');
    }
    if (isBuy && playerCash < targetPrice * quantity) {
      unawaited(SoundService.playError());
      return (success: false, message: 'Bu limit emir için nakit yetersiz.');
    }
    if (!isBuy && (portfolio[asset] ?? 0.0) < quantity) {
      unawaited(SoundService.playError());
      return (success: false, message: 'Satış emri için varlık miktarı yetersiz.');
    }
    limitOrders.insert(
      0,
      LimitOrder(
        asset: asset,
        isBuy: isBuy,
        targetPrice: targetPrice,
        quantity: quantity,
      ),
    );
    hapticSelection();
    saveGame();
    notifyListeners();
    return (
      success: true,
      message:
          '${asset.displayName.split(' ').first} için ${isBuy ? 'Alış' : 'Satış'} emri oluşturuldu.',
    );
  }

  void cancelLimitOrder(String orderId) {
    limitOrders.removeWhere((o) => o.id == orderId);
    saveGame();
    notifyListeners();
  }

  void _evaluateLimitOrders() {
    if (limitOrders.isEmpty) return;
    final remaining = <LimitOrder>[];
    for (final order in limitOrders) {
      final state = assetStates[order.asset];
      if (state == null) {
        remaining.add(order);
        continue;
      }
      final buyP = order.asset.buyPrice(state.currentPrice);
      final sellP = order.asset.sellPrice(state.currentPrice);
      if (order.isBuy && buyP <= order.targetPrice && playerCash >= buyP * order.quantity) {
        buyAsset(order.asset, order.quantity);
        limitOrderNotice =
            'Limit Alış Gerçekleşti: ${order.asset.displayName.split(' ').first}';
        _scheduleNoticeTimer(const Duration(seconds: 4), () {
          limitOrderNotice = null;
          notifyListeners();
        });
      } else if (!order.isBuy &&
          sellP >= order.targetPrice &&
          (portfolio[order.asset] ?? 0.0) >= order.quantity) {
        sellAsset(order.asset, order.quantity);
        limitOrderNotice =
            'Limit Satış Gerçekleşti: ${order.asset.displayName.split(' ').first}';
        _scheduleNoticeTimer(const Duration(seconds: 4), () {
          limitOrderNotice = null;
          notifyListeners();
        });
      } else {
        remaining.add(order);
      }
    }
    limitOrders = remaining;
  }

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
    totalTradesCount += 1;
    totalTradeVolume += totalCost;
    dailyQuestState.ensureCurrentDay(ipoMultiplier);
    dailyQuestState.recordProgress(DailyQuestType.tradeCount);

    _engine.processPlayerTransaction(
        asset: asset, amount: quantity, isBuy: true);
    assetStates = _engine.currentStates;
    _addActivity(
      title: '${asset.displayName.split(' ').first} Alım',
      subtitle: '${Formatters.formatQuantity(quantity)} @ ${Formatters.formatPrice(effectivePrice)}',
      amount: totalCost,
      isPositive: false,
      category: ActivityCategory.market,
    );
    updateNetWorth();
    saveGame();

    unawaited(SoundService.playBuy());
    hapticMedium();
    postTransactionBadge(
      title: '${asset.displayName.split(' ').first} Alındı',
      amount: totalCost,
      isBuy: true,
      icon: asset.icon,
    );
    if (_starterTutorialStep == 1) {
      unawaited(_advanceStarterTutorialFromMarketBuy());
    }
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
    final avgCost = portfolioCostBasis[asset] ?? effectivePrice;
    final profit = (effectivePrice - avgCost) * quantity;
    if (profit > biggestSingleProfit) {
      biggestSingleProfit = profit;
    }

    final remaining = owned - quantity;
    if (remaining <= 0.0001) {
      portfolio[asset] = 0.0;
      portfolioCostBasis[asset] = 0.0;
    } else {
      portfolio[asset] = remaining;
    }
    playerCash += totalRevenue;
    totalTradesCount += 1;
    totalTradeVolume += totalRevenue;
    dailyQuestState.ensureCurrentDay(ipoMultiplier);
    dailyQuestState.recordProgress(DailyQuestType.tradeCount);

    _engine.processPlayerTransaction(
        asset: asset, amount: quantity, isBuy: false);
    assetStates = _engine.currentStates;
    _addActivity(
      title: '${asset.displayName.split(' ').first} Satış',
      subtitle: '${Formatters.formatQuantity(quantity)} • K/Z: ${profit >= 0 ? '+' : ''}${Formatters.formatShort(profit)}',
      amount: totalRevenue,
      isPositive: true,
      category: ActivityCategory.market,
    );
    updateNetWorth();
    saveGame();

    unawaited(SoundService.playCashSell());
    hapticLight();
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

    _scheduleNoticeTimer(const Duration(seconds: 3), () {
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
        luxuryState.totalLuxuryAssetValue +
        totalRealEstateValue;
    wealthLevel = WealthLevel.current(totalNetWorth);
    cashNotifier.value = playerCash;
    netWorthNotifier.value = totalNetWorth;

    if (wealthLevel.level > prevLevel) {
      levelUpCelebration = wealthLevel;
      unawaited(SoundService.playLevelUp());
      _scheduleNoticeTimer(const Duration(seconds: 4), () {
        if (levelUpCelebration?.level == wealthLevel.level) {
          levelUpCelebration = null;
          notifyListeners();
        }
      });
    }
  }

  Map<String, dynamic> _buildSavePayload() => {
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
        'realEstateState': realEstateState.toJson(),
        'playerName': playerName,
        'holdingName': holdingName,
        'ipoCount': ipoCount,
        'totalTapsCount': totalTapsCount,
        'totalTapEarnings': totalTapEarnings,
        'totalTradesCount': totalTradesCount,
        'totalTradeVolume': totalTradeVolume,
        'biggestSingleProfit': biggestSingleProfit,
        'dailyQuestState': dailyQuestState.toJson(),
        'limitOrders': limitOrders.map((o) => o.toJson()).toList(),
        'activityLog': activityLog.map((e) => e.toJson()).toList(),
      };

  String exportSaveJson() => jsonEncode(_buildSavePayload());

  Future<void> saveGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(_buildSavePayload()));
      lastSavedAt = DateTime.now();
      syncHomeWidget();
      unawaited(_scheduleOfflineVaultNotification());
    } catch (_) {}
  }

  Future<void> loadGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      _applySaveJson(decoded, checkOfflineEarnings: true);
      updateNetWorth();
      notifyListeners();
    } catch (_) {}
  }

  Future<({bool success, String message})> importSaveJson(String raw) async {
    try {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) {
        return (success: false, message: 'Yedek kodu boş olamaz.');
      }
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, dynamic> ||
          (!decoded.containsKey('playerCash') &&
              !decoded.containsKey('clickerState'))) {
        return (success: false, message: 'Geçersiz kayıt yedek formatı.');
      }
      _applySaveJson(decoded, checkOfflineEarnings: false);
      pendingOfflineReport = null;
      updateNetWorth();
      await saveGame();
      notifyListeners();
      return (success: true, message: 'Kayıt yedeği başarıyla yüklendi!');
    } catch (_) {
      return (success: false, message: 'JSON okunamadı. Kodu kontrol et.');
    }
  }

  void _applySaveJson(
    Map<String, dynamic> json, {
    required bool checkOfflineEarnings,
  }) {
    playerCash = (json['playerCash'] as num?)?.toDouble() ?? 0.0;

    final savedPortfolio = json['portfolio'] as Map<String, dynamic>?;
    if (savedPortfolio != null) {
      for (final asset in AssetType.values) {
        portfolio[asset] = 0.0;
      }
      for (final entry in savedPortfolio.entries) {
        final asset = AssetType.fromRaw(entry.key);
        if (asset != null) {
          portfolio[asset] = (entry.value as num).toDouble();
        }
      }
    }

    final savedBasis = json['portfolioCostBasis'] as Map<String, dynamic>?;
    if (savedBasis != null) {
      for (final asset in AssetType.values) {
        portfolioCostBasis[asset] = 0.0;
      }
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
      gameTime = GameTimeState.fromJson(json['gameTime'] as Map<String, dynamic>);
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
      luxuryState =
          LuxuryPrestigeState.fromJson(json['luxuryState'] as Map<String, dynamic>);
    }

    if (json['realEstateState'] is Map<String, dynamic>) {
      realEstateState =
          RealEstateState.fromJson(json['realEstateState'] as Map<String, dynamic>);
    }

    playerName = (json['playerName'] as String?)?.trim().isNotEmpty == true
        ? json['playerName'] as String
        : 'Patron';
    holdingName = (json['holdingName'] as String?)?.trim().isNotEmpty == true
        ? json['holdingName'] as String
        : 'Anadolu Holding';
    ipoCount = (json['ipoCount'] as num?)?.toInt() ?? 0;
    totalTapsCount = (json['totalTapsCount'] as num?)?.toInt() ?? 0;
    totalTapEarnings = (json['totalTapEarnings'] as num?)?.toDouble() ?? 0.0;
    totalTradesCount = (json['totalTradesCount'] as num?)?.toInt() ?? 0;
    totalTradeVolume = (json['totalTradeVolume'] as num?)?.toDouble() ?? 0.0;
    biggestSingleProfit =
        (json['biggestSingleProfit'] as num?)?.toDouble() ?? 0.0;

    if (json['dailyQuestState'] is Map<String, dynamic>) {
      dailyQuestState =
          DailyQuestState.fromJson(json['dailyQuestState'] as Map<String, dynamic>);
    }
    dailyQuestState.ensureCurrentDay(ipoMultiplier);
    _notifyDailyQuestChanged();

    if (json['limitOrders'] is List) {
      limitOrders = (json['limitOrders'] as List)
          .whereType<Map<String, dynamic>>()
          .map(LimitOrder.fromJson)
          .toList();
    }

    if (json['activityLog'] is List) {
      activityLog = (json['activityLog'] as List)
          .whereType<Map<String, dynamic>>()
          .map(ActivityLogEntry.fromJson)
          .toList();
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
    if (checkOfflineEarnings && json['lastActiveTimestamp'] is String) {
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
                  .length +
              realEstateState.ownedPropertyTypeCount;
          pendingOfflineReport = OfflineEarningsReport(
            elapsedSeconds: elapsed,
            totalEarned: earned,
            activeBusinessesCount: activeCount,
          );
        }
      }
    }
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
    realEstateState = RealEstateState();
    ipoCount = 0;
    totalTapsCount = 0;
    totalTapEarnings = 0.0;
    totalTradesCount = 0;
    totalTradeVolume = 0.0;
    biggestSingleProfit = 0.0;
    dailyQuestState = DailyQuestState();
    _notifyDailyQuestChanged();
    limitOrders = [];
    activityLog = [];
    lastBusinessHourlyPayoutDate = DateTime.now();
    _engine.resetToInitialPrices();
    assetStates = _engine.currentStates;
    activeTrend = _engine.activeTrend;
    updateNetWorth();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    syncHomeWidget();
    unawaited(NotificationService.cancelAll());
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    _secondTimer?.cancel();
    for (final t in _noticeTimers) {
      t.cancel();
    }
    _noticeTimers.clear();
    cashNotifier.dispose();
    netWorthNotifier.dispose();
    dailyQuestVersionNotifier.dispose();
    super.dispose();
  }
}

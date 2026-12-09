import 'dart:math';
import '../models/asset_type.dart';
import '../models/market_news_event.dart';
import '../models/market_trend.dart';

enum PriceDirection { rising, falling, stable }

class AssetState {
  final AssetType asset;
  double currentPrice;
  double previousPrice;
  double changePercentage;
  PriceDirection direction;
  double supplyDemandBias;
  List<double> priceHistory;

  AssetState({
    required this.asset,
    required this.currentPrice,
    double? previousPrice,
    this.changePercentage = 0.0,
    this.direction = PriceDirection.stable,
    this.supplyDemandBias = 0.0,
    List<double>? priceHistory,
  })  : previousPrice = previousPrice ?? currentPrice,
        priceHistory = priceHistory ?? List<double>.filled(12, currentPrice, growable: true);

  AssetState copy() => AssetState(
        asset: asset,
        currentPrice: currentPrice,
        previousPrice: previousPrice,
        changePercentage: changePercentage,
        direction: direction,
        supplyDemandBias: supplyDemandBias,
        priceHistory: List<double>.from(priceHistory),
      );
}

class EconomyTickResult {
  final Map<AssetType, AssetState> states;
  final MarketTrend activeTrend;
  final int trendRemainingTicks;
  final MarketNewsEvent? newsEvent;

  EconomyTickResult({
    required this.states,
    required this.activeTrend,
    required this.trendRemainingTicks,
    this.newsEvent,
  });
}

class EconomyEngine {
  static const int _maxHistoryLength = 120;
  final Random _rng = Random();
  final Map<AssetType, AssetState> _assetStates = {};
  final Map<AssetType, int> _correctionCooldownTicks = {};
  MarketTrend _activeTrend = MarketTrend.neutral;
  int _trendRemainingTicks = 30;

  EconomyEngine() {
    resetToInitialPrices();
  }

  Map<AssetType, AssetState> get currentStates =>
      _assetStates.map((k, v) => MapEntry(k, v.copy()));

  MarketTrend get activeTrend => _activeTrend;

  void resetToInitialPrices() {
    _assetStates.clear();
    for (final asset in AssetType.values) {
      _assetStates[asset] = AssetState(
        asset: asset,
        currentPrice: asset.initialPrice,
      );
    }
    _activeTrend = MarketTrend.neutral;
    _trendRemainingTicks = MarketTrend.randomDurationTicks(_rng);
    _correctionCooldownTicks.clear();
  }

  void loadSavedPrices(Map<AssetType, double> prices) {
    for (final entry in prices.entries) {
      final asset = entry.key;
      final price = entry.value;
      final state = _assetStates[asset];
      if (state == null) continue;

      double safePrice = price;
      if (asset.category == AssetCategory.fund && price > asset.initialPrice * 2.0) {
        safePrice = asset.initialPrice;
      } else if (asset == AssetType.realEstate && price > asset.initialPrice * 1.5) {
        safePrice = asset.initialPrice;
      }

      state.currentPrice = safePrice;
      state.previousPrice = safePrice;
      state.priceHistory = List<double>.filled(12, safePrice, growable: true);
    }
  }

  void processPlayerTransaction({
    required AssetType asset,
    required double amount,
    required bool isBuy,
  }) {
    if (amount <= 0) return;
    final state = _assetStates[asset];
    if (state == null) return;

    final normalizedVolume = amount / asset.marketLiquidityMultiplier;
    final weightedImpact = min(normalizedVolume * asset.liquiditySensitivity, 0.04);
    final elasticityFactor = isBuy ? weightedImpact : -weightedImpact;

    state.supplyDemandBias =
        (state.supplyDemandBias + elasticityFactor).clamp(-0.12, 0.12);
  }

  double _randRange(double minVal, double maxVal) =>
      minVal + _rng.nextDouble() * (maxVal - minVal);

  EconomyTickResult updateMarket({MarketNewsEvent? incomingNews}) {
    _trendRemainingTicks -= 1;
    if (_trendRemainingTicks <= 0) {
      _activeTrend = _activeTrend.nextRandomTrend(_rng);
      _trendRemainingTicks = MarketTrend.randomDurationTicks(_rng);
    }

    for (final asset in AssetType.values) {
      final cd = _correctionCooldownTicks[asset] ?? 0;
      if (cd > 0) {
        _correctionCooldownTicks[asset] = cd - 1;
      }
    }

    for (final asset in AssetType.values) {
      if (asset == AssetType.realEstate) continue;
      final state = _assetStates[asset];
      if (state == null) continue;

      final previousPrice = state.currentPrice;
      final randomWalk = _randRange(-1.0, 1.0);

      final volatilityEffect = randomWalk * asset.baseVolatility;
      final trendEffect = _activeTrend.impact(asset);
      final demandEffect = state.supplyDemandBias * 0.15;

      state.supplyDemandBias *= 0.82;
      if (state.supplyDemandBias.abs() < 0.0001) {
        state.supplyDemandBias = 0.0;
      }

      final naturalGrowth = asset.longTermTrend;
      final newsShock = incomingNews?.impacts[asset] ?? 0.0;

      double correctionShock = 0.0;
      final baselineRatio = previousPrice / asset.initialPrice;

      if (asset.category == AssetCategory.currency) {
        final cd = _correctionCooldownTicks[asset] ?? 0;
        if (cd <= 0 && baselineRatio >= 1.32) {
          final shouldIntervene =
              (baselineRatio >= 1.38) || (_rng.nextDouble() < 0.25);
          if (shouldIntervene) {
            correctionShock = -_randRange(0.075, 0.095);
            _correctionCooldownTicks[asset] = 45;
          }
        } else if (baselineRatio < 0.95) {
          correctionShock = _randRange(0.02, 0.035);
        }
      } else if (asset.category == AssetCategory.stock) {
        final cd = _correctionCooldownTicks[asset] ?? 0;
        if (cd <= 0 && baselineRatio > 1.80 && _rng.nextDouble() < 0.25) {
          correctionShock = -_randRange(0.08, 0.12);
          _correctionCooldownTicks[asset] = 35;
        }
      } else if (asset.category == AssetCategory.fund) {
        final cd = _correctionCooldownTicks[asset] ?? 0;
        if (cd <= 0 && baselineRatio > 1.25 && _rng.nextDouble() < 0.35) {
          correctionShock = -_randRange(0.04, 0.07);
          _correctionCooldownTicks[asset] = 30;
        }
      }

      double stabilizer = 0.0;
      if (asset.category == AssetCategory.currency) {
        if (baselineRatio > 1.35) {
          stabilizer = -0.0006 * min(baselineRatio - 1.30, 2.0);
        } else if (baselineRatio < 0.90) {
          stabilizer = 0.0006 * (1.0 - baselineRatio);
        }
      } else if (asset.category == AssetCategory.stock) {
        if (baselineRatio > 1.80) {
          stabilizer = -0.0008 * (baselineRatio - 1.5);
        } else if (baselineRatio < 0.75) {
          stabilizer = 0.0014 * min(0.95 - baselineRatio, 1.5);
        }
      } else if (asset.category == AssetCategory.fund) {
        if (baselineRatio > 1.20) {
          stabilizer = -0.0015 * (baselineRatio - 1.10);
        } else if (baselineRatio < 0.90) {
          stabilizer = 0.0012 * (1.0 - baselineRatio);
        }
      }

      double totalDeltaRatio = volatilityEffect +
          trendEffect +
          demandEffect +
          naturalGrowth +
          newsShock +
          stabilizer +
          correctionShock;
      totalDeltaRatio = totalDeltaRatio.clamp(-0.012, 0.018);

      double newPrice = previousPrice * (1.0 + totalDeltaRatio);
      if (newPrice < asset.minimumPrice) {
        newPrice = asset.minimumPrice;
      }

      final changePct = ((newPrice - previousPrice) / previousPrice) * 100.0;
      final PriceDirection direction;
      if (changePct.abs() < 0.01) {
        direction = PriceDirection.stable;
      } else if (newPrice > previousPrice) {
        direction = PriceDirection.rising;
      } else {
        direction = PriceDirection.falling;
      }

      state.priceHistory.add(newPrice);
      if (state.priceHistory.length > _maxHistoryLength) {
        state.priceHistory.removeRange(
            0, state.priceHistory.length - _maxHistoryLength);
      }

      state.previousPrice = previousPrice;
      state.currentPrice = newPrice;
      state.changePercentage = changePct;
      state.direction = direction;
    }

    return EconomyTickResult(
      states: currentStates,
      activeTrend: _activeTrend,
      trendRemainingTicks: _trendRemainingTicks,
      newsEvent: incomingNews,
    );
  }
}

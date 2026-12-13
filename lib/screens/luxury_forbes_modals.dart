import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/casino_engine.dart';
import '../engines/economy_manager.dart';
import '../models/daily_streak_models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class LuxuryCatalogModal extends StatelessWidget {
  const LuxuryCatalogModal({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final lux = manager.luxuryState;
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
          children: [
            Row(
              children: [
                Icon(Icons.diamond_rounded, color: app.warning, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lüks Patron Koleksiyonu',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        'Prestij: ${lux.totalPrestigeScore} Puan • ${lux.purchasedCount}/${lux.assets.length} Varlık',
                        style: TextStyle(fontSize: 11.5, color: app.warning),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...lux.assets.map((item) {
              final canBuy =
                  !item.isPurchased && manager.playerCash >= item.price;
              final badgeColor =
                  app.adaptiveAccent(item.category.badgeColor, brightness);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(
                  context,
                  radius: 16,
                  backgroundColor: item.isPurchased
                      ? app.warning.withValues(alpha: 0.10)
                      : cs.surfaceContainer,
                  borderColor: item.isPurchased
                      ? app.warning
                      : badgeColor.withValues(alpha: 0.35),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(item.emoji, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                item.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 11, color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '+${item.prestigeScore} Prestij',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: app.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.details,
                      style: TextStyle(
                          fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              Formatters.formatShort(item.price),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (item.isPurchased)
                          Text(
                            'Sahipsiniz ✓',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: app.positive,
                            ),
                          )
                        else
                          ElevatedButton(
                            onPressed: canBuy
                                ? () => manager.buyLuxuryAsset(item.id)
                                : null,
                            child: const Text('Satın Al'),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class ForbesLeaderboardModal extends StatelessWidget {
  const ForbesLeaderboardModal({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final list = manager.luxuryState.generateForbesLeaderboard(
          manager.totalNetWorth,
          playerName: '${manager.playerName} • ${manager.holdingName}',
        );
        final myRank =
            manager.luxuryState.calculateForbesRank(manager.totalNetWorth);

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events_rounded, color: app.warning, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Forbes Milyarderler Sıralaması',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        'Güncel Sıranız: #$myRank',
                        style: TextStyle(fontSize: 12, color: app.warning),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...list.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: AppTheme.surfaceCard(
                  context,
                  radius: 14,
                  backgroundColor: item.isPlayer
                      ? app.warning.withValues(alpha: 0.12)
                      : cs.surfaceContainer,
                  borderColor: item.isPlayer ? app.warning : cs.outlineVariant,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 32,
                      child: Text(
                        '#${item.rank}',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: item.rank <= 3
                              ? app.warning
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: item.isPlayer
                          ? app.warning
                          : cs.surfaceContainerHigh,
                      child: Text(
                        item.initials,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: item.isPlayer ? Colors.white : cs.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                          Text(
                            item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 11, color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 0,
                      child: Text(
                        Formatters.formatShort(item.netWorth),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: app.positive,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class AchievementsModal extends StatelessWidget {
  const AchievementsModal({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final mgr = manager.achievementManager;
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
          children: [
            Text(
              'Başarımlar & Özel Kart Kaplamaları',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'KART KAPLAMALARI',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...mgr.customSkins.map((skin) {
              final active = mgr.activeSkinId == skin.id;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: skin.gradientColors),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: active
                        ? cs.primary
                        : Colors.white.withValues(alpha: 0.2),
                    width: active ? 2.0 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(skin.badgeIcon, color: skin.accentColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            skin.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            skin.isUnlocked
                                ? skin.subtitle
                                : 'Kilitli: ${skin.unlockRequirementText}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (skin.isUnlocked)
                      TextButton(
                        onPressed: () =>
                            manager.selectCardSkin(active ? null : skin.id),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        child: Text(active ? 'Varsayılan' : 'Kullan'),
                      ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 14),
            Text(
              'KARİYER BAŞARIMLARI',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...mgr.achievements.map((ach) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: AppTheme.surfaceCard(
                  context,
                  radius: 14,
                  backgroundColor: ach.isCompleted
                      ? app.positive.withValues(alpha: 0.10)
                      : cs.surfaceContainer,
                  borderColor:
                      ach.isCompleted ? app.positive : cs.outlineVariant,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          ach.icon,
                          color: ach.isCompleted
                              ? app.positive
                              : cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ach.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        if (ach.isCompleted)
                          Icon(Icons.check_circle_rounded,
                              color: app.positive, size: 18),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ach.descriptionText,
                      style: TextStyle(
                          fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ach.progressPercent,
                        backgroundColor: cs.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation(
                            ach.isCompleted ? app.positive : cs.primary),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ödül: ${ach.rewardDescription}',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: app.warning,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class DailyStreakModal extends StatelessWidget {
  const DailyStreakModal({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final streak = manager.streakState;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '7 Günlük Borsa Açılış Ödülü',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: DailyStreakState.rewards.map((r) {
                  final isCurrent = r.day == streak.currentStreakCount;
                  return Container(
                    constraints: const BoxConstraints(minWidth: 92),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 14,
                      backgroundColor: isCurrent
                          ? app.warning.withValues(alpha: 0.14)
                          : cs.surfaceContainer,
                      borderColor:
                          isCurrent ? app.warning : cs.outlineVariant,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Gün ${r.day}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.formatShort(r.cashBonus),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: app.positive,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: streak.hasClaimedToday
                      ? null
                      : () async {
                          await manager.claimDailyStreak();
                          if (context.mounted) Navigator.pop(context);
                        },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    streak.hasClaimedToday
                        ? 'Bugünkü Ödül Alındı ✓'
                        : 'Ödülü Al (${Formatters.formatShort(streak.currentReward.cashBonus)})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CasinoModal extends StatefulWidget {
  const CasinoModal({super.key});

  @override
  State<CasinoModal> createState() => _CasinoModalState();
}

class _CasinoModalState extends State<CasinoModal> {
  double _betAmount = 1000.0;
  SlotSpinResult? _lastSpin;
  CoinFlipResult? _lastFlip;
  PredictionRisk _selectedRisk = PredictionRisk.classic2x;
  bool _isSpinning = false;
  int _winStreak = 0;
  List<SlotSymbol> _displayedReels = const [
    SlotSymbol.diamond,
    SlotSymbol.seven,
    SlotSymbol.moneyBag,
  ];
  Timer? _spinTimer;
  final math.Random _visualRng = math.Random();

  @override
  void dispose() {
    _spinTimer?.cancel();
    super.dispose();
  }

  void _startSlotSpin(EconomyManager manager) {
    if (_isSpinning || manager.playerCash < _betAmount) return;
    final res = manager.playSlotSpin(_betAmount);
    if (res == null) return;

    _spinTimer?.cancel();
    setState(() {
      _isSpinning = true;
      _lastSpin = null;
    });

    const pool = SlotSymbol.values;
    int tick = 0;
    _spinTimer = Timer.periodic(const Duration(milliseconds: 65), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      tick += 1;
      setState(() {
        final s0 = tick >= 4
            ? res.symbols[0]
            : pool[_visualRng.nextInt(pool.length)];
        final s1 = tick >= 6
            ? res.symbols[1]
            : pool[_visualRng.nextInt(pool.length)];
        final s2 = tick >= 8
            ? res.symbols[2]
            : pool[_visualRng.nextInt(pool.length)];
        _displayedReels = [s0, s1, s2];
        if (tick >= 8) {
          _isSpinning = false;
          _lastSpin = res;
          timer.cancel();
        }
      });
    });
  }

  void _playPrediction(EconomyManager manager, MarketBetSide side) {
    if (_isSpinning || manager.playerCash < _betAmount) return;
    final res =
        manager.playMarketCoinFlip(_betAmount, side, risk: _selectedRisk);
    if (res == null) return;
    setState(() {
      _lastFlip = res;
      _winStreak = res.won ? _winStreak + 1 : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final cash = manager.playerCash;
        final canBet = !_isSpinning && _betAmount > 0 && cash >= _betAmount;
        final slotWon = !_isSpinning &&
            _lastSpin != null &&
            _lastSpin!.netProfit > 0;
        final multLabel = '${_selectedRisk.multiplier.toStringAsFixed(0)}x';

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 36),
          children: [
            // Üst Başlık & Canlı Kasa
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: app.negative.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.casino_rounded,
                      color: app.negative, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Risk Odası',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        'Borsa Slot & Kaldıraçlı Yön Tahmini',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: AppTheme.surfaceCard(context, radius: 12),
                    child: Text(
                      'Kasa: ${Formatters.formatShort(cash)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: app.positive,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Oyun Tarzı Jackpot Banner
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/risk_room_banner.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              cs.primaryContainer,
                              cs.surfaceContainerHighest,
                            ],
                          ),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.65),
                          ],
                          stops: const [0.55, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 9,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: app.warning.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: app.warning.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Text(
                              'VIP ARENA',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                                color: app.warning,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Yüksek Çarpanlı Borsa Masası',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Bahis Seçici Kartı
            Container(
              padding: const EdgeInsets.all(12),
              decoration: AppTheme.surfaceCard(context, radius: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'BAHİS TUTARI',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        Formatters.formatCurrency(_betAmount),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: canBet ? cs.primary : app.negative,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ...[1000.0, 10000.0, 100000.0, 1000000.0].map((amt) {
                        final active = (_betAmount - amt).abs() < 0.5;
                        return ChoiceChip(
                          label: Text(Formatters.formatShort(amt)),
                          selected: active,
                          visualDensity: VisualDensity.compact,
                          onSelected: _isSpinning
                              ? null
                              : (_) => setState(() => _betAmount = amt),
                        );
                      }),
                      ...[
                        (label: '%5', ratio: 0.05),
                        (label: '%15', ratio: 0.15),
                        (label: '%50', ratio: 0.50),
                        (label: 'MAX', ratio: 1.0),
                      ].map((pct) {
                        final raw = cash * pct.ratio;
                        final target =
                            pct.ratio == 1.0 ? cash : math.max(100.0, raw);
                        final rounded = target.floorToDouble();
                        final enabled = !_isSpinning && cash >= 100.0 && rounded >= 100.0;
                        final active = enabled && (_betAmount - rounded).abs() < 1.0;
                        return ActionChip(
                          label: Text(pct.label),
                          visualDensity: VisualDensity.compact,
                          backgroundColor: active
                              ? cs.primaryContainer
                              : cs.surfaceContainerHigh,
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: enabled
                                ? (active ? cs.onPrimaryContainer : cs.onSurface)
                                : cs.onSurfaceVariant.withValues(alpha: 0.45),
                          ),
                          onPressed: enabled
                              ? () => setState(() => _betAmount = rounded)
                              : null,
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 1. Borsa Slot Terminali
            Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.surfaceCard(
                context,
                radius: 18,
                borderColor: slotWon
                    ? app.positive.withValues(alpha: 0.6)
                    : cs.outlineVariant,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded,
                          size: 16, color: app.warning),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'BORSA SLOT TERMİNALİ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: app.warning.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Maks. 50x',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: app.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 3 Makara Ekranı
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _isSpinning
                            ? cs.primary.withValues(alpha: 0.55)
                            : cs.outlineVariant,
                      ),
                    ),
                    child: Row(
                      children: [
                        for (int i = 0; i < _displayedReels.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _buildReelTile(
                              context,
                              _displayedReels[i],
                              app.adaptiveAccent(
                                  _displayedReels[i].color, brightness),
                              highlight: slotWon,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Ödül Tablosu Özeti
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    alignment: WrapAlignment.center,
                    children: [
                      _payoutTag(context, '3x Elmas: 50x', app.info),
                      _payoutTag(context, '3x 777: 25x', app.warning),
                      _payoutTag(context, '3x Kasa: 10x', app.positive),
                      _payoutTag(context, '2 Eşleşme: 2x', cs.onSurfaceVariant),
                    ],
                  ),

                  if (_lastSpin != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: (_lastSpin!.netProfit > 0
                                ? app.positive
                                : app.negative)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _lastSpin!.netProfit > 0
                                ? Icons.celebration_rounded
                                : Icons.trending_down_rounded,
                            size: 16,
                            color: _lastSpin!.netProfit > 0
                                ? app.positive
                                : app.negative,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _lastSpin!.message,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: _lastSpin!.netProfit > 0
                                    ? app.positive
                                    : app.negative,
                              ),
                            ),
                          ),
                          if (_lastSpin!.netProfit != 0)
                            Text(
                              '${_lastSpin!.netProfit > 0 ? '+' : '-'}${Formatters.formatShort(_lastSpin!.netProfit.abs())}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _lastSpin!.netProfit > 0
                                    ? app.positive
                                    : app.negative,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: canBet ? () => _startSlotSpin(manager) : null,
                      icon: Icon(
                        _isSpinning
                            ? Icons.sync_rounded
                            : Icons.play_arrow_rounded,
                        size: 20,
                      ),
                      label: Text(
                        _isSpinning
                            ? 'Makaralar Dönüyor...'
                            : 'Çevir (${Formatters.formatShort(_betAmount)})',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 2. Boğa / Ayı Kaldıraç Düellosu
            Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.surfaceCard(context, radius: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bolt_rounded, size: 17, color: cs.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'BOĞA / AYI KALDIRAÇ DÜELLOSU',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      if (_winStreak > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: app.warning.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$_winStreak Seri',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: app.warning,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Risk Çarpan Seçici
                  Row(
                    children: PredictionRisk.values.map((risk) {
                      final selected = _selectedRisk == risk;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              right: risk != PredictionRisk.highRisk5x ? 6 : 0),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: _isSpinning
                                ? null
                                : () => setState(() => _selectedRisk = risk),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 7, horizontal: 6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? cs.primaryContainer
                                    : cs.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected
                                      ? cs.primary
                                      : cs.outlineVariant,
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${risk.title} (%${risk.winChancePercent.round()})',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? cs.onPrimaryContainer
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  if (_lastFlip != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: (_lastFlip!.won ? app.positive : app.negative)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _lastFlip!.winningSide == MarketBetSide.bull
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            size: 17,
                            color:
                                _lastFlip!.won ? app.positive : app.negative,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _lastFlip!.won
                                  ? 'İSABETLİ! ${Formatters.formatShort(_lastFlip!.netProfit)} kâr'
                                  : 'TERS YÖN! Gelen: ${_lastFlip!.winningSide.label}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _lastFlip!.won
                                    ? app.positive
                                    : app.negative,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: canBet
                              ? () =>
                                  _playPrediction(manager, MarketBetSide.bull)
                              : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: app.positive,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.asset(
                                    SlotSymbol.trendUp.imageAsset,
                                    width: 22,
                                    height: 22,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.trending_up_rounded,
                                      size: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'Boğa ($multLabel)',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: canBet
                              ? () =>
                                  _playPrediction(manager, MarketBetSide.bear)
                              : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: app.negative,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.asset(
                                    SlotSymbol.crash.imageAsset,
                                    width: 22,
                                    height: 22,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.trending_down_rounded,
                                      size: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'Ayı ($multLabel)',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildReelTile(
    BuildContext context,
    SlotSymbol symbol,
    Color symColor, {
    required bool highlight,
  }) {
    final cs = context.colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: highlight
            ? symColor.withValues(alpha: 0.18)
            : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight ? symColor : symColor.withValues(alpha: 0.38),
          width: highlight ? 1.6 : 1.0,
        ),
        boxShadow: highlight
            ? [
                BoxShadow(
                  color: symColor.withValues(alpha: 0.22),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 80),
            child: ClipRRect(
              key: ValueKey(symbol.name),
              borderRadius: BorderRadius.circular(10),
              child: AspectRatio(
                aspectRatio: 1.0,
                child: Image.asset(
                  symbol.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: symColor.withValues(alpha: 0.14),
                    child: Icon(symbol.icon, size: 28, color: symColor),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            symbol.shortName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
          ),
          Text(
            symbol.multiplierTag,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: symColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _payoutTag(BuildContext context, String label, Color color) {
    final cs = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

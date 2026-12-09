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

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final canBet = manager.playerCash >= _betAmount;
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
          children: [
            Text(
              'Risk Odası (Borsa Slot & Yazı-Tura)',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [1000.0, 10000.0, 100000.0, 1000000.0].map((amt) {
                final active = _betAmount == amt;
                return ChoiceChip(
                  label: Text(Formatters.formatShort(amt)),
                  selected: active,
                  onSelected: (_) => setState(() => _betAmount = amt),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.surfaceCard(context, radius: 16),
              child: Column(
                children: [
                  Text(
                    'Borsa Slot Makinesi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: (_lastSpin?.symbols ??
                            [
                              SlotSymbol.diamond,
                              SlotSymbol.seven,
                              SlotSymbol.moneyBag
                            ])
                        .map((s) {
                      final symColor =
                          app.adaptiveAccent(s.color, brightness);
                      return Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: symColor.withValues(alpha: 0.45)),
                        ),
                        child: Text(s.label,
                            style: const TextStyle(fontSize: 28)),
                      );
                    }).toList(),
                  ),
                  if (_lastSpin != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _lastSpin!.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _lastSpin!.netProfit >= 0
                            ? app.positive
                            : app.negative,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: canBet
                          ? () {
                              final res = manager.playSlotSpin(_betAmount);
                              setState(() => _lastSpin = res);
                            }
                          : null,
                      child:
                          Text('Çevir (${Formatters.formatShort(_betAmount)})'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.surfaceCard(context, radius: 16),
              child: Column(
                children: [
                  Text(
                    'Boğa / Ayı 2x Tahmin',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  if (_lastFlip != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _lastFlip!.won
                          ? 'KAZANDIN! +${Formatters.formatShort(_lastFlip!.netProfit)}'
                          : 'KAYBETTİN! Gelen: ${_lastFlip!.winningSide.label}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            _lastFlip!.won ? app.positive : app.negative,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: canBet
                              ? () {
                                  final res = manager.playMarketCoinFlip(
                                      _betAmount, MarketBetSide.bull);
                                  setState(() => _lastFlip = res);
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: app.positive,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Boğa (2x)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: canBet
                              ? () {
                                  final res = manager.playMarketCoinFlip(
                                      _betAmount, MarketBetSide.bear);
                                  setState(() => _lastFlip = res);
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: app.negative,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Ayı (2x)'),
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
}

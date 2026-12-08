import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/casino_engine.dart';
import '../engines/economy_manager.dart';
import '../models/daily_streak_models.dart';
import '../utils/formatters.dart';

class LuxuryCatalogModal extends StatelessWidget {
  const LuxuryCatalogModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final lux = manager.luxuryState;
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0B1120),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
            children: [
              Row(
                children: [
                  const Icon(Icons.diamond_rounded,
                      color: Colors.amberAccent, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lüks Patron Koleksiyonu',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Prestij: ${lux.totalPrestigeScore} Puan • ${lux.purchasedCount}/${lux.assets.length} Varlık',
                          style: const TextStyle(
                              fontSize: 11.5, color: Colors.amberAccent),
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
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: item.isPurchased
                        ? Colors.amber.withOpacity(0.12)
                        : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: item.isPurchased
                          ? Colors.amberAccent
                          : item.category.badgeColor.withOpacity(0.35),
                    ),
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
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  item.subtitle,
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.white60),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '+${item.prestigeScore} Prestij',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.amberAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.details,
                        style: const TextStyle(
                            fontSize: 11.5, color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            Formatters.formatShort(item.price),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          if (item.isPurchased)
                            const Text(
                              'Sahipsiniz ✓',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.greenAccent),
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
          ),
        );
      },
    );
  }
}

class ForbesLeaderboardModal extends StatelessWidget {
  const ForbesLeaderboardModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final list = manager.luxuryState
            .generateForbesLeaderboard(manager.totalNetWorth);
        final myRank =
            manager.luxuryState.calculateForbesRank(manager.totalNetWorth);

        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0B1120),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
            children: [
              Row(
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: Colors.amberAccent, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Forbes Milyarderler Sıralaması',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Güncel Sıranız: #$myRank',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.amberAccent),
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
                  decoration: BoxDecoration(
                    color: item.isPlayer
                        ? Colors.amber.withOpacity(0.18)
                        : Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: item.isPlayer
                          ? Colors.amberAccent
                          : Colors.white.withOpacity(0.08),
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text(
                          '#${item.rank}',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: item.rank <= 3
                                ? Colors.amberAccent
                                : Colors.white70,
                          ),
                        ),
                      ),
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: item.isPlayer
                            ? Colors.amber
                            : Colors.white.withOpacity(0.1),
                        child: Text(
                          item.initials,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: item.isPlayer ? Colors.black : Colors.white,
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
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              item.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        Formatters.formatShort(item.netWorth),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.greenAccent,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class AchievementsModal extends StatelessWidget {
  const AchievementsModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final mgr = manager.achievementManager;
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0B1120),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
            children: [
              const Text(
                'Başarımlar & Özel Kart Kaplamaları',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'KART KAPLAMALARI',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54),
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
                      color: active ? Colors.white : Colors.white24,
                      width: active ? 1.8 : 1.0,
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
                                  color: Colors.white),
                            ),
                            Text(
                              skin.isUnlocked
                                  ? skin.subtitle
                                  : 'Kilitli: ${skin.unlockRequirementText}',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      if (skin.isUnlocked)
                        TextButton(
                          onPressed: () =>
                              manager.selectCardSkin(active ? null : skin.id),
                          child: Text(active ? 'Varsayılana Dön' : 'Kullan'),
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 14),
              const Text(
                'KARİYER BAŞARIMLARI',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54),
              ),
              const SizedBox(height: 8),
              ...mgr.achievements.map((ach) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ach.isCompleted
                        ? Colors.green.withOpacity(0.14)
                        : Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          ach.isCompleted ? Colors.greenAccent : Colors.white12,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(ach.icon,
                              color: ach.isCompleted
                                  ? Colors.greenAccent
                                  : Colors.white54),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ach.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                          if (ach.isCompleted)
                            const Icon(Icons.check_circle_rounded,
                                color: Colors.greenAccent, size: 18),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ach.descriptionText,
                        style: const TextStyle(
                            fontSize: 11.5, color: Colors.white60),
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: ach.progressPercent,
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation(ach.isCompleted
                            ? Colors.greenAccent
                            : Colors.purpleAccent),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ödül: ${ach.rewardDescription}',
                        style: const TextStyle(
                            fontSize: 10.5, color: Colors.amberAccent),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class DailyStreakModal extends StatelessWidget {
  const DailyStreakModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final streak = manager.streakState;
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0B1120),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '7 Günlük Borsa Açılış Ödülü',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: DailyStreakState.rewards.map((r) {
                  final isCurrent = r.day == streak.currentStreakCount;
                  return Container(
                    width: 96,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? Colors.amber.withOpacity(0.22)
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCurrent ? Colors.amberAccent : Colors.white12,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text('Gün ${r.day}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.formatShort(r.cashBonus),
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.greenAccent),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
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
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.white,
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
    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final canBet = manager.playerCash >= _betAmount;
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0B1120),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
            children: [
              const Text(
                'Risk Odası (Borsa Slot & Yazı-Tura)',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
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
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('Borsa Slot Makinesi',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: (_lastSpin?.symbols ??
                              [
                                SlotSymbol.diamond,
                                SlotSymbol.seven,
                                SlotSymbol.moneyBag
                              ])
                          .map((s) => Container(
                                width: 64,
                                height: 64,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.black38,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: s.color.withOpacity(0.5)),
                                ),
                                child: Text(s.label,
                                    style: const TextStyle(fontSize: 28)),
                              ))
                          .toList(),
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
                              ? Colors.greenAccent
                              : Colors.redAccent,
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
                        child: Text('Çevir (${Formatters.formatShort(_betAmount)})'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('Boğa / Ayı 2x Tahmin',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white)),
                    if (_lastFlip != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _lastFlip!.won
                            ? 'KAZANDIN! +${Formatters.formatShort(_lastFlip!.netProfit)}'
                            : 'KAYBETTİN! Gelen: ${_lastFlip!.winningSide.label}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _lastFlip!.won
                              ? Colors.greenAccent
                              : Colors.redAccent,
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
                                backgroundColor: Colors.green),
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
                                backgroundColor: Colors.red),
                            child: const Text('Ayı (2x)'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

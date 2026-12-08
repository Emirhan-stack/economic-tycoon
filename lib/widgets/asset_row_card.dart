import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engines/economy_engine.dart';
import '../models/asset_type.dart';
import '../utils/formatters.dart';
import 'advanced_chart.dart';
import 'mini_chart.dart';

class AssetRowCard extends StatelessWidget {
  final AssetType asset;
  final AssetState state;
  final double ownedAmount;
  final double playerCash;
  final double multiplier;
  final double costBasis;
  final ({double profitAmount, double profitPercentage})? unrealizedPL;
  final bool isExpanded;
  final VoidCallback onToggle;
  final ValueChanged<double> onBuy;
  final ValueChanged<double> onSell;
  final VoidCallback onBuyMax;
  final VoidCallback onSellAll;

  const AssetRowCard({
    super.key,
    required this.asset,
    required this.state,
    required this.ownedAmount,
    required this.playerCash,
    required this.multiplier,
    required this.costBasis,
    required this.unrealizedPL,
    required this.isExpanded,
    required this.onToggle,
    required this.onBuy,
    required this.onSell,
    required this.onBuyMax,
    required this.onSellAll,
  });

  Color get _directionColor {
    switch (state.direction) {
      case PriceDirection.rising:
        return const Color(0xFF22C55E);
      case PriceDirection.falling:
        return const Color(0xFFEF4444);
      case PriceDirection.stable:
        return Colors.grey;
    }
  }

  IconData get _directionIcon {
    switch (state.direction) {
      case PriceDirection.rising:
        return Icons.north_east_rounded;
      case PriceDirection.falling:
        return Icons.south_east_rounded;
      case PriceDirection.stable:
        return Icons.remove_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final buyCost = asset.buyPrice(state.currentPrice) * multiplier;
    final canBuyMult = playerCash >= buyCost;
    final canBuyAny = playerCash >= asset.buyPrice(state.currentPrice);
    final canSellMult = ownedAmount >= multiplier;
    final canSellAny = ownedAmount > 0.0001;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1629).withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isExpanded
              ? _directionColor.withOpacity(0.45)
              : Colors.white.withOpacity(0.12),
          width: isExpanded ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isExpanded
                ? _directionColor.withOpacity(0.12)
                : Colors.black.withOpacity(0.25),
            blurRadius: isExpanded ? 14 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onToggle();
            },
            borderRadius: BorderRadius.circular(14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _directionColor.withOpacity(0.14),
                  ),
                  child: Icon(asset.icon, size: 20, color: _directionColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        asset.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (ownedAmount > 0.0001) ...[
                        Text(
                          costBasis > 0
                              ? 'Sahip: ${Formatters.formatQuantity(ownedAmount)} • Ort: ${Formatters.formatPrice(costBasis)}'
                              : 'Sahip: ${Formatters.formatQuantity(ownedAmount)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white60,
                          ),
                        ),
                        if (unrealizedPL != null)
                          Text(
                            '${unrealizedPL!.profitPercentage >= 0 ? '+' : ''}${unrealizedPL!.profitPercentage.toStringAsFixed(1)}% (${unrealizedPL!.profitAmount >= 0 ? '+' : ''}${Formatters.formatPrice(unrealizedPL!.profitAmount)})',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: unrealizedPL!.profitAmount >= 0
                                  ? const Color(0xFF22C55E)
                                  : const Color(0xFFEF4444),
                            ),
                          ),
                      ] else
                        const Text(
                          'Sahip: 0',
                          style: TextStyle(fontSize: 11, color: Colors.white54),
                        ),
                    ],
                  ),
                ),
                if (!isExpanded && state.priceHistory.length > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: SizedBox(
                      width: 50,
                      height: 26,
                      child: MiniChartView(
                        dataPoints: state.priceHistory,
                        isPositive: state.changePercentage >= 0,
                      ),
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.formatPrice(state.currentPrice),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _directionColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_directionIcon,
                              size: 10, color: _directionColor),
                          const SizedBox(width: 2),
                          Text(
                            '${state.changePercentage >= 0 ? '+' : ''}${state.changePercentage.toStringAsFixed(2)}%',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _directionColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 6),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 12),
            Divider(color: Colors.white.withOpacity(0.12), height: 1),
            const SizedBox(height: 12),
            if (ownedAmount > 0.0001 && unrealizedPL != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ORTALAMA MALİYET',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white54,
                          ),
                        ),
                        Text(
                          Formatters.formatPrice(costBasis),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'GERÇEKLEŞMEMİŞ KÂR / ZARAR',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white54,
                          ),
                        ),
                        Text(
                          '${unrealizedPL!.profitAmount >= 0 ? '+' : ''}${Formatters.formatPrice(unrealizedPL!.profitAmount)} (${unrealizedPL!.profitPercentage >= 0 ? '+' : ''}${unrealizedPL!.profitPercentage.toStringAsFixed(2)}%)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: unrealizedPL!.profitAmount >= 0
                                ? const Color(0xFF22C55E)
                                : const Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            AdvancedChartView(
              dataPoints: state.priceHistory,
              isPositive: state.changePercentage >= 0,
              assetName: asset.displayName,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _TradeButton(
                    label: 'SAT (${multiplier.toInt()})',
                    enabled: canSellMult,
                    gradient: canSellMult
                        ? [
                            Colors.red.withOpacity(0.18),
                            Colors.red.withOpacity(0.18),
                          ]
                        : [
                            Colors.white.withOpacity(0.06),
                            Colors.white.withOpacity(0.06),
                          ],
                    textColor: canSellMult ? Colors.redAccent : Colors.white30,
                    onTap: () => onSell(multiplier),
                  ),
                ),
                const SizedBox(width: 8),
                _TradeButton(
                  label: 'Hepsi',
                  enabled: canSellAny,
                  horizontalPadding: 12,
                  gradient: canSellAny
                      ? [
                          Colors.red.withOpacity(0.12),
                          Colors.red.withOpacity(0.12),
                        ]
                      : [
                          Colors.white.withOpacity(0.05),
                          Colors.white.withOpacity(0.05),
                        ],
                  textColor: canSellAny ? Colors.redAccent : Colors.white30,
                  onTap: onSellAll,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TradeButton(
                    label: 'AL (${multiplier.toInt()})',
                    enabled: canBuyMult,
                    gradient: canBuyMult
                        ? const [Color(0xFF22C55E), Color(0xFF14B8A6)]
                        : [
                            Colors.white.withOpacity(0.08),
                            Colors.white.withOpacity(0.08),
                          ],
                    textColor: canBuyMult ? Colors.white : Colors.white30,
                    onTap: () => onBuy(multiplier),
                  ),
                ),
                const SizedBox(width: 8),
                _TradeButton(
                  label: 'Max',
                  enabled: canBuyAny,
                  horizontalPadding: 12,
                  gradient: canBuyAny
                      ? [
                          Colors.green.withOpacity(0.20),
                          Colors.green.withOpacity(0.20),
                        ]
                      : [
                          Colors.white.withOpacity(0.05),
                          Colors.white.withOpacity(0.05),
                        ],
                  textColor: canBuyAny ? Colors.greenAccent : Colors.white30,
                  onTap: onBuyMax,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TradeButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final List<Color> gradient;
  final Color textColor;
  final VoidCallback onTap;
  final double horizontalPadding;

  const _TradeButton({
    required this.label,
    required this.enabled,
    required this.gradient,
    required this.textColor,
    required this.onTap,
    this.horizontalPadding = 8,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

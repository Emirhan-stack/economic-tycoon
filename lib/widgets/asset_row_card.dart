import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engines/economy_engine.dart';
import '../models/asset_type.dart';
import '../theme/app_theme.dart';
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
  final VoidCallback? onLimitOrder;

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
    this.onLimitOrder,
  });

  Color _directionColor(BuildContext context) {
    final app = context.appColors;
    switch (state.direction) {
      case PriceDirection.rising:
        return app.positive;
      case PriceDirection.falling:
        return app.negative;
      case PriceDirection.stable:
        return context.colorScheme.onSurfaceVariant;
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
    final cs = context.colorScheme;
    final app = context.appColors;
    final dirColor = _directionColor(context);

    final buyCost = asset.buyPrice(state.currentPrice) * multiplier;
    final canBuyMult = playerCash >= buyCost;
    final canBuyAny = playerCash >= asset.buyPrice(state.currentPrice);
    final canSellMult = ownedAmount >= multiplier;
    final canSellAny = ownedAmount > 0.0001;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.surfaceCard(
        context,
        radius: 16,
        borderColor:
            isExpanded ? dirColor.withValues(alpha: 0.55) : cs.outlineVariant,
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
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dirColor.withValues(alpha: 0.12),
                  ),
                  child: Icon(asset.icon, size: 18, color: dirColor),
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
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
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
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        if (unrealizedPL != null)
                          Text(
                            '${unrealizedPL!.profitPercentage >= 0 ? '+' : ''}${unrealizedPL!.profitPercentage.toStringAsFixed(1)}% (${unrealizedPL!.profitAmount >= 0 ? '+' : ''}${Formatters.formatPrice(unrealizedPL!.profitAmount)})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: unrealizedPL!.profitAmount >= 0
                                  ? app.positive
                                  : app.negative,
                            ),
                          ),
                      ] else
                        Text(
                          'Sahip: 0',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (!isExpanded && state.priceHistory.length > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: SizedBox(
                      width: 46,
                      height: 26,
                      child: MiniChartView(
                        dataPoints: state.priceHistory,
                        isPositive: state.changePercentage >= 0,
                      ),
                    ),
                  ),
                Flexible(
                  flex: 0,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 115),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            Formatters.formatPrice(state.currentPrice),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: dirColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(_directionIcon, size: 10, color: dirColor),
                                const SizedBox(width: 2),
                                Text(
                                  '${state.changePercentage >= 0 ? '+' : ''}${state.changePercentage.toStringAsFixed(2)}%',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: dirColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 12),
            Divider(color: cs.outlineVariant, height: 1),
            const SizedBox(height: 12),
            if (ownedAmount > 0.0001 && unrealizedPL != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ORTALAMA MALİYET',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              Formatters.formatPrice(costBasis),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'GERÇEKLEŞMEMİŞ KÂR / ZARAR',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${unrealizedPL!.profitAmount >= 0 ? '+' : ''}${Formatters.formatPrice(unrealizedPL!.profitAmount)} (${unrealizedPL!.profitPercentage >= 0 ? '+' : ''}${unrealizedPL!.profitPercentage.toStringAsFixed(2)}%)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: unrealizedPL!.profitAmount >= 0
                                    ? app.positive
                                    : app.negative,
                              ),
                            ),
                          ),
                        ],
                      ),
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
                  flex: 3,
                  child: _TradeButton(
                    label: 'SAT (${multiplier.toInt()})',
                    enabled: canSellMult,
                    backgroundColor: canSellMult
                        ? app.negative.withValues(alpha: 0.14)
                        : cs.surfaceContainerHigh,
                    textColor: canSellMult
                        ? app.negative
                        : cs.onSurfaceVariant.withValues(alpha: 0.45),
                    onTap: () => onSell(multiplier),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 2,
                  child: _TradeButton(
                    label: 'Hepsi',
                    enabled: canSellAny,
                    backgroundColor: canSellAny
                        ? app.negative.withValues(alpha: 0.10)
                        : cs.surfaceContainerHigh,
                    textColor: canSellAny
                        ? app.negative
                        : cs.onSurfaceVariant.withValues(alpha: 0.45),
                    onTap: onSellAll,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 3,
                  child: _TradeButton(
                    label: 'AL (${multiplier.toInt()})',
                    enabled: canBuyMult,
                    backgroundColor: canBuyMult
                        ? cs.primary
                        : cs.surfaceContainerHigh,
                    textColor: canBuyMult
                        ? cs.onPrimary
                        : cs.onSurfaceVariant.withValues(alpha: 0.45),
                    onTap: () => onBuy(multiplier),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 2,
                  child: _TradeButton(
                    label: 'Max',
                    enabled: canBuyAny,
                    backgroundColor: canBuyAny
                        ? app.positive.withValues(alpha: 0.14)
                        : cs.surfaceContainerHigh,
                    textColor: canBuyAny
                        ? app.positive
                        : cs.onSurfaceVariant.withValues(alpha: 0.45),
                    onTap: onBuyMax,
                  ),
                ),
              ],
            ),
            if (onLimitOrder != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onLimitOrder,
                  icon: const Icon(Icons.tune_rounded, size: 15),
                  label: const Text(
                    'Hedef Fiyat / Limit Emir Oluştur',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _TradeButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback onTap;

  const _TradeButton({
    required this.label,
    required this.enabled,
    required this.backgroundColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

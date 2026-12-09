import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engines/economy_manager.dart';
import '../models/achievement_models.dart';
import '../models/wealth_level.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class ModernFintechCard extends StatefulWidget {
  final double netWorth;
  final double cash;
  final ValueNotifier<double>? cashNotifier;
  final ValueNotifier<double>? netWorthNotifier;
  final double portfolioValue;
  final WealthLevel level;
  final CardTransactionBadge? transactionBadge;
  final CustomCardSkin? customSkin;
  final bool isCompact;
  final VoidCallback? onTap;

  const ModernFintechCard({
    super.key,
    required this.netWorth,
    required this.cash,
    this.cashNotifier,
    this.netWorthNotifier,
    required this.portfolioValue,
    required this.level,
    this.transactionBadge,
    this.customSkin,
    this.isCompact = false,
    this.onTap,
  });

  @override
  State<ModernFintechCard> createState() => _ModernFintechCardState();
}

class _ModernFintechCardState extends State<ModernFintechCard> {
  Offset _dragOffset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final app = context.appColors;
    final accent =
        widget.customSkin?.accentColor ?? widget.level.themeAccentColor;
    final gradientColors =
        widget.customSkin?.gradientColors ?? widget.level.cardGradientColors;
    final badge = widget.transactionBadge;

    final borderColor = badge != null
        ? (badge.isBuy
            ? const Color(0xFFEF4444).withValues(alpha: 0.75)
            : const Color(0xFF22C55E).withValues(alpha: 0.75))
        : Colors.white.withValues(alpha: 0.18);

    final tiltX = (-_dragOffset.dy / 220).clamp(-0.14, 0.14);
    final tiltY = (_dragOffset.dx / 220).clamp(-0.14, 0.14);
    final radius = widget.isCompact ? 18.0 : 22.0;

    return RepaintBoundary(
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _dragOffset += details.delta;
          });
        },
        onPanEnd: (_) => setState(() => _dragOffset = Offset.zero),
        onPanCancel: () => setState(() => _dragOffset = Offset.zero),
        onTap: () {
          HapticFeedback.mediumImpact();
          widget.onTap?.call();
        },
        child: Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(tiltX)
            ..rotateY(tiltY),
          alignment: Alignment.center,
          child: Container(
            constraints: BoxConstraints(
              minHeight: widget.isCompact ? 164 : 204,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: borderColor,
                width: badge != null ? 1.5 : 1.0,
              ),
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: app.cardShadow,
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius - 1),
              child: Stack(
                children: [
                  // Subtle tonal highlight in top-right corner
                  Positioned(
                    right: -45,
                    top: -45,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            accent.withValues(alpha: 0.18),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Card content (flexible height, never overflows)
                  Padding(
                    padding: EdgeInsets.all(widget.isCompact ? 14 : 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildEmvChip(),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.wifi_rounded,
                              size: 16,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: badge != null
                                      ? _buildTransactionBadge(badge)
                                      : _buildLevelBadge(accent),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: widget.isCompact ? 14 : 20),

                        // Cash & Net Worth
                        ValueListenableBuilder<double>(
                          valueListenable:
                              widget.cashNotifier ?? ValueNotifier(widget.cash),
                          builder: (_, liveCash, __) {
                            final liveWorth = widget.netWorthNotifier?.value ??
                                widget.netWorth;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'KULLANILABİLİR BAKİYE',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize:
                                              widget.isCompact ? 8.5 : 9.5,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.0,
                                          color: Colors.white
                                              .withValues(alpha: 0.75),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      child: Text(
                                        '•',
                                        style: TextStyle(
                                          fontSize: 9,
                                          color: Colors.white
                                              .withValues(alpha: 0.4),
                                        ),
                                      ),
                                    ),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'Servet: ${Formatters.formatShort(liveWorth)}',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white
                                                .withValues(alpha: 0.88),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: double.infinity,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      Formatters.formatCurrency(liveCash),
                                      style: TextStyle(
                                        fontSize: widget.isCompact ? 24 : 30,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: widget.isCompact ? 14 : 18),

                        // Progress & Cash/Portfolio Summary
                        ValueListenableBuilder<double>(
                          valueListenable: widget.netWorthNotifier ??
                              ValueNotifier(widget.netWorth),
                          builder: (_, liveWorth, __) {
                            final liveCash =
                                widget.cashNotifier?.value ?? widget.cash;
                            return Column(
                              children: [
                                _buildProgressBar(accent, liveWorth),
                                SizedBox(height: widget.isCompact ? 6 : 8),
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.payments_rounded,
                                                size: 11,
                                                color: Color(0xFF4ADE80)),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Nakit: ${Formatters.formatShort(liveCash)}',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white
                                                    .withValues(alpha: 0.9),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      flex: 3,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.center,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                                Icons.trending_up_rounded,
                                                size: 11,
                                                color: Color(0xFF38BDF8)),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Portföy: ${Formatters.formatShort(widget.portfolioValue)}',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white
                                                    .withValues(alpha: 0.9),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      flex: 2,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          '•••• 2026',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white
                                                .withValues(alpha: 0.65),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmvChip() {
    return Container(
      width: 32,
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        gradient: const LinearGradient(
          colors: [Color(0xFFF2CC66), Color(0xFFBF9933)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.3),
          width: 0.7,
        ),
      ),
      child: Icon(
        Icons.memory_rounded,
        size: 14,
        color: Colors.black.withValues(alpha: 0.55),
      ),
    );
  }

  Widget _buildTransactionBadge(CardTransactionBadge badge) {
    final bg = badge.isBuy
        ? const Color(0xFFDC2626).withValues(alpha: 0.9)
        : const Color(0xFF16A34A).withValues(alpha: 0.9);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.75),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badge.isBuy
                ? Icons.arrow_circle_down_rounded
                : Icons.arrow_circle_up_rounded,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            '${badge.title}: ${badge.isBuy ? '-' : '+'}${Formatters.formatBadgeAmount(badge.amount.abs())}',
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelBadge(Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.65), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.customSkin?.badgeIcon ?? widget.level.badgeIcon,
              size: 11, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            widget.customSkin != null
                ? widget.customSkin!.name.toUpperCase()
                : 'SV. ${widget.level.level} • ${widget.level.title.toUpperCase()}',
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(Color accent, double netWorth) {
    final prog = widget.level.progress(netWorth);
    final pct = (prog * 100).round();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Sonraki Hedef: ${Formatters.formatShort(widget.level.nextThreshold)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '%$pct',
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, constraints) {
            final barWidth = math.max(6.0, constraints.maxWidth * prog);
            return Stack(
              children: [
                Container(
                  height: 5,
                  width: constraints.maxWidth,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 5,
                  width: barWidth,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [accent, Colors.white],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

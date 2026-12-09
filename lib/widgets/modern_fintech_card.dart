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
    final compact = widget.isCompact;

    final borderColor = badge != null
        ? (badge.isBuy
            ? const Color(0xFFEF4444).withValues(alpha: 0.75)
            : const Color(0xFF22C55E).withValues(alpha: 0.75))
        : Colors.white.withValues(alpha: 0.14);

    if (compact) {
      return _buildSlimCompactCard(
        app: app,
        accent: accent,
        gradientColors: gradientColors,
        badge: badge,
        borderColor: borderColor,
      );
    }

    final tiltX = (-_dragOffset.dy / 260).clamp(-0.08, 0.08);
    final tiltY = (_dragOffset.dx / 260).clamp(-0.08, 0.08);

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
            constraints: const BoxConstraints(minHeight: 128),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: borderColor,
                width: badge != null ? 1.4 : 0.9,
              ),
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: app.cardShadow,
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                children: [
                  Positioned(
                    right: -36,
                    top: -36,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            accent.withValues(alpha: 0.16),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 11,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildEmvChip(false),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.wifi_rounded,
                              size: 13.5,
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: badge != null
                                      ? _buildTransactionBadge(badge)
                                      : _buildLevelBadge(accent, false),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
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
                                    Text(
                                      'BAKİYE',
                                      style: TextStyle(
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.9,
                                        color: Colors.white
                                            .withValues(alpha: 0.72),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5),
                                      child: Text(
                                        '•',
                                        style: TextStyle(
                                          fontSize: 8.5,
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
                                const SizedBox(height: 2),
                                SizedBox(
                                  width: double.infinity,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      Formatters.formatCurrency(liveCash),
                                      style: const TextStyle(
                                        fontSize: 23,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 9),
                        ValueListenableBuilder<double>(
                          valueListenable: widget.netWorthNotifier ??
                              ValueNotifier(widget.netWorth),
                          builder: (_, liveWorth, __) {
                            final liveCash =
                                widget.cashNotifier?.value ?? widget.cash;
                            return Column(
                              children: [
                                _buildProgressBar(accent, liveWorth, false),
                                const SizedBox(height: 5),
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
                                                size: 10.5,
                                                color: Color(0xFF4ADE80)),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Nakit: ${Formatters.formatShort(liveCash)}',
                                              style: TextStyle(
                                                fontSize: 9.5,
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
                                                size: 10.5,
                                                color: Color(0xFF38BDF8)),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Portföy: ${Formatters.formatShort(widget.portfolioValue)}',
                                              style: TextStyle(
                                                fontSize: 9.5,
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
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white
                                                .withValues(alpha: 0.6),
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

  /// Slim rectangular wallet strip for secondary tabs (Piyasa, Galeri, İşletme, Profil).
  Widget _buildSlimCompactCard({
    required AppSemanticColors app,
    required Color accent,
    required List<Color> gradientColors,
    required CardTransactionBadge? badge,
    required Color borderColor,
  }) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onTap?.call();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderColor,
              width: badge != null ? 1.3 : 0.9,
            ),
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: app.cardShadow,
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ValueListenableBuilder<double>(
            valueListenable: widget.cashNotifier ?? ValueNotifier(widget.cash),
            builder: (_, liveCash, __) {
              final liveWorth =
                  widget.netWorthNotifier?.value ?? widget.netWorth;
              final prog = widget.level.progress(liveWorth);
              final pct = (prog * 100).round();

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _buildEmvChip(true),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Text(
                                    Formatters.formatCurrency(liveCash),
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '• Servet ${Formatters.formatShort(liveWorth)}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          Colors.white.withValues(alpha: 0.78),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 1),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Portföy: ${Formatters.formatShort(widget.portfolioValue)} • Hedef: ${Formatters.formatShort(widget.level.nextThreshold)} (%$pct)',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 0,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: badge != null
                              ? _buildTransactionBadge(badge)
                              : _buildLevelBadge(accent, true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: prog,
                      minHeight: 3,
                      backgroundColor: Colors.black.withValues(alpha: 0.3),
                      valueColor: AlwaysStoppedAnimation(accent),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmvChip(bool compact) {
    return Container(
      width: compact ? 22 : 28,
      height: compact ? 16 : 21,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        gradient: const LinearGradient(
          colors: [Color(0xFFF2CC66), Color(0xFFBF9933)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.25),
          width: 0.6,
        ),
      ),
      child: Icon(
        Icons.memory_rounded,
        size: compact ? 10 : 13,
        color: Colors.black.withValues(alpha: 0.55),
      ),
    );
  }

  Widget _buildTransactionBadge(CardTransactionBadge badge) {
    final bg = badge.isBuy
        ? const Color(0xFFDC2626).withValues(alpha: 0.9)
        : const Color(0xFF16A34A).withValues(alpha: 0.9);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.7),
          width: 0.9,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badge.isBuy
                ? Icons.arrow_circle_down_rounded
                : Icons.arrow_circle_up_rounded,
            size: 11,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            '${badge.title}: ${badge.isBuy ? '-' : '+'}${Formatters.formatBadgeAmount(badge.amount.abs())}',
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelBadge(Color accent, bool compact) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.55), width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.customSkin?.badgeIcon ?? widget.level.badgeIcon,
              size: 10.5, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            compact
                ? (widget.customSkin?.name ?? 'Sv. ${widget.level.level}')
                : (widget.customSkin != null
                    ? widget.customSkin!.name.toUpperCase()
                    : 'SV. ${widget.level.level} • ${widget.level.title.toUpperCase()}'),
            style: TextStyle(
              fontSize: compact ? 9 : 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(Color accent, double netWorth, bool compact) {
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
                  fontSize: compact ? 8.5 : 9,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '%$pct',
              style: TextStyle(
                fontSize: compact ? 8.5 : 9,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3.5),
        LayoutBuilder(
          builder: (context, constraints) {
            final barWidth = math.max(6.0, constraints.maxWidth * prog);
            return Stack(
              children: [
                Container(
                  height: compact ? 3.5 : 4,
                  width: constraints.maxWidth,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: compact ? 3.5 : 4,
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

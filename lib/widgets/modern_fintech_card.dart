import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engines/economy_manager.dart';
import '../models/achievement_models.dart';
import '../models/wealth_level.dart';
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
    final accent =
        widget.customSkin?.accentColor ?? widget.level.themeAccentColor;
    final gradientColors =
        widget.customSkin?.gradientColors ?? widget.level.cardGradientColors;
    final badge = widget.transactionBadge;
    final borderColors = badge != null
        ? (badge.isBuy
            ? const [Colors.red, Colors.orange, Colors.red]
            : const [Colors.green, Colors.tealAccent, Colors.green])
        : [
            Colors.white.withOpacity(0.55),
            accent.withOpacity(0.8),
            Colors.white.withOpacity(0.2),
          ];

    final shadowColor = badge != null
        ? (badge.isBuy
            ? Colors.red.withOpacity(0.55)
            : Colors.green.withOpacity(0.55))
        : accent.withOpacity(0.35);

    final tiltX = (-_dragOffset.dy / 220).clamp(-0.18, 0.18);
    final tiltY = (_dragOffset.dx / 220).clamp(-0.18, 0.18);

    return RepaintBoundary(
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _dragOffset += details.delta;
          });
        },
        onPanEnd: (_) {
          setState(() => _dragOffset = Offset.zero);
        },
        onPanCancel: () {
          setState(() => _dragOffset = Offset.zero);
        },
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
            height: widget.isCompact ? 176 : 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.isCompact ? 18 : 24),
          gradient: LinearGradient(
            colors: borderColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: badge != null ? 24 : 18,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: EdgeInsets.all(badge != null ? 2.0 : 1.4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.isCompact ? 16.5 : 22.5),
          child: Stack(
            children: [
              // 1. Kart Tabanı Gradyanı
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              // 2. Sağ Üst Glow Dairesi
              Positioned(
                right: -50,
                top: -40,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accent.withOpacity(0.28),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Holografik Parıltı Şeridi
              Positioned.fill(
                child: Transform.translate(
                  offset: Offset(_dragOffset.dx * 0.35, 0),
                  child: Transform.rotate(
                    angle: 0.25,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.09),
                            Colors.cyan.withOpacity(0.08),
                            Colors.purple.withOpacity(0.08),
                            Colors.transparent,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 4. İçerik
              Padding(
                padding: EdgeInsets.all(widget.isCompact ? 14 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Üst Satır: EMV Çip + Rozet
                    Row(
                      children: [
                        _buildEmvChip(),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.wifi_rounded,
                          size: 16,
                          color: Colors.white.withOpacity(0.65),
                        ),
                        const Spacer(),
                        if (badge != null)
                          _buildTransactionBadge(badge)
                        else
                          _buildLevelBadge(accent),
                      ],
                    ),
                    const Spacer(),

                    // Orta Satır: Bakiye & Servet
                    ValueListenableBuilder<double>(
                      valueListenable:
                          widget.cashNotifier ?? ValueNotifier(widget.cash),
                      builder: (_, liveCash, __) {
                        final liveWorth =
                            widget.netWorthNotifier?.value ?? widget.netWorth;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'KULLANILABİLİR BAKİYE',
                                  style: TextStyle(
                                    fontSize: widget.isCompact ? 8.5 : 9.5,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.1,
                                    color: Colors.white.withValues(alpha: 0.75),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '•',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: Colors.white.withValues(alpha: 0.4),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Servet: ${Formatters.formatShort(liveWorth)}',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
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
                          ],
                        );
                      },
                    ),
                    const Spacer(),

                    // Alt Satır: Hedef İlerleme + Nakit / Portföy
                    ValueListenableBuilder<double>(
                      valueListenable: widget.netWorthNotifier ??
                          ValueNotifier(widget.netWorth),
                      builder: (_, liveWorth, __) {
                        final liveCash =
                            widget.cashNotifier?.value ?? widget.cash;
                        return Column(
                          children: [
                            _buildProgressBar(accent, liveWorth),
                            SizedBox(height: widget.isCompact ? 6 : 9),
                            Row(
                              children: [
                                const Icon(Icons.payments_rounded,
                                    size: 11, color: Colors.greenAccent),
                                const SizedBox(width: 4),
                                Text(
                                  'Nakit: ${Formatters.formatShort(liveCash)}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                                const Spacer(),
                                const Icon(Icons.trending_up_rounded,
                                    size: 11, color: Colors.cyanAccent),
                                const SizedBox(width: 4),
                                Text(
                                  'Portföy: ${Formatters.formatShort(widget.portfolioValue)}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '•••• 2026',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white.withValues(alpha: 0.6),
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
        border: Border.all(color: Colors.black.withOpacity(0.35), width: 0.7),
      ),
      child: Icon(
        Icons.memory_rounded,
        size: 14,
        color: Colors.black.withOpacity(0.55),
      ),
    );
  }

  Widget _buildTransactionBadge(CardTransactionBadge badge) {
    final bg = badge.isBuy
        ? Colors.red.withOpacity(0.88)
        : Colors.green.withOpacity(0.88);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.85), width: 1.1),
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
        color: accent.withOpacity(0.35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withOpacity(0.8), width: 1),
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
            Text(
              'Sonraki Hedef: ${Formatters.formatShort(widget.level.nextThreshold)}',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
            const Spacer(),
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
            final barWidth =
                math.max(6.0, constraints.maxWidth * prog);
            return Stack(
              children: [
                Container(
                  height: 5,
                  width: constraints.maxWidth,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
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
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(0.8),
                        blurRadius: 4,
                      ),
                    ],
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

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engines/economy_manager.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class _FloatingParticle {
  final int id;
  final String text;
  final double xOffset;
  final bool isCritical;

  _FloatingParticle({
    required this.id,
    required this.text,
    required this.xOffset,
    required this.isCritical,
  });
}

class TapTerminalCard extends StatefulWidget {
  final EconomyManager manager;

  const TapTerminalCard({super.key, required this.manager});

  @override
  State<TapTerminalCard> createState() => _TapTerminalCardState();
}

class _TapTerminalCardState extends State<TapTerminalCard> {
  final List<_FloatingParticle> _particles = [];
  final Random _rng = Random();
  int _nextParticleId = 0;
  bool _isPressed = false;

  void _handlePointerDown(Offset localPosition, double width) {
    setState(() => _isPressed = true);
    final res = widget.manager.tapToEarn();

    if (res.isCritical) {
      widget.manager.hapticMedium();
    } else {
      widget.manager.hapticLight();
    }

    final xSpread = (localPosition.dx - width / 2).clamp(-90.0, 90.0) +
        (_rng.nextDouble() * 24 - 12);

    final particle = _FloatingParticle(
      id: _nextParticleId++,
      text: '+₺${Formatters.formatIncome(res.amount)}',
      xOffset: xSpread,
      isCritical: res.isCritical,
    );

    setState(() {
      _particles.add(particle);
      if (_particles.length > 14) {
        _particles.removeAt(0);
      }
    });

    Future.delayed(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      setState(() {
        _particles.removeWhere((p) => p.id == particle.id);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final m = widget.manager;
    final effectiveTap = m.clickerState.cashPerClick *
        m.wealthLevel.tapMultiplier *
        m.ipoMultiplier;
    final currentLevel = m.clickerState.clickLevel;
    final nextLevel = currentLevel + 1;
    final upgradeCost = m.clickerState.clickUpgradeCost;
    final nextPower = m.clickerState.previewNextCashPerClick *
        m.wealthLevel.tapMultiplier *
        m.ipoMultiplier;
    final isCapped = m.isClickPowerCapped;

    return RepaintBoundary(
      child: ValueListenableBuilder<double>(
        valueListenable: m.cashNotifier,
        builder: (_, liveCash, __) {
          final canAfford = !isCapped && liveCash >= upgradeCost;
          final progressRatio =
              (liveCash / max(1.0, upgradeCost)).clamp(0.0, 1.0);
          final progressPercent = (progressRatio * 100).round();

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: AppTheme.surfaceCard(context, radius: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DOKUNMATİK TERMİNAL',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '₺${Formatters.formatIncome(effectiveTap)}',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: app.positive,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '/ tık',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Sv. $currentLevel',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!isCapped)
                      Flexible(
                        flex: 0,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 160),
                          child: Material(
                            color: canAfford
                                ? cs.primary
                                : cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: canAfford
                                  ? () => m.upgradeClickPower(count: 1)
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 7),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: canAfford
                                        ? Colors.transparent
                                        : cs.outlineVariant,
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        canAfford
                                            ? Icons.arrow_circle_up_rounded
                                            : Icons.lock_rounded,
                                        size: 15,
                                        color: canAfford
                                            ? cs.onPrimary
                                            : cs.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 6),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            canAfford
                                                ? 'Yükselt (Sv. $nextLevel)'
                                                : '%$progressPercent Hazır',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: canAfford
                                                  ? cs.onPrimary
                                                  : (progressPercent > 0
                                                      ? app.warning
                                                      : cs.onSurfaceVariant),
                                            ),
                                          ),
                                          Text(
                                            Formatters.formatCurrency(
                                                upgradeCost),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: canAfford
                                                  ? cs.onPrimary
                                                  : cs.onSurface,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: app.warning.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Maks. Seviye',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: app.warning,
                          ),
                        ),
                      ),
                  ],
                ),
                if (!isCapped) ...[
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        children: [
                          Container(
                            height: 4,
                            width: constraints.maxWidth,
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            height: 4,
                            width: max(4.0, constraints.maxWidth * progressRatio),
                            decoration: BoxDecoration(
                              color: canAfford ? cs.primary : app.warning,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Sonraki: ₺${Formatters.formatIncome(nextPower)}/tık',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 10, color: cs.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          canAfford
                              ? 'Seviye atlamaya hazır!'
                              : '${Formatters.formatCurrency(max(0.0, upgradeCost - liveCash))} kaldı',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: canAfford
                                ? app.positive
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Divider(color: cs.outlineVariant, height: 1),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Listener(
                      onPointerDown: (event) => _handlePointerDown(
                          event.localPosition, constraints.maxWidth),
                      onPointerUp: (_) => setState(() => _isPressed = false),
                      onPointerCancel: (_) =>
                          setState(() => _isPressed = false),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 90),
                        constraints: const BoxConstraints(minHeight: 102),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          color: _isPressed
                              ? cs.primary.withValues(alpha: 0.12)
                              : cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _isPressed
                                ? cs.primary.withValues(alpha: 0.6)
                                : cs.outlineVariant,
                            width: _isPressed ? 1.4 : 0.9,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedScale(
                                  scale: _isPressed ? 0.92 : 1.0,
                                  duration: const Duration(milliseconds: 80),
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _isPressed
                                          ? cs.primary
                                          : cs.primary.withValues(alpha: 0.14),
                                      border: Border.all(
                                        color: _isPressed
                                            ? cs.primary
                                            : cs.primary.withValues(alpha: 0.4),
                                        width: _isPressed ? 1.8 : 1.1,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.payments_rounded,
                                      size: 21,
                                      color: _isPressed
                                          ? cs.onPrimary
                                          : cs.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'DOKUN & KAZAN',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Her dokunuşta ₺${Formatters.formatIncome(effectiveTap)} anında kasanıza yansır',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            ..._particles.map((p) => _AnimatedParticleWidget(
                                  key: ValueKey(p.id),
                                  particle: p,
                                )),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AnimatedParticleWidget extends StatefulWidget {
  final _FloatingParticle particle;

  const _AnimatedParticleWidget({super.key, required this.particle});

  @override
  State<_AnimatedParticleWidget> createState() =>
      _AnimatedParticleWidgetState();
}

class _AnimatedParticleWidgetState extends State<_AnimatedParticleWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.appColors;
    final p = widget.particle;
    final color = p.isCritical ? app.warning : app.positive;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final dy = -12.0 - t * 52.0;
        final opacity = (1.0 - t).clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(p.xOffset, dy),
          child: Opacity(
            opacity: opacity,
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (p.isCritical) ...[
              Icon(Icons.auto_awesome_rounded, size: 11, color: app.warning),
              const SizedBox(width: 3),
            ],
            Text(
              p.text,
              style: TextStyle(
                fontSize: p.isCritical ? 13 : 11.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

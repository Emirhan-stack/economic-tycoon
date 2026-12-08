import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engines/economy_manager.dart';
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
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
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
    final m = widget.manager;
    final effectiveTap =
        m.clickerState.cashPerClick * m.wealthLevel.tapMultiplier;
    final currentLevel = m.clickerState.clickLevel;
    final nextLevel = currentLevel + 1;
    final upgradeCost = m.clickerState.clickUpgradeCost;
    final nextPower =
        m.clickerState.previewNextCashPerClick * m.wealthLevel.tapMultiplier;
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1629).withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.16), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DOKUNMATİK TERMİNAL',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '₺${Formatters.formatIncome(effectiveTap)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF22C55E),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '/ tık',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white54,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Sv. $currentLevel',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              if (!isCapped)
                GestureDetector(
                  onTap: canAfford ? () => m.upgradeClickPower(count: 1) : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: canAfford
                          ? const LinearGradient(
                              colors: [Color(0xFF22C55E), Color(0xFF14B8A6)])
                          : LinearGradient(colors: [
                              Colors.white.withOpacity(0.07),
                              Colors.white.withOpacity(0.07),
                            ]),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: canAfford
                            ? Colors.transparent
                            : Colors.white.withOpacity(0.1),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          canAfford
                              ? Icons.arrow_circle_up_rounded
                              : Icons.lock_rounded,
                          size: 15,
                          color: canAfford ? Colors.white : Colors.white54,
                        ),
                        const SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              canAfford
                                  ? 'Yükselt (Sv. $nextLevel)'
                                  : '%$progressPercent Hazır',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: canAfford
                                    ? Colors.white
                                    : (progressPercent > 0
                                        ? Colors.orangeAccent
                                        : Colors.white54),
                              ),
                            ),
                            Text(
                              Formatters.formatCurrency(upgradeCost),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color:
                                    canAfford ? Colors.white : Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Maks. Seviye',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.orangeAccent,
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
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 4,
                      width: max(4.0, constraints.maxWidth * progressRatio),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: canAfford
                              ? const [Color(0xFF22C55E), Color(0xFF14B8A6)]
                              : const [Colors.orange, Colors.amber],
                        ),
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
                Text(
                  'Sonraki Seviye: ₺${Formatters.formatIncome(nextPower)}/tık',
                  style: const TextStyle(fontSize: 10, color: Colors.white54),
                ),
                const Spacer(),
                Text(
                  canAfford
                      ? 'Seviye atlamaya hazır!'
                      : '${Formatters.formatCurrency(max(0.0, upgradeCost - liveCash))} kaldı',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: canAfford ? const Color(0xFF22C55E) : Colors.white54,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Divider(color: Colors.white.withOpacity(0.12), height: 1),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              return Listener(
                onPointerDown: (event) => _handlePointerDown(
                    event.localPosition, constraints.maxWidth),
                onPointerUp: (_) => setState(() => _isPressed = false),
                onPointerCancel: (_) => setState(() => _isPressed = false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 90),
                  height: 126,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF131D35),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _isPressed
                          ? const Color(0xFF22C55E).withOpacity(0.45)
                          : Colors.white.withOpacity(0.12),
                      width: 1.2,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedScale(
                            scale: _isPressed ? 0.91 : 1.0,
                            duration: const Duration(milliseconds: 80),
                            child: Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _isPressed
                                    ? const Color(0xFF22C55E)
                                    : const Color(0xFF22C55E).withOpacity(0.14),
                                border: Border.all(
                                  color: _isPressed
                                      ? Colors.white.withOpacity(0.9)
                                      : const Color(0xFF22C55E)
                                          .withOpacity(0.4),
                                  width: _isPressed ? 2.0 : 1.2,
                                ),
                                boxShadow: _isPressed
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF22C55E)
                                              .withOpacity(0.65),
                                          blurRadius: 16,
                                        )
                                      ]
                                    : [],
                              ),
                              child: Icon(
                                Icons.payments_rounded,
                                size: 24,
                                color: _isPressed
                                    ? Colors.white
                                    : const Color(0xFF22C55E),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'DOKUN & KAZAN',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Her dokunuşta ₺${Formatters.formatIncome(effectiveTap)} anında kasanıza yansır',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white60,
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
    final p = widget.particle;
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
          color: (p.isCritical ? Colors.amber : const Color(0xFF22C55E))
              .withOpacity(0.22),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (p.isCritical) ...[
              const Icon(Icons.auto_awesome_rounded,
                  size: 11, color: Colors.amber),
              const SizedBox(width: 3),
            ],
            Text(
              p.text,
              style: TextStyle(
                fontSize: p.isCritical ? 13 : 11.5,
                fontWeight: FontWeight.w800,
                color: p.isCritical ? Colors.amber : const Color(0xFF4ADE80),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

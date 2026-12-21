import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../engines/economy_engine.dart';
import '../engines/economy_manager.dart';
import '../models/asset_type.dart';
import '../models/business_models.dart';
import '../models/market_news_event.dart';
import '../models/wealth_level.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/asset_row_card.dart';
import '../widgets/modern_fintech_card.dart';
import '../widgets/tap_terminal_card.dart';
import 'auto_gallery_sheet.dart';
import 'bank_loan_modal.dart';
import 'business_detail_sheet.dart';
import 'executive_board_modal.dart';
import 'luxury_forbes_modals.dart';
import 'real_estate_sheet.dart';

enum _BusinessSortOption {
  defaultOrder('Varsayılan', Icons.format_list_numbered_rounded),
  highestIncome('En Çok Kazandıran', Icons.trending_up_rounded),
  byLevel('Seviyeye Göre', Icons.star_rounded);

  final String title;
  final IconData icon;
  const _BusinessSortOption(this.title, this.icon);
}

enum _MarketFilterOption {
  all('Tümü'),
  owned('Portföyüm'),
  rising('Yükselenler');

  final String title;
  const _MarketFilterOption(this.title);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 2; // 0: Piyasa, 1: Galeri, 2: Kazanç, 3: İşletme, 4: Profil
  AssetCategory? _selectedMarketCategory = AssetCategory.currency;
  double _tradeMultiplier = 1.0;
  String _marketSearchQuery = '';
  _MarketFilterOption _marketFilter = _MarketFilterOption.all;
  final TextEditingController _marketSearchCtrl = TextEditingController();
  final Set<AssetType> _expandedAssets = {};
  final ScrollController _scrollController = ScrollController();
  _BusinessSortOption _businessSort = _BusinessSortOption.defaultOrder;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mgr = context.read<EconomyManager>();
      mgr.startEngine();
      if (!mgr.streakState.hasClaimedToday) {
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) _openSheet(const DailyStreakModal());
        });
      }
    });
  }

  @override
  void dispose() {
    _marketSearchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _tabTitleFor(EconomyManager manager) {
    switch (_selectedTab) {
      case 0:
        return 'Piyasa';
      case 1:
        return manager.isRealEstateNavMode ? 'Emlak' : 'Galeri';
      case 2:
        return '';
      case 3:
        return 'Holding';
      case 4:
        return 'Profil';
      default:
        return 'Ekonomi';
    }
  }

  Future<void> _toggleGalleryRealEstateMode(
    EconomyManager manager, {
    bool switchToTabIfNeeded = false,
    bool showHintBanner = true,
  }) async {
    final firstTime = !manager.hasSeenGallerySwitchTutorial;
    await manager.toggleGalleryRealEstateMode();
    if (!mounted) return;
    if (switchToTabIfNeeded && _selectedTab != 1) {
      setState(() => _selectedTab = 1);
    }
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
    if (firstTime) {
      await manager.markGallerySwitchTutorialSeen();
    }
    if (!mounted) return;
    if (showHintBanner && firstTime) {
      final isRe = manager.isRealEstateNavMode;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            content: Text(
              isRe
                  ? 'Emlak görünümüne geçildi • Galeriye dönmek için ikona basılı tut.'
                  : 'Galeri görünümüne geçildi • Emlak için ikona basılı tut.',
            ),
          ),
        );
    }
  }

  void _switchTab(int index) {
    final mgr = context.read<EconomyManager>();
    mgr.hapticSelection();
    setState(() => _selectedTab = index);
    if (index == 3 && mgr.starterTutorialStep == 3) {
      mgr.completeStarterTutorialHoldingStep();
    }
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _openSheet(Widget child, {double heightFactor = 0.90}) {
    final cs = context.colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surfaceContainerLow,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) =>
          FractionallySizedBox(heightFactor: heightFactor, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        if (manager.pendingOfflineReport != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && manager.pendingOfflineReport != null) {
              _showOfflineDialog(manager, manager.pendingOfflineReport!);
            }
          });
        }

        return Scaffold(
          backgroundColor: cs.surface,
          bottomNavigationBar: _buildMaterialBottomBar(context, manager),
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildTopNavigationBar(context, manager),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(14, 2, 14, 16),
                        child: Column(
                          children: [
                            if (_selectedTab != 4) ...[
                              if (_selectedTab == 2) ...[
                                _buildMinimalLevelBar(context, manager),
                                const SizedBox(height: 6),
                              ],
                              ModernFintechCard(
                                netWorth: manager.totalNetWorth,
                                cash: manager.playerCash,
                                cashNotifier: manager.cashNotifier,
                                netWorthNotifier: manager.netWorthNotifier,
                                portfolioValue:
                                    manager.realFinancialPortfolioValue,
                                level: manager.wealthLevel,
                                transactionBadge: manager.lastTransactionBadge,
                                customSkin: manager.activeCustomSkin,
                                isCompact: _selectedTab != 2,
                                onTap: () => _openSheet(const AchievementsModal()),
                              ),
                              const SizedBox(height: 6),
                            ],
                            _buildInGameCalendarBar(context, manager),
                            const SizedBox(height: 8),
                            _buildSelectedTabBody(context, manager),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (manager.levelUpCelebration != null)
                  Positioned(
                    top: 56,
                    left: 16,
                    right: 16,
                    child: _buildLevelUpBanner(
                        context, manager.levelUpCelebration!),
                  ),
                if (manager.freshAchievementNotice != null)
                  Positioned(
                    top: 56,
                    left: 16,
                    right: 16,
                    child: _buildNoticeBanner(
                      context,
                      'BAŞARIM AÇILDI: ${manager.freshAchievementNotice!.title}',
                      Icons.emoji_events_rounded,
                      app.warning,
                    ),
                  ),
                if (manager.monthlyDividendNotice != null)
                  Positioned(
                    top: 56,
                    left: 16,
                    right: 16,
                    child: _buildNoticeBanner(
                      context,
                      manager.monthlyDividendNotice!,
                      Icons.payments_rounded,
                      app.positive,
                    ),
                  ),
                if (manager.loanAlertNotice != null)
                  Positioned(
                    top: 56,
                    left: 16,
                    right: 16,
                    child: _buildNoticeBanner(
                      context,
                      manager.loanAlertNotice!,
                      Icons.warning_amber_rounded,
                      app.negative,
                    ),
                  ),
                if (manager.limitOrderNotice != null)
                  Positioned(
                    top: 56,
                    left: 16,
                    right: 16,
                    child: _buildNoticeBanner(
                      context,
                      manager.limitOrderNotice!,
                      Icons.tune_rounded,
                      app.info,
                    ),
                  ),
                if (manager.isStarterTutorialActive)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 8,
                    child: _buildStarterTutorialCard(context, manager),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopNavigationBar(BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final running = manager.isRunning;
    final title = _tabTitleFor(manager);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      child: Row(
        children: [
          if (title.isNotEmpty)
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: cs.onSurface,
                ),
              ),
            )
          else
            const Spacer(),
          const SizedBox(width: 6),
          Flexible(
            flex: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _circleNavBtn(
                  context,
                  icon: Icons.forum_rounded,
                  color: app.info,
                  tooltip: 'Haber Akışı',
                  onTap: () => _showParodyFeedModal(manager),
                ),
                const SizedBox(width: 4),
                _circleNavBtn(
                  context,
                  icon: Icons.receipt_long_rounded,
                  color: app.accentNavy,
                  tooltip: 'İşlem Geçmişi',
                  onTap: () => _showActivityLogModal(manager),
                ),
                const SizedBox(width: 4),
                _circleNavBtn(
                  context,
                  icon: Icons.settings_rounded,
                  color: cs.onSurfaceVariant,
                  tooltip: 'Ayarlar',
                  onTap: () => _showSettingsDialog(manager),
                ),
                const SizedBox(width: 5),
                Material(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    onTap: () {
                      manager.hapticLight();
                      if (running) {
                        manager.stopEngine();
                      } else {
                        manager.startEngine();
                      }
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: (running ? app.positive : app.warning)
                              .withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: running ? app.positive : app.warning,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            running ? 'CANLI' : 'DURDU',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: running ? app.positive : app.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleNavBtn(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final cs = context.colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: cs.surfaceContainer,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: cs.outlineVariant, width: 0.8),
            ),
            child: Icon(icon, size: 15, color: color),
          ),
        ),
      ),
    );
  }

  Widget _buildMinimalLevelBar(BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;

    return ValueListenableBuilder<double>(
      valueListenable: manager.netWorthNotifier,
      builder: (_, liveWorth, __) {
        final lvl = manager.wealthLevel;
        final lvlColor = app.adaptiveAccent(lvl.themeAccentColor, brightness);
        final remaining = lvl.remaining(liveWorth);

        return Material(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => _showLevelGuideModal(manager),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(lvl.badgeIcon, size: 14, color: lvlColor),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Sv. ${lvl.level} • ${lvl.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${Formatters.formatShort(remaining)} kaldı',
                          style: TextStyle(
                            fontSize: 10,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded,
                      size: 15, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInGameCalendarBar(BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final session = manager.gameTime.sessionStatus;
    final isRegular = session.name == 'regular';
    final claimed = manager.streakState.hasClaimedToday;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    session.icon,
                    size: 14,
                    color: isRegular ? app.positive : app.accentPurple,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Gün ${manager.gameTime.day} • ${manager.gameTime.formattedHour} (${manager.gameTime.monthName})',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      final next = manager.gameSpeedMultiplier == 1
                          ? 2
                          : (manager.gameSpeedMultiplier == 2 ? 5 : 1);
                      manager.setGameSpeed(next);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${manager.gameSpeedMultiplier}x',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: cs.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 0,
            child: GestureDetector(
              onTap: () => _openSheet(const DailyStreakModal()),
              child: Container(
                constraints: const BoxConstraints(minHeight: 32, maxWidth: 132),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: claimed
                        ? cs.outlineVariant
                        : app.warning.withValues(alpha: 0.6),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        claimed
                            ? Icons.notifications_rounded
                            : Icons.notifications_active_rounded,
                        size: 14,
                        color: claimed ? cs.onSurfaceVariant : app.warning,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        manager.streakState.hasVIPBadge
                            ? 'VIP Rozet'
                            : '${manager.streakState.currentStreakCount}. Gün',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: claimed ? cs.onSurfaceVariant : cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedTabBody(BuildContext context, EconomyManager manager) {
    switch (_selectedTab) {
      case 0:
        return _buildLiquidMarketsSection(context, manager);
      case 1:
        return _buildShowroomAndLuxurySection(context, manager);
      case 2:
        return _buildClickerHomeSection(context, manager);
      case 3:
        return _buildBusinessSection(context, manager);
      case 4:
        return _buildProfileSection(context, manager);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildClickerHomeSection(
      BuildContext context, EconomyManager manager) {
    final post = manager.activeParodyPost;
    return Column(
      children: [
        TapTerminalCard(manager: manager),
        const SizedBox(height: 8),
        _buildDailyQuestsCard(context, manager),
        const SizedBox(height: 8),
        _buildSlimRiskRoomBar(context),
        if (post != null) ...[
          const SizedBox(height: 8),
          _buildLatestParodyNewsCard(context, manager, post),
        ],
      ],
    );
  }

  Widget _buildDailyQuestsCard(BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return ValueListenableBuilder<int>(
      valueListenable: manager.dailyQuestVersionNotifier,
      builder: (context, _, __) {
        final quests = manager.dailyQuestState.quests;
        final claimable = manager.dailyQuestState.claimableCount;

        return Container(
          padding: const EdgeInsets.fromLTRB(11, 9, 11, 5),
          decoration: AppTheme.surfaceCard(context, radius: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 20,
                child: Row(
                  children: [
                    Icon(Icons.task_alt_rounded, size: 14, color: cs.primary),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'GÜNLÜK GÖREVLER',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (claimable > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: app.positive.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$claimable Hazır',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: app.positive,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              ...quests.map((q) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: q.isClaimed
                              ? cs.surfaceContainerHigh
                              : cs.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          q.isClaimed ? Icons.check_rounded : q.icon,
                          size: 14,
                          color: q.isClaimed ? cs.onSurfaceVariant : cs.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    q.title,
                                    maxLines: 2,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(minWidth: 38),
                                  child: Text(
                                    '${q.currentCount}/${q.targetCount}',
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: q.progress,
                                minHeight: 3,
                                backgroundColor: cs.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation(
                                  q.isCompleted ? app.positive : cs.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 26,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: q.isClaimed
                              ? Text(
                                  'Alındı',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurfaceVariant,
                                  ),
                                )
                              : (q.isCompleted
                                  ? ElevatedButton(
                                      onPressed: () =>
                                          manager.claimDailyQuest(q.id),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 9, vertical: 0),
                                        minimumSize: const Size(0, 26),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        '+${Formatters.formatShort(q.rewardCash)}',
                                        style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    )
                                  : Text(
                                      '+${Formatters.formatShort(q.rewardCash)}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: app.positive,
                                      ),
                                    )),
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

  Widget _buildSlimRiskRoomBar(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return GestureDetector(
      onTap: () => _openSheet(const CasinoModal(), heightFactor: 0.94),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: AppTheme.surfaceCard(
          context,
          radius: 14,
          borderColor: app.negative.withValues(alpha: 0.26),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: app.negative.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(Icons.casino_rounded, color: app.negative, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Risk Odası',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
                    TextSpan(
                      text: '  •  Borsa Slot & 2x',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  Widget _buildShowroomAndLuxurySection(
      BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final showroom = manager.clickerState.showroomState;
    final isRealEstate = manager.isRealEstateNavMode;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: isRealEstate
          ? Column(
              key: const ValueKey('tab_emlak_mode'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildGalleryModeSwitchBanner(
                  context,
                  manager,
                  icon: Icons.real_estate_agent_rounded,
                  accent: app.positive,
                  title: 'Gayrimenkul Portföyü',
                  subtitle: 'Basılı tut veya dokun: Oto Galeriye dön',
                  switchLabel: 'Galeri',
                ),
                const SizedBox(height: 10),
                const RealEstateSheet(embedded: true),
              ],
            )
          : Column(
              key: const ValueKey('tab_galeri_mode'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildGalleryModeSwitchBanner(
                  context,
                  manager,
                  icon: Icons.directions_car_filled_rounded,
                  accent: app.info,
                  title: 'Oto Vitrin & Koleksiyon',
                  subtitle: 'Basılı tut veya dokun: Gayrimenkule geç',
                  switchLabel: 'Emlak',
                ),
                const SizedBox(height: 10),
                if (showroom.displayedCars.isNotEmpty) ...[
                  SizedBox(
                    height: 118,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: showroom.displayedCars.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (ctx, i) {
                        final car = showroom.displayedCars[i];
                        return GestureDetector(
                          onTap: () => _openSheet(const AutoGallerySheet()),
                          child: Container(
                            width: 164,
                            decoration: AppTheme.surfaceCard(
                              ctx,
                              radius: 14,
                              borderColor: app.info.withValues(alpha: 0.35),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (car.imageAsset != null)
                                  Image.asset(
                                    car.imageAsset!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Icon(car.carClass.icon,
                                          color: app.info, size: 30),
                                    ),
                                  )
                                else
                                  Center(
                                    child: Icon(car.carClass.icon,
                                        color: app.info, size: 30),
                                  ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.72),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 8,
                                  right: 8,
                                  bottom: 6,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        car.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        Formatters.formatShort(
                                            car.currentMarketValue),
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                GestureDetector(
                  onTap: () => _openSheet(const AutoGallerySheet()),
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 16,
                      borderColor: app.info.withValues(alpha: 0.35),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: app.info.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.directions_car_filled_rounded,
                              size: 22, color: app.info),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Oto Galeri & Showroom',
                                maxLines: 2,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Vitrin: ${showroom.displayedCars.length} • Garaj: ${showroom.inventoryCars.length} • ${Formatters.formatShort(showroom.totalShowroomValue)}',
                                maxLines: 2,
                                style: TextStyle(
                                    fontSize: 11.5, color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            color: cs.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildGalleryModeSwitchBanner(
    BuildContext context,
    EconomyManager manager, {
    required IconData icon,
    required Color accent,
    required String title,
    required String subtitle,
    required String switchLabel,
  }) {
    final cs = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: AppTheme.surfaceCard(
        context,
        radius: 14,
        borderColor: accent.withValues(alpha: 0.35),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ActionChip(
            avatar: Icon(Icons.swap_horiz_rounded, size: 15, color: accent),
            label: Text(
              switchLabel,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            visualDensity: VisualDensity.compact,
            side: BorderSide(color: accent.withValues(alpha: 0.45)),
            onPressed: () =>
                _toggleGalleryRealEstateMode(manager, showHintBanner: false),
          ),
        ],
      ),
    );
  }

  Widget _buildStarterTutorialCard(
      BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final step = manager.starterTutorialStep;
    final targetLabel = manager.isRealEstateNavMode ? 'Galeri' : 'Emlak';

    late final IconData icon;
    late final String title;
    late final String desc;
    late final String rewardTag;
    late final String actionLabel;
    late final VoidCallback onAction;

    switch (step) {
      case 0:
        icon = Icons.touch_app_rounded;
        title =
            'Rehber 1/4: Kazanç (${manager.starterTutorialTapProgress}/5)';
        desc = 'Dokun & Kazan terminaline 5 kez dokun, ilk sermayeni kap.';
        rewardTag = '+₺500';
        actionLabel = "Kazanç'a Git";
        onAction = () => _switchTab(2);
        break;
      case 1:
        icon = Icons.trending_up_rounded;
        title = 'Rehber 2/4: Piyasa Yatırımı';
        desc = 'Piyasa sekmesinden herhangi bir döviz, hisse veya fon al.';
        rewardTag = '+₺1.000';
        actionLabel = "Piyasa'ya Git";
        onAction = () => _switchTab(0);
        break;
      case 2:
        icon = Icons.swap_horiz_rounded;
        title = 'Rehber 3/4: Galeri ⇄ Emlak';
        desc =
            'Alt bardaki 2. sekmeye uzun basarak Oto Vitrin ve Emlak arasında geç.';
        rewardTag = 'Kısayol';
        actionLabel = 'Şimdi Dene ($targetLabel)';
        onAction = () => _toggleGalleryRealEstateMode(
              manager,
              switchToTabIfNeeded: true,
              showHintBanner: false,
            );
        break;
      default:
        icon = Icons.business_center_rounded;
        title = 'Rehber 4/4: Holding Kur';
        desc = 'İşletme sekmesini açarak şirketlerini keşfet ve ödülünü al.';
        rewardTag = '+₺10.000';
        actionLabel = "İşletme'yi Aç";
        onAction = () => _switchTab(3);
        break;
    }

    return Material(
      elevation: 6,
      color: cs.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 8, 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: cs.primary.withValues(alpha: 0.55),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 15, color: cs.primary),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: app.positive.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    rewardTag,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: app.positive,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 26, minHeight: 26),
                  tooltip: 'Rehberi Atla',
                  onPressed: () => manager.skipStarterTutorial(),
                  icon: Icon(Icons.close_rounded,
                      size: 16, color: cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ((step + 1) / 4.0).clamp(0.0, 1.0),
                minHeight: 3,
                backgroundColor: cs.outlineVariant.withValues(alpha: 0.4),
                valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              desc,
              maxLines: 2,
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => manager.skipStarterTutorial(),
                  child: const Text('Atla'),
                ),
                if (!(step == 0 && _selectedTab == 2))
                  FilledButton.icon(
                    onPressed: onAction,
                    icon: Icon(Icons.arrow_forward_rounded,
                        size: 14, color: cs.onPrimary),
                    label: Text(actionLabel),
                    style: FilledButton.styleFrom(
                      backgroundColor: app.positive,
                      foregroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<IdleBusiness> _sortedBusinesses(EconomyManager manager) {
    final list = List<IdleBusiness>.from(manager.clickerState.businesses);
    switch (_businessSort) {
      case _BusinessSortOption.defaultOrder:
        return list;
      case _BusinessSortOption.highestIncome:
        list.sort((a, b) => manager
            .getBusinessPassiveIncomePerHour(b)
            .compareTo(manager.getBusinessPassiveIncomePerHour(a)));
        return list;
      case _BusinessSortOption.byLevel:
        list.sort((a, b) => b.level.compareTo(a.level));
        return list;
    }
  }

  Widget _buildBusinessSection(BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final activeCount =
        manager.clickerState.businesses.where((b) => b.isUnlocked).length;
    final hourlyTotal = manager.effectivePassiveIncomePerHour;
    final businesses = _sortedBusinesses(manager);

    // Pair businesses into 2-column rows so IntrinsicHeight prevents overflow at any font scale
    final rows = <Widget>[];
    for (int i = 0; i < businesses.length; i += 2) {
      final first = businesses[i];
      final second = i + 1 < businesses.length ? businesses[i + 1] : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: i + 2 < businesses.length ? 10 : 0),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildBusinessGridCard(context, manager, first)),
                const SizedBox(width: 10),
                Expanded(
                  child: second != null
                      ? _buildBusinessGridCard(context, manager, second)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // 1. Holding Header Card (Compact)
        Container(
          padding: const EdgeInsets.all(11),
          decoration: AppTheme.surfaceCard(context, radius: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: app.accentPurple.withValues(alpha: 0.14),
                    ),
                    child: Icon(Icons.apartment_rounded,
                        color: app.accentPurple, size: 17),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Holding & Şubeler ($activeCount/16)',
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                        Text(
                          'Günlük: ₺${Formatters.formatIncome(hourlyTotal * 12)} • 12s Çevrimdışı',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 10, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: app.positive.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '₺${Formatters.formatIncome(hourlyTotal)}/sa',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: app.positive,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 2. Banka & Yönetim Kurulu (Kompakt Tek Satır)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: GestureDetector(
                  onTap: () => _openSheet(const BankLoanModal()),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 14,
                      borderColor: app.accentNavy.withValues(alpha: 0.25),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.account_balance_rounded,
                            size: 16, color: app.accentNavy),
                        const SizedBox(width: 7),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Banka • ${manager.bankState.creditScore}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 15, color: cs.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () => _openSheet(const ExecutiveBoardModal()),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 14,
                      borderColor: app.accentPurple.withValues(alpha: 0.25),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.groups_rounded,
                            size: 16, color: app.accentPurple),
                        const SizedBox(width: 6),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Yönetim (${manager.executivePool.hiredExecutives.length})',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 15, color: cs.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 3. Başlık & Sıralama Menüsü
        Row(
          children: [
            Icon(Icons.grid_view_rounded, size: 14, color: cs.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'İŞLETME PORTFÖYÜ',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<_BusinessSortOption>(
              color: cs.surfaceContainer,
              onSelected: (opt) => setState(() => _businessSort = opt),
              itemBuilder: (_) => _BusinessSortOption.values
                  .map((o) => PopupMenuItem(
                        value: o,
                        child: Row(
                          children: [
                            Icon(o.icon, size: 15, color: cs.primary),
                            const SizedBox(width: 8),
                            Text(o.title,
                                style: TextStyle(
                                    color: cs.onSurface, fontSize: 12.5)),
                          ],
                        ),
                      ))
                  .toList(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_businessSort.icon,
                        size: 13, color: cs.onPrimaryContainer),
                    const SizedBox(width: 5),
                    Text(
                      _businessSort.title,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(Icons.unfold_more_rounded,
                        size: 13, color: cs.onPrimaryContainer),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 4. Flexible 2-Column Rows (No fixed height!)
        ...rows,
      ],
    );
  }

  Widget _buildBusinessGridCard(
      BuildContext context, EconomyManager manager, IdleBusiness b) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final isUnlocked = b.isUnlocked;
    final isUpgrading = b.isUnderConstruction;
    final cost = manager.getBusinessUpgradeCost(b);
    final canOpen = manager.playerCash >= b.baseCost;
    final effIncome = manager.getBusinessPassiveIncomePerHour(b);
    final rem = b.remainingUpgradeSeconds();
    final totalDur = b.upgradeDuration(b.targetUpgradeLevel ?? (b.level + 1));
    final progress =
        totalDur > 0 ? (1.0 - (rem / totalDur)).clamp(0.0, 1.0) : 0.0;

    return GestureDetector(
      onTap: () {
        if (b.id == 'auto_gallery' && b.level > 0) {
          _openSheet(const AutoGallerySheet());
        } else {
          _openSheet(BusinessDetailSheet(businessId: b.id));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppTheme.surfaceCard(
          context,
          radius: 18,
          borderColor: isUpgrading
              ? app.warning.withValues(alpha: 0.6)
              : (isUnlocked
                  ? cs.primary.withValues(alpha: 0.35)
                  : cs.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: isUnlocked
                            ? cs.primary.withValues(alpha: 0.14)
                            : cs.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        b.icon,
                        size: 18,
                        color: isUnlocked ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      flex: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: isUnlocked
                              ? cs.primaryContainer
                              : cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isUnlocked ? 'Sv. ${b.level}' : 'Kilitli',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: isUnlocked
                                ? cs.onPrimaryContainer
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  b.name,
                  maxLines: 3,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                if (isUpgrading) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Yükseltiliyor...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: app.warning,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${(progress * 100).round()}%',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: app.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: cs.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation(app.warning),
                    ),
                  ),
                ] else if (isUnlocked) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: app.positive.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        b.id == 'auto_gallery'
                            ? 'Vitrin & Al-Sat'
                            : '₺${Formatters.formatIncome(effIncome)}/saat',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          color: app.positive,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(b.selectedLocation.icon,
                          size: 10, color: cs.onSurfaceVariant),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          b.selectedLocation.title,
                          maxLines: 2,
                          style: TextStyle(
                              fontSize: 9.5, color: cs.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Text(
                    'Açılış Bedeli',
                    style:
                        TextStyle(fontSize: 9, color: cs.onSurfaceVariant),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Formatters.formatShort(cost),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            if (!isUnlocked)
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: canOpen ? cs.primary : cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: canOpen
                        ? () => manager.unlockOrUpgradeBusiness(b.id)
                        : null,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 6),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Aç • ${Formatters.formatShort(b.baseCost)}',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: canOpen
                                ? cs.onPrimary
                                : cs.onSurfaceVariant.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                decoration: BoxDecoration(
                  color: isUpgrading
                      ? app.warning.withValues(alpha: 0.14)
                      : cs.primaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    isUpgrading ? 'İnşaat (${rem.ceil()}s)' : 'Yönet ›',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color:
                          isUpgrading ? app.warning : cs.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLatestParodyNewsCard(
      BuildContext context, EconomyManager manager, ParodyPost post) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return GestureDetector(
      onTap: () => _showParodyFeedModal(manager),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: AppTheme.surfaceCard(
          context,
          radius: 14,
          borderColor: app.info.withValues(alpha: 0.28),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: app.info.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(post.avatarIcon, size: 16, color: app.info),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${post.authorName}: ${post.content}',
                    maxLines: 3,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    post.impactSummary,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: app.warning,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  Widget _buildLiquidMarketsSection(
      BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;
    final trendColor =
        app.adaptiveAccent(manager.activeTrend.color, brightness);

    final query = _marketSearchQuery.trim().toLowerCase();
    final isFilteringAcrossAll =
        query.isNotEmpty || _marketFilter != _MarketFilterOption.all;

    final baseAssets = (isFilteringAcrossAll || _selectedMarketCategory == null)
        ? AssetType.values.where((a) => a.category != null)
        : AssetType.values.where((a) => a.category == _selectedMarketCategory);

    final assetsInCat = baseAssets.where((asset) {
      if (query.isNotEmpty &&
          !asset.displayName.toLowerCase().contains(query)) {
        return false;
      }
      if (_marketFilter == _MarketFilterOption.owned) {
        return (manager.portfolio[asset] ?? 0.0) > 0.0001;
      }
      if (_marketFilter == _MarketFilterOption.rising) {
        final st = manager.assetStates[asset];
        return st != null && st.changePercentage > 0;
      }
      return true;
    }).toList();

    return Column(
      children: [
        // 1. Trend & Banka Kompakt Tek Satır
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: AppTheme.surfaceCard(
                    context,
                    radius: 14,
                    borderColor: trendColor.withValues(alpha: 0.35),
                  ),
                  child: Row(
                    children: [
                      Icon(manager.activeTrend.icon,
                          size: 18, color: trendColor),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          manager.activeTrend.displayName,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${manager.trendRemainingSeconds}s',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: GestureDetector(
                  onTap: () => _openSheet(const BankLoanModal()),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 14,
                      borderColor: app.accentNavy.withValues(alpha: 0.25),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.account_balance_rounded,
                            size: 16, color: app.accentNavy),
                        const SizedBox(width: 6),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Banka • ${manager.bankState.creditScore}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 15, color: cs.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 2. Arama + Filtre Menüsü + Limit Emirler Tek Satır
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 38,
                child: TextField(
                  controller: _marketSearchCtrl,
                  onChanged: (v) => setState(() => _marketSearchQuery = v),
                  style: TextStyle(fontSize: 12, color: cs.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Varlık ara...',
                    hintStyle:
                        TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    prefixIcon: Icon(Icons.search_rounded,
                        size: 17, color: cs.onSurfaceVariant),
                    suffixIcon: _marketSearchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 15),
                            onPressed: () {
                              _marketSearchCtrl.clear();
                              setState(() => _marketSearchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: cs.surfaceContainer,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide(color: cs.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide(color: cs.outlineVariant),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            PopupMenuButton<_MarketFilterOption>(
              color: cs.surfaceContainer,
              onSelected: (opt) => setState(() => _marketFilter = opt),
              itemBuilder: (_) => _MarketFilterOption.values
                  .map(
                    (o) => PopupMenuItem(
                      value: o,
                      child: Row(
                        children: [
                          Icon(
                            _marketFilter == o
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            size: 16,
                            color: _marketFilter == o
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Text(o.title,
                              style: TextStyle(
                                  fontSize: 12.5, color: cs.onSurface)),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                decoration: BoxDecoration(
                  color: _marketFilter == _MarketFilterOption.all
                      ? cs.surfaceContainer
                      : cs.primaryContainer,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: _marketFilter == _MarketFilterOption.all
                        ? cs.outlineVariant
                        : cs.primary,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.filter_list_rounded,
                        size: 15,
                        color: _marketFilter == _MarketFilterOption.all
                            ? cs.onSurfaceVariant
                            : cs.onPrimaryContainer),
                    const SizedBox(width: 4),
                    Text(
                      _marketFilter.title,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _marketFilter == _MarketFilterOption.all
                            ? cs.onSurface
                            : cs.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => _showActiveLimitOrdersModal(manager),
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.tune_rounded, size: 15, color: cs.primary),
                    const SizedBox(width: 4),
                    Text(
                      '${manager.limitOrders.length}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Row(
          children: AssetCategory.values.map((cat) {
            final isSelected =
                !isFilteringAcrossAll && _selectedMarketCategory == cat;
            final count =
                AssetType.values.where((a) => a.category == cat).length;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  manager.hapticLight();
                  setState(() {
                    _marketFilter = _MarketFilterOption.all;
                    _marketSearchCtrl.clear();
                    _marketSearchQuery = '';
                    _selectedMarketCategory = isSelected ? null : cat;
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(
                      right: cat == AssetCategory.fund ? 0 : 8),
                  padding:
                      const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? cs.primary : cs.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? cs.primary : cs.outlineVariant,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(cat.icon,
                            size: 14,
                            color: isSelected
                                ? cs.onPrimary
                                : cs.onSurfaceVariant),
                        const SizedBox(width: 5),
                        Text(
                          '${cat.title} ($count)',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? cs.onPrimary
                                : cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        if (isFilteringAcrossAll || _selectedMarketCategory != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'İşlem Miktarı:',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ),
              ...[1.0, 10.0, 100.0].map((mult) {
                final active = _tradeMultiplier == mult;
                return GestureDetector(
                  onTap: () => setState(() => _tradeMultiplier = mult),
                  child: Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? cs.primary : cs.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: active ? cs.primary : cs.outlineVariant,
                      ),
                    ),
                    child: Text(
                      '${mult.toInt()}x',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: active ? cs.onPrimary : cs.onSurface,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          if (assetsInCat.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: AppTheme.surfaceCard(context, radius: 14),
              child: Text(
                'Filtreye uygun varlık bulunamadı.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
              ),
            )
          else
            ...assetsInCat.map((asset) {
              final state = manager.assetStates[asset];
              if (state == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AssetRowCard(
                  asset: asset,
                  state: state,
                  ownedAmount: manager.portfolio[asset] ?? 0.0,
                  playerCash: manager.playerCash,
                  multiplier: _tradeMultiplier,
                  costBasis: manager.getCostBasis(asset),
                  unrealizedPL: manager.getUnrealizedPL(asset),
                  isExpanded: _expandedAssets.contains(asset),
                  onToggle: () {
                    setState(() {
                      if (_expandedAssets.contains(asset)) {
                        _expandedAssets.remove(asset);
                      } else {
                        _expandedAssets.add(asset);
                      }
                    });
                  },
                  onBuy: (qty) => manager.buyAsset(asset, qty),
                  onSell: (qty) => manager.sellAsset(asset, qty),
                  onBuyMax: () => manager.buyMax(asset),
                  onSellAll: () => manager.sellAll(asset),
                  onLimitOrder: () =>
                      _showLimitOrderDialog(manager, asset, state),
                ),
              );
            }),
        ],
      ],
    );
  }

  Widget _buildProfileSection(BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;
    final ratingColor =
        app.adaptiveAccent(manager.bankState.rating.color, brightness);

    final ownedEntries =
        manager.portfolio.entries.where((e) => e.value > 0.0001).toList();
    final myRank =
        manager.luxuryState.calculateForbesRank(manager.totalNetWorth);
    final doneAch = manager.achievementManager.achievements
        .where((a) => a.isCompleted)
        .length;
    final hiredCount = manager.executivePool.hiredExecutives.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Patron Profile Header Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: AppTheme.surfaceCard(context, radius: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cs.primaryContainer,
                    ),
                    child: Icon(manager.wealthLevel.badgeIcon,
                        color: cs.onPrimaryContainer, size: 17),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showEditProfileDialog(manager),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${manager.playerName} • ${manager.holdingName}',
                              maxLines: 2,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Icon(Icons.edit_rounded,
                              size: 13, color: cs.primary),
                          if (manager.streakState.hasVIPBadge) ...[
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: app.warning.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'VIP',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: app.warning,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    flex: 0,
                    child: GestureDetector(
                      onTap: () => _openSheet(const DailyStreakModal()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: app.warning.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.local_fire_department_rounded,
                                size: 12.5, color: app.warning),
                            const SizedBox(width: 3),
                            Text(
                              '${manager.streakState.currentStreakCount} Gün',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: app.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Sv. ${manager.wealthLevel.level} • ${manager.wealthLevel.title}',
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _miniProfilePill(
                    context,
                    icon: Icons.emoji_events_rounded,
                    color: app.warning,
                    label: 'Başarımlar ($doneAch)',
                    onTap: () => _openSheet(const AchievementsModal()),
                  ),
                  const SizedBox(width: 6),
                  _miniProfilePill(
                    context,
                    icon: Icons.groups_rounded,
                    color: app.accentPurple,
                    label: 'Yönetim ($hiredCount)',
                    onTap: () => _openSheet(const ExecutiveBoardModal()),
                  ),
                  const SizedBox(width: 6),
                  _miniProfilePill(
                    context,
                    icon: Icons.account_balance_rounded,
                    color: ratingColor,
                    label: 'Findeks: ${manager.bankState.creditScore}',
                    onTap: () => _openSheet(const BankLoanModal()),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2. Forbes 100 & Lüks Koleksiyon 2-Column Bar (IntrinsicHeight, no fixed height)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _openSheet(const ForbesLeaderboardModal()),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 50),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 14,
                      borderColor: app.warning.withValues(alpha: 0.3),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: app.warning.withValues(alpha: 0.14),
                          ),
                          child: Icon(Icons.emoji_events_rounded,
                              color: app.warning, size: 15),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Forbes 100',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: app.warning,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '#$myRank Sıra',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 15, color: cs.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => _openSheet(const LuxuryCatalogModal()),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 50),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 14,
                      borderColor: app.info.withValues(alpha: 0.3),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: app.info.withValues(alpha: 0.14),
                          ),
                          child: Icon(Icons.diamond_rounded,
                              color: app.info, size: 15),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Lüks Yaşam',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: app.info,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${manager.luxuryState.purchasedCount}/6 Varlık',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 15, color: cs.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Kart (Profil sekmesinde de kompakt dikdörtgen)
        ModernFintechCard(
          netWorth: manager.totalNetWorth,
          cash: manager.playerCash,
          cashNotifier: manager.cashNotifier,
          netWorthNotifier: manager.netWorthNotifier,
          portfolioValue: manager.realFinancialPortfolioValue,
          level: manager.wealthLevel,
          transactionBadge: manager.lastTransactionBadge,
          customSkin: manager.activeCustomSkin,
          isCompact: true,
          onTap: () => _openSheet(const AchievementsModal()),
        ),
        const SizedBox(height: 12),

        // 4. Halka Arz (IPO / Prestij)
        _buildIpoCard(context, manager),
        const SizedBox(height: 12),

        // 5. Servet Dağılımı & Gelir/Gider Bilançosu
        _buildWealthBreakdownCard(context, manager),
        const SizedBox(height: 12),

        // 6. Kariyer İstatistikleri
        _buildCareerStatsCard(context, manager),
        const SizedBox(height: 12),

        // 7. Portföy Özeti
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: AppTheme.surfaceCard(context, radius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PORTFÖY ÖZETİ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              if (ownedEntries.isEmpty)
                Text(
                  'Henüz borsa veya döviz varlığınız yok. Piyasa sekmesinden alım yapabilirsiniz.',
                  style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                )
              else
                ...ownedEntries.map((e) {
                  final asset = e.key;
                  final qty = e.value;
                  final price = manager.assetStates[asset]?.currentPrice ??
                      asset.initialPrice;
                  final totalVal = price * qty;
                  final pl = manager.getUnrealizedPL(asset);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Icon(asset.icon, size: 18, color: app.info),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                asset.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                Formatters.formatQuantity(qty),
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
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  Formatters.formatCurrency(totalVal),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ),
                              if (pl != null)
                                Text(
                                  '${pl.profitPercentage >= 0 ? '+' : ''}${pl.profitPercentage.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: pl.profitAmount >= 0
                                        ? app.positive
                                        : app.negative,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniProfilePill(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    final cs = context.colorScheme;
    return Expanded(
      child: Material(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 13, color: color),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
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

  Widget _buildMaterialBottomBar(
      BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final isRe = manager.isRealEstateNavMode;

    final items = [
      (
        label: 'Piyasa',
        icon: Icons.trending_up_rounded,
        selectedIcon: Icons.trending_up_rounded,
        hasSwapBadge: false,
      ),
      (
        label: isRe ? 'Emlak' : 'Galeri',
        icon: isRe ? Icons.real_estate_agent_outlined : Icons.diamond_outlined,
        selectedIcon:
            isRe ? Icons.real_estate_agent_rounded : Icons.diamond_rounded,
        hasSwapBadge: true,
      ),
      (
        label: 'Kazanç',
        icon: Icons.touch_app_outlined,
        selectedIcon: Icons.touch_app_rounded,
        hasSwapBadge: false,
      ),
      (
        label: 'İşletme',
        icon: Icons.business_center_outlined,
        selectedIcon: Icons.business_center_rounded,
        hasSwapBadge: false,
      ),
      (
        label: 'Profil',
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        hasSwapBadge: false,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        border: Border(
          top: BorderSide(color: cs.outlineVariant, width: 0.8),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: List.generate(items.length, (idx) {
              final item = items[idx];
              final selected = _selectedTab == idx;
              return Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      if (idx == 1 && _selectedTab == 1) {
                        _toggleGalleryRealEstateMode(manager);
                      } else {
                        _switchTab(idx);
                      }
                    },
                    onLongPress: idx == 1
                        ? () => _toggleGalleryRealEstateMode(
                              manager,
                              switchToTabIfNeeded: true,
                            )
                        : null,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 54,
                              height: 30,
                              decoration: BoxDecoration(
                                color: selected
                                    ? cs.primary.withValues(
                                        alpha: Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? 0.18
                                            : 0.14,
                                      )
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Icon(
                                selected ? item.selectedIcon : item.icon,
                                size: 22,
                                color: selected
                                    ? cs.primary
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                            if (item.hasSwapBadge)
                              Positioned(
                                top: -2,
                                right: 2,
                                child: Container(
                                  width: 15,
                                  height: 15,
                                  decoration: BoxDecoration(
                                    color: cs.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: cs.surfaceContainer,
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.swap_horiz_rounded,
                                    size: 10,
                                    color: cs.onPrimary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.label,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected
                                    ? cs.primary
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelUpBanner(BuildContext context, WealthLevel lvl) {
    return _buildNoticeBanner(
      context,
      'SEVİYE ATLADIN! Sv. ${lvl.level} • ${lvl.title} (${lvl.perkDescription})',
      lvl.badgeIcon,
      context.appColors.warning,
    );
  }

  Widget _buildNoticeBanner(
      BuildContext context, String text, IconData icon, Color color) {
    final cs = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: AppTheme.surfaceCard(
        context,
        radius: 16,
        borderColor: color.withValues(alpha: 0.65),
        backgroundColor: cs.surfaceContainerHigh,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showOfflineDialog(EconomyManager manager, OfflineEarningsReport rep) {
    final cs = context.colorScheme;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Hoş Geldin Patron!'),
        content: Text(
          'Yokluğunda (${rep.formattedElapsedTime}) ${rep.activeBusinessesCount} işletmen senin için ${Formatters.formatCurrency(rep.totalEarned)} ciro üretti!',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () {
              manager.dismissOfflineEarnings();
              Navigator.pop(context);
            },
            child: const Text('Kapat'),
          ),
          ElevatedButton(
            onPressed: () {
              manager.claimOfflineEarnings();
              Navigator.pop(context);
            },
            child: const Text('Kasaya Aktar'),
          ),
        ],
      ),
    );
  }

  void _showParodyFeedModal(EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surfaceContainerLow,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Piyasa & Sosyal Medya Akışı',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      manager.triggerRandomNews();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.bolt_rounded, size: 16),
                    label: const Text('Yeni Haber'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: manager.parodyFeedHistory.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final post = manager.parodyFeedHistory[idx];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: AppTheme.surfaceCard(context, radius: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${post.authorName} (${post.handle})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            post.content,
                            style: TextStyle(
                                fontSize: 12.5, color: cs.onSurfaceVariant),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            post.impactSummary,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: app.warning,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLevelGuideModal(EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;
    final tiers = WealthLevel.allTiers;

    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surfaceContainerLow,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.9,
          builder: (_, ctrl) => ListView.builder(
            controller: ctrl,
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
            itemCount: tiers.length + 1,
            itemBuilder: (_, idx) {
              if (idx == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Servet Seviyeleri & Kart Temaları',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                );
              }
              final tier = tiers[idx - 1];
              final tierColor =
                  app.adaptiveAccent(tier.themeAccentColor, brightness);
              final unlocked = manager.totalNetWorth >= tier.minThreshold;
              final isCurrent = manager.wealthLevel.level == tier.level;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: AppTheme.surfaceCard(
                  context,
                  radius: 14,
                  backgroundColor: isCurrent
                      ? tierColor.withValues(alpha: 0.12)
                      : cs.surfaceContainer,
                  borderColor: isCurrent ? tierColor : cs.outlineVariant,
                ),
                child: Row(
                  children: [
                    Icon(
                      tier.badgeIcon,
                      color: unlocked
                          ? tierColor
                          : cs.onSurfaceVariant.withValues(alpha: 0.45),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sv. ${tier.level} • ${tier.title}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: unlocked
                                  ? cs.onSurface
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '${Formatters.formatShort(tier.minThreshold)} • ${tier.perkDescription}',
                            style: TextStyle(
                                fontSize: 11.5, color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    if (isCurrent)
                      Icon(Icons.check_circle_rounded,
                          color: app.positive, size: 18),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showSettingsDialog(EconomyManager manager) {
    _openSheet(const SettingsSheet(), heightFactor: 0.90);
  }

  Widget _buildIpoCard(BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final req = manager.nextIpoRequirement;
    final prog = (manager.totalNetWorth / math.max(1.0, req)).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: AppTheme.surfaceCard(
        context,
        radius: 16,
        borderColor: app.accentPurple.withValues(alpha: 0.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.rocket_launch_rounded,
                  size: 18, color: app.accentPurple),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Halka Arz #${manager.ipoCount + 1}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: app.accentPurple.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Çarpan: ${manager.ipoMultiplier.toStringAsFixed(2)}x',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: app.accentPurple,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Şirketi halka arz ederek kalıcı +%35 tıklama ve işletme cirosu bonusu kazan.',
            style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: prog,
              minHeight: 5,
              backgroundColor: cs.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation(
                manager.canPerformIpo ? app.positive : app.accentPurple,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Hedef: ${Formatters.formatShort(req)} (%${(prog * 100).round()})',
                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                ),
              ),
              ElevatedButton(
                onPressed: manager.canPerformIpo
                    ? () => _showIpoConfirmDialog(manager)
                    : null,
                child: const Text('Halka Arz Et'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWealthBreakdownCard(
      BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final cash = manager.playerCash;
    final stocks = manager.realFinancialPortfolioValue;
    final showroom = manager.clickerState.showroomState.totalShowroomValue;
    final realEstate = manager.totalRealEstateValue;
    final luxury = manager.luxuryState.totalLuxuryAssetValue;
    final total = math.max(1.0, cash + stocks + showroom + realEstate + luxury);

    final items = [
      (label: 'Nakit', value: cash, color: app.positive),
      (label: 'Borsa', value: stocks, color: app.info),
      (label: 'Galeri', value: showroom, color: app.accentPurple),
      (label: 'Emlak', value: realEstate, color: app.accentNavy),
      (label: 'Lüks', value: luxury, color: app.warning),
    ];

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: AppTheme.surfaceCard(context, radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SERVET DAĞILIMI & BİLANÇO',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 10,
              child: Row(
                children: items.map((it) {
                  final flexVal = math.max(1, ((it.value / total) * 1000).round());
                  return Expanded(
                    flex: flexVal,
                    child: Container(color: it.color),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: items.map((it) {
              final pct = ((it.value / total) * 100).round();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: it.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${it.label}: ${Formatters.formatShort(it.value)} (%$pct)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          Divider(color: cs.outlineVariant, height: 18),
          Row(
            children: [
              Expanded(
                child: _balanceMetric(
                  context,
                  'Saatlik Gelir',
                  '+${Formatters.formatShort(manager.effectivePassiveIncomePerHour)}',
                  app.positive,
                ),
              ),
              Expanded(
                child: _balanceMetric(
                  context,
                  'Aylık Maaş',
                  '-${Formatters.formatShort(manager.executivePool.totalMonthlySalaries)}',
                  app.warning,
                ),
              ),
              Expanded(
                child: _balanceMetric(
                  context,
                  'Aylık Taksit',
                  '-${Formatters.formatShort(manager.bankState.totalMonthlyDebtObligation)}',
                  app.negative,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _balanceMetric(
      BuildContext context, String label, String value, Color color) {
    final cs = context.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCareerStatsCard(
      BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: AppTheme.surfaceCard(context, radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'KARİYER İSTATİSTİKLERİ',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _statBox(context, 'Toplam Dokunuş',
                    '${manager.totalTapsCount}'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statBox(context, 'Tıklama Kazancı',
                    Formatters.formatShort(manager.totalTapEarnings)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _statBox(context, 'Borsa İşlemi',
                    '${manager.totalTradesCount} Adet'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statBox(context, 'Toplam Hacim',
                    Formatters.formatShort(manager.totalTradeVolume)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBox(BuildContext context, String label, String value) {
    final cs = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(EconomyManager manager) {
    final nameCtrl = TextEditingController(text: manager.playerName);
    final holdingCtrl = TextEditingController(text: manager.holdingName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Patron & Holding Kimliği'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Patron Adı',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: holdingCtrl,
              decoration: const InputDecoration(
                labelText: 'Holding Adı',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () {
              manager.setProfileIdentity(
                newPlayerName: nameCtrl.text,
                newHoldingName: holdingCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _showIpoConfirmDialog(EconomyManager manager) {
    final cs = context.colorScheme;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Halka Arz (IPO) Onayı'),
        content: Text(
          'Holdingini halka arz ettiğinde nakit, işletmeler ve borsa portföyün sıfırlanır; ancak kalıcı gelir çarpanın ${(manager.ipoMultiplier + 0.35).toStringAsFixed(2)}x seviyesine çıkar ve kart kaplamaların korunur.',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () {
              final res = manager.performIpo();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(res.message)),
              );
            },
            child: const Text('Halka Arz Et'),
          ),
        ],
      ),
    );
  }

  void _showLimitOrderDialog(
    EconomyManager manager,
    AssetType asset,
    AssetState state,
  ) {
    bool isBuy = true;
    final priceCtrl = TextEditingController(
      text: state.currentPrice.toStringAsFixed(2),
    );
    final qtyCtrl = TextEditingController(
      text: _tradeMultiplier.toInt().toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dlgCtx, setDlgState) {
          return AlertDialog(
            title: Text('${asset.displayName.split(' ').first} • Limit Emir'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Limit Al')),
                      ButtonSegment(value: false, label: Text('Limit Sat')),
                    ],
                    selected: {isBuy},
                    onSelectionChanged: (s) =>
                        setDlgState(() => isBuy = s.first),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText:
                          'Hedef Fiyat (Şu an: ${Formatters.formatPrice(state.currentPrice)})',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: qtyCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Miktar',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dlgCtx),
                child: const Text('Vazgeç'),
              ),
              ElevatedButton(
                onPressed: () {
                  final target =
                      double.tryParse(priceCtrl.text.replaceAll(',', '.')) ??
                          0.0;
                  final qty =
                      double.tryParse(qtyCtrl.text.replaceAll(',', '.')) ?? 0.0;
                  final res = manager.placeLimitOrder(
                    asset: asset,
                    isBuy: isBuy,
                    targetPrice: target,
                    quantity: qty,
                  );
                  Navigator.pop(dlgCtx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res.message)),
                  );
                },
                child: const Text('Emir Ver'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showActiveLimitOrdersModal(EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surfaceContainerLow,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Consumer<EconomyManager>(
        builder: (ctx, mgr, __) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Aktif Limit Emirler (${mgr.limitOrders.length})',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (mgr.limitOrders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Henüz açık limit emrin yok. Herhangi bir varlığı açıp "Hedef Fiyat / Limit Emir Oluştur" ile emir verebilirsin.',
                      style: TextStyle(
                          fontSize: 12.5, color: cs.onSurfaceVariant),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: mgr.limitOrders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final o = mgr.limitOrders[i];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: AppTheme.surfaceCard(ctx, radius: 14),
                          child: Row(
                            children: [
                              Icon(
                                o.asset.icon,
                                color: o.isBuy ? app.positive : app.negative,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${o.isBuy ? 'AL' : 'SAT'} • ${o.asset.displayName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    Text(
                                      'Miktar: ${Formatters.formatQuantity(o.quantity)} • Hedef: ${Formatters.formatPrice(o.targetPrice)}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => mgr.cancelLimitOrder(o.id),
                                icon: Icon(Icons.delete_outline_rounded,
                                    color: app.negative),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showActivityLogModal(EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surfaceContainerLow,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.78,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'İşlem Geçmişi & Bildirimler',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              if (manager.activityLog.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Henüz kayıtlı işlem yok. Borsa, işletme veya banka işlemlerin burada listelenir.',
                    style:
                        TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: manager.activityLog.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final entry = manager.activityLog[idx];
                      final color =
                          entry.isPositive ? app.positive : app.negative;
                      return Container(
                        padding: const EdgeInsets.all(11),
                        decoration: AppTheme.surfaceCard(context, radius: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(entry.category.icon,
                                  size: 17, color: color),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '${entry.formattedTime} • ${entry.subtitle}',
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
                            const SizedBox(width: 8),
                            Text(
                              '${entry.isPositive ? '+' : '-'}${Formatters.formatShort(entry.amount)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  String _formatSavedTime(DateTime? dt) {
    if (dt == null) return 'Otomatik kayıt aktif';
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return 'Son kayıt: $h:$m:$s';
  }

  void _showSnack(BuildContext context, String msg, {bool isError = false}) {
    final cs = context.colorScheme;
    final app = context.appColors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? cs.error : app.positive,
          content: Text(
            msg,
            style: TextStyle(
              color: isError ? cs.onError : Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  void _openImportDialog(BuildContext context, EconomyManager mgr) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dlgCtx) {
        final cs = dlgCtx.colorScheme;
        return AlertDialog(
          title: const Text('Kayıt Yedeği Yükle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daha önce kopyaladığın JSON kayıt kodunu aşağıya yapıştır.',
                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                maxLines: 4,
                minLines: 3,
                decoration: InputDecoration(
                  hintText: '{"playerCash": ...}',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dlgCtx),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () async {
                final res = await mgr.importSaveJson(ctrl.text);
                if (!dlgCtx.mounted) return;
                Navigator.pop(dlgCtx);
                if (context.mounted) {
                  _showSnack(context, res.message, isError: !res.success);
                }
              },
              child: const Text('Yükle'),
            ),
          ],
        );
      },
    ).whenComplete(ctrl.dispose);
  }

  void _confirmResetDialog(BuildContext context, EconomyManager mgr) {
    final cs = context.colorScheme;
    final app = context.appColors;
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('Tüm İlerleme Silinsin mi?'),
        content: Text(
          'Nakit bakiye, işletmeler, araçlar, gayrimenkuller ve IPO çarpanın sıfırlanacak. Bu işlem geri alınamaz.',
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgCtx),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: app.negative,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              mgr.resetGame();
              Navigator.pop(dlgCtx);
              Navigator.pop(context);
            },
            child: const Text('Evet, Sıfırla'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return Consumer<EconomyManager>(
      builder: (context, mgr, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Üst Başlık
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.settings_rounded,
                        color: cs.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ayarlar & Sistem',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                        Text(
                          _formatSavedTime(mgr.lastSavedAt),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 1. Görünüm & Deneyim
              _sectionTitle(context, 'GÖRÜNÜM & DENEYİM'),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(context, radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tema Modu',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_rounded, size: 16),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Sistem'),
                            ),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded, size: 16),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Açık'),
                            ),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded, size: 16),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Koyu'),
                            ),
                          ),
                        ],
                        selected: {mgr.themeMode},
                        onSelectionChanged: (sel) {
                          if (sel.isNotEmpty) mgr.setThemeMode(sel.first);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Divider(color: cs.outlineVariant),
                    _switchTile(
                      context,
                      title: 'Titreşim (Haptic)',
                      subtitle: 'Dokun & Kazan ve işlem geri bildirimleri',
                      value: mgr.hapticEnabled,
                      onChanged: (val) => mgr.setHapticEnabled(val),
                    ),
                    Divider(color: cs.outlineVariant),
                    _switchTile(
                      context,
                      title: 'Ses Efektleri (Kasa / Satış)',
                      subtitle:
                          'Dokunma, alım, satışta dolar/kasa sesi, seviye & slot sesleri',
                      value: mgr.soundEnabled,
                      onChanged: (val) => mgr.setSoundEnabled(val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Bildirimler & Bildirim Sesi
              _sectionTitle(context, 'BİLDİRİMLER & SES'),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(context, radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _switchTile(
                      context,
                      title: 'Oyun Bildirimleri',
                      subtitle:
                          'İnşaat, restorasyon, kasa ve günlük seri hatırlatıcıları',
                      value: mgr.notificationsEnabled,
                      onChanged: (val) => mgr.setNotificationsEnabled(val),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Bildirim Sesi (Android & iOS)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<NotificationSoundOption>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment<NotificationSoundOption>(
                            value: NotificationSoundOption.vaultChime,
                            icon: Icon(Icons.savings_rounded, size: 15),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Kasa Çanı'),
                            ),
                          ),
                          ButtonSegment<NotificationSoundOption>(
                            value: NotificationSoundOption.vipBell,
                            icon: Icon(Icons.notifications_active_rounded,
                                size: 15),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('VIP Zil'),
                            ),
                          ),
                          ButtonSegment<NotificationSoundOption>(
                            value: NotificationSoundOption.systemDefault,
                            icon: Icon(Icons.tune_rounded, size: 15),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Sistem'),
                            ),
                          ),
                        ],
                        selected: {mgr.notificationSound},
                        onSelectionChanged: mgr.notificationsEnabled
                            ? (sel) {
                                if (sel.isNotEmpty) {
                                  mgr.setNotificationSound(sel.first);
                                }
                              }
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: mgr.notificationsEnabled
                            ? () async {
                                await mgr.sendTestNotification();
                                if (context.mounted) {
                                  _showSnack(
                                    context,
                                    'Test bildirimi gönderildi (${mgr.notificationSound.label}).',
                                  );
                                }
                              }
                            : null,
                        icon: const Icon(Icons.campaign_rounded, size: 17),
                        label: const Text('Test Bildirimi Gönder'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Navigasyon & Rehber
              _sectionTitle(context, 'NAVİGASYON & KISAYOL'),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(context, radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2. Alt Sekme Aktif Görünümü',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment<bool>(
                            value: false,
                            icon: Icon(Icons.diamond_rounded, size: 16),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Galeri'),
                            ),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            icon:
                                Icon(Icons.real_estate_agent_rounded, size: 16),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Emlak'),
                            ),
                          ),
                        ],
                        selected: {mgr.isRealEstateNavMode},
                        onSelectionChanged: (sel) {
                          if (sel.isNotEmpty) {
                            mgr.setRealEstateNavMode(sel.first);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          mgr.resetStarterTutorial();
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.school_rounded, size: 17),
                        label: const Text('Başlangıç Rehberini Göster (4 Adım)'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3. Profil & Kayıt Yedeği
              _sectionTitle(context, 'PROFİL & KAYIT YEDEĞİ'),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(context, radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${mgr.playerName} • ${mgr.holdingName}',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Halka Arz Çarpanı: x${mgr.ipoMultiplier.toStringAsFixed(2)} • ${mgr.clickerState.businesses.where((b) => b.isUnlocked).length} Aktif İşletme • ${mgr.realEstateState.totalOwnedUnits} Mülk',
                      style:
                          TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final jsonStr = mgr.exportSaveJson();
                            await Clipboard.setData(
                                ClipboardData(text: jsonStr));
                            if (context.mounted) {
                              _showSnack(
                                  context, 'Kayıt yedeği panoya kopyalandı.');
                            }
                          },
                          icon: const Icon(Icons.copy_all_rounded, size: 16),
                          label: const Text('Yedeği Kopyala'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _openImportDialog(context, mgr),
                          icon: const Icon(Icons.download_rounded, size: 16),
                          label: const Text('Yedek Yükle'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 4. Tehlikeli Bölge
              _sectionTitle(context, 'TEHLİKELİ BÖLGE'),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(
                  context,
                  radius: 16,
                  backgroundColor: app.negative.withValues(alpha: 0.06),
                  borderColor: app.negative.withValues(alpha: 0.35),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Tüm oyun ilerlemesini temizleyip sıfırdan başlamak için aşağıdaki butonu kullanabilirsin.',
                      style:
                          TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: app.negative,
                        side: BorderSide(
                            color: app.negative.withValues(alpha: 0.55)),
                      ),
                      onPressed: () => _confirmResetDialog(context, mgr),
                      icon: const Icon(Icons.delete_forever_rounded, size: 18),
                      label: const Text('Oyunu Sıfırla'),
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

  Widget _switchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final cs = context.colorScheme;
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.7,
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

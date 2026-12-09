import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/asset_type.dart';
import '../models/business_models.dart';
import '../models/market_news_event.dart';
import '../models/wealth_level.dart';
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

enum _BusinessSortOption {
  defaultOrder('Varsayılan', Icons.format_list_numbered_rounded),
  highestIncome('En Çok Kazandıran', Icons.trending_up_rounded),
  byLevel('Seviyeye Göre', Icons.star_rounded);

  final String title;
  final IconData icon;
  const _BusinessSortOption(this.title, this.icon);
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
    _scrollController.dispose();
    super.dispose();
  }

  String get _tabTitle {
    switch (_selectedTab) {
      case 0:
        return 'Canlı Piyasalar';
      case 1:
        return 'Oto Galeri & Lüks';
      case 2:
        return 'Hızlı Sermaye';
      case 3:
        return 'Holding & İşletme';
      case 4:
        return 'Patron Profili';
      default:
        return 'Ekonomi';
    }
  }

  String get _tabSubtitle {
    switch (_selectedTab) {
      case 0:
        return 'Döviz, Hisse ve Yatırım Fonları';
      case 1:
        return 'Vitrin, Müzayede & Lüks Varlıklar';
      case 2:
        return 'Dokunmatik Terminal & VIP Merkez';
      case 3:
        return '16 Aşamalı Şirket ve Şube Ağı';
      case 4:
        return 'Forbes Sıralaması & Portföy Özeti';
      default:
        return '';
    }
  }

  void _switchTab(int index) {
    HapticFeedback.selectionClick();
    setState(() => _selectedTab = index);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _openSheet(Widget child) {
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
      builder: (_) => FractionallySizedBox(heightFactor: 0.90, child: child),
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
          bottomNavigationBar: _buildMaterialBottomBar(context),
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
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                        child: Column(
                          children: [
                            if (_selectedTab != 4) ...[
                              if (_selectedTab == 2) ...[
                                _buildMinimalLevelBar(context, manager),
                                const SizedBox(height: 8),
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
                                isCompact: _selectedTab == 0 ||
                                    _selectedTab == 1 ||
                                    _selectedTab == 3,
                                onTap: () => _openSheet(const AchievementsModal()),
                              ),
                              const SizedBox(height: 8),
                            ],
                            _buildInGameCalendarBar(context, manager),
                            const SizedBox(height: 10),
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tabTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: cs.onSurface,
                  ),
                ),
                Text(
                  _tabSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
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
                const SizedBox(width: 6),
                _circleNavBtn(
                  context,
                  icon: Icons.settings_rounded,
                  color: cs.onSurfaceVariant,
                  tooltip: 'Ayarlar',
                  onTap: () => _showSettingsDialog(manager),
                ),
                const SizedBox(width: 6),
                Material(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      if (running) {
                        manager.stopEngine();
                      } else {
                        manager.startEngine();
                      }
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (running ? app.positive : app.warning)
                              .withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: running ? app.positive : app.warning,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            running ? 'CANLI' : 'DURDU',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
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
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Icon(icon, size: 16, color: color),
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
        final prog = lvl.progress(liveWorth);
        final remaining = lvl.remaining(liveWorth);

        return Material(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => _showLevelGuideModal(manager),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(lvl.badgeIcon, size: 16, color: lvlColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Sv. ${lvl.level} • ${lvl.title}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              flex: 0,
                              child: Text(
                                '${Formatters.formatShort(remaining)} kaldı',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: prog,
                            minHeight: 4,
                            backgroundColor: cs.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation(lvlColor),
                          ),
                        ),
                      ],
                    ),
                  ),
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
        const SizedBox(height: 14),
        _buildVipTycoonOperationsHub(context, manager),
        const SizedBox(height: 12),
        if (post != null) _buildLatestParodyNewsCard(context, manager, post),
      ],
    );
  }

  Widget _buildVipTycoonOperationsHub(
      BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;
    final bank = manager.bankState;
    final ratingColor = app.adaptiveAccent(bank.rating.color, brightness);
    final completed = manager.achievementManager.achievements
        .where((a) => a.isCompleted)
        .length;
    final total = manager.achievementManager.achievements.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.auto_awesome_rounded, size: 14, color: app.warning),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'VIP TYCOON & FİNTEK MERKEZİ',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'VIP Masası',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 1. Banka & Krediler
        GestureDetector(
          onTap: () => _openSheet(const BankLoanModal()),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.surfaceCard(
              context,
              radius: 18,
              borderColor: app.accentNavy.withValues(alpha: 0.25),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: app.accentNavy.withValues(alpha: 0.14),
                  ),
                  child: Icon(Icons.account_balance_rounded,
                      color: app.accentNavy, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Banka & Krediler',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            flex: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: ratingColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Findeks: ${bank.creditScore}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: ratingColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Findeks Kredi Notu, Taksitler & Kaldıraçlı Borçlanma',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 2. Yönetim Kurulu & Risk Odası (2 Sütun)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _openSheet(const ExecutiveBoardModal()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 11),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 16,
                      borderColor: app.accentPurple.withValues(alpha: 0.25),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: app.accentPurple.withValues(alpha: 0.14),
                          ),
                          child: Icon(Icons.groups_rounded,
                              color: app.accentPurple, size: 18),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'YÖNETİM KURULU',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  color: app.accentPurple,
                                ),
                              ),
                              Text(
                                'C-Level Menajer',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                '${manager.executivePool.hiredExecutives.length} Yönetici',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 10, color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => _openSheet(const CasinoModal()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 11),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 16,
                      borderColor: app.negative.withValues(alpha: 0.25),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: app.negative.withValues(alpha: 0.14),
                          ),
                          child: Icon(Icons.casino_rounded,
                              color: app.negative, size: 18),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'RİSK ODASI',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  color: app.negative,
                                ),
                              ),
                              Text(
                                'Borsa Slot & 2x',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                'Şans & Kaldıraç',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 10, color: cs.onSurfaceVariant),
                              ),
                            ],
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
        const SizedBox(height: 10),

        // 3. Kariyer Başarımları & Kart Kasası
        GestureDetector(
          onTap: () => _openSheet(const AchievementsModal()),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.surfaceCard(
              context,
              radius: 16,
              borderColor: app.warning.withValues(alpha: 0.25),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: app.warning.withValues(alpha: 0.14),
                  ),
                  child: Icon(Icons.emoji_events_rounded,
                      color: app.warning, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Kariyer Başarımları & Kart Kasası',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: app.warning.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$completed/$total',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: app.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '3D Kart Kaplamalarını Açın ve Prestij Ödülleri Kazanın',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 10.5, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShowroomAndLuxurySection(
      BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final showroom = manager.clickerState.showroomState;

    return Column(
      children: [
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
                        'Oto Galeri & Lüks Showroom',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Vitrin: ${showroom.displayedCars.length} Araç • Değer: ${Formatters.formatShort(showroom.totalShowroomValue)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11.5, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => _openSheet(const LuxuryCatalogModal()),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: AppTheme.surfaceCard(
              context,
              radius: 16,
              borderColor: app.warning.withValues(alpha: 0.35),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: app.warning.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.diamond_rounded,
                      size: 22, color: app.warning),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lüks Patron Varlıkları (Jet, Yat, Ada)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sahip Olunan: ${manager.luxuryState.purchasedCount}/6 • Prestij: ${manager.luxuryState.totalPrestigeScore}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11.5, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ],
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
        // 1. Holding Header Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: AppTheme.surfaceCard(context, radius: 18),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: app.accentPurple.withValues(alpha: 0.14),
                    ),
                    child: Icon(Icons.apartment_rounded,
                        color: app.accentPurple, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HOLDİNG & İŞLETMELERİM',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: cs.onSurface,
                          ),
                        ),
                        Text(
                          '$activeCount / 16 Aktif Şirket & Şube Ağı',
                          maxLines: 1,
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
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 145),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: app.positive.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '₺${Formatters.formatIncome(hourlyTotal)}/saat',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: app.positive,
                                ),
                              ),
                            ),
                            Text(
                              'Saatlik Net Ciro',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 8.5, color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(color: cs.outlineVariant, height: 1),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today_rounded,
                      size: 12, color: app.accentPurple),
                  const SizedBox(width: 4),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Günlük (12 Sa): ₺${Formatters.formatIncome(hourlyTotal * 12)}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.shield_rounded, size: 12, color: app.warning),
                  const SizedBox(width: 4),
                  Flexible(
                    flex: 0,
                    child: Text(
                      '12 Saat Çevrimdışı',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 10, color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2. Banka Banner
        _buildBankBanner(context, manager),
        const SizedBox(height: 12),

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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

  Widget _buildBankBanner(BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;
    final bank = manager.bankState;
    final ratingColor = app.adaptiveAccent(bank.rating.color, brightness);

    return GestureDetector(
      onTap: () => _openSheet(const BankLoanModal()),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppTheme.surfaceCard(
          context,
          radius: 16,
          borderColor: app.accentNavy.withValues(alpha: 0.25),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: app.accentNavy.withValues(alpha: 0.14),
              ),
              child: Icon(Icons.account_balance_rounded,
                  size: 18, color: app.accentNavy),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Banka & Kredi Finansmanı',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        flex: 0,
                        child: Text(
                          'Findeks: ${bank.creditScore}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: ratingColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'KOBİ Kredisi, Kaldıraçlı Büyüme & Sendikasyon',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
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
        padding: const EdgeInsets.all(14),
        decoration: AppTheme.surfaceCard(
          context,
          radius: 18,
          borderColor: app.info.withValues(alpha: 0.28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: app.info.withValues(alpha: 0.14),
                  child: Icon(post.avatarIcon, size: 16, color: app.info),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        '${post.handle} • ${post.roleBadge}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 10.5, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'HABER AKIŞI ›',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: app.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              post.content,
              style: TextStyle(fontSize: 12.5, color: cs.onSurface),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: app.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                post.impactSummary,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: app.warning,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiquidMarketsSection(
      BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    final brightness = Theme.of(context).brightness;
    final trendColor =
        context.appColors.adaptiveAccent(manager.activeTrend.color, brightness);

    final assetsInCat = _selectedMarketCategory == null
        ? <AssetType>[]
        : AssetType.values
            .where((a) => a.category == _selectedMarketCategory)
            .toList();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: AppTheme.surfaceCard(
            context,
            radius: 16,
            borderColor: trendColor.withValues(alpha: 0.35),
          ),
          child: Row(
            children: [
              Icon(manager.activeTrend.icon, size: 22, color: trendColor),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PİYASA TRENDİ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      manager.activeTrend.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.timer_rounded,
                        size: 13, color: cs.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      '${manager.trendRemainingSeconds}s',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _buildBankBanner(context, manager),
        const SizedBox(height: 12),

        Row(
          children: AssetCategory.values.map((cat) {
            final isSelected = _selectedMarketCategory == cat;
            final count =
                AssetType.values.where((a) => a.category == cat).length;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _selectedMarketCategory = isSelected ? null : cat;
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(
                      right: cat == AssetCategory.fund ? 0 : 8),
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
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

        if (_selectedMarketCategory != null) ...[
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
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cs.primaryContainer,
                    ),
                    child: Icon(manager.wealthLevel.badgeIcon,
                        color: cs.onPrimaryContainer, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'HOLDİNG PATRONU & CEO',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  color: cs.primary,
                                ),
                              ),
                            ),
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
                        Text(
                          'Sv. ${manager.wealthLevel.level} • ${manager.wealthLevel.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    flex: 0,
                    child: GestureDetector(
                      onTap: () => _openSheet(const DailyStreakModal()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: app.warning.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.local_fire_department_rounded,
                                size: 13, color: app.warning),
                            const SizedBox(width: 3),
                            Text(
                              '${manager.streakState.currentStreakCount} Gün',
                              style: TextStyle(
                                fontSize: 10.5,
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
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 14,
                      borderColor: app.warning.withValues(alpha: 0.3),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: app.warning.withValues(alpha: 0.14),
                          ),
                          child: Icon(Icons.emoji_events_rounded,
                              color: app.warning, size: 17),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FORBES 100',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  color: app.warning,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '#$myRank Sıralama',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 16, color: cs.onSurfaceVariant),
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
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 14,
                      borderColor: app.info.withValues(alpha: 0.3),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: app.info.withValues(alpha: 0.14),
                          ),
                          child: Icon(Icons.diamond_rounded,
                              color: app.info, size: 17),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LÜKS YAŞAM',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  color: app.info,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${manager.luxuryState.purchasedCount}/6 Varlık',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 16, color: cs.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Kart
        ModernFintechCard(
          netWorth: manager.totalNetWorth,
          cash: manager.playerCash,
          cashNotifier: manager.cashNotifier,
          netWorthNotifier: manager.netWorthNotifier,
          portfolioValue: manager.realFinancialPortfolioValue,
          level: manager.wealthLevel,
          transactionBadge: manager.lastTransactionBadge,
          customSkin: manager.activeCustomSkin,
          onTap: () => _openSheet(const AchievementsModal()),
        ),
        const SizedBox(height: 14),

        // 4. Portföy Özeti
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

  Widget _buildMaterialBottomBar(BuildContext context) {
    final cs = context.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        border: Border(
          top: BorderSide(color: cs.outlineVariant, width: 0.8),
        ),
      ),
      child: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: _switchTab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 62,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.trending_up_rounded),
            label: 'Piyasa',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car_rounded),
            label: 'Galeri',
          ),
          NavigationDestination(
            icon: Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app_rounded),
            label: 'Kazanç',
          ),
          NavigationDestination(
            icon: Icon(Icons.business_center_outlined),
            selectedIcon: Icon(Icons.business_center_rounded),
            label: 'İşletme',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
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
    showDialog(
      context: context,
      builder: (_) => Consumer<EconomyManager>(
        builder: (ctx, mgr, __) {
          final cs = ctx.colorScheme;
          final app = ctx.appColors;
          return AlertDialog(
            title: const Text('Ayarlar'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Görünüm & Tema',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurfaceVariant,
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
                          label: Text('Sistem', overflow: TextOverflow.ellipsis),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 16),
                          label: Text('Açık', overflow: TextOverflow.ellipsis),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 16),
                          label: Text('Koyu', overflow: TextOverflow.ellipsis),
                        ),
                      ],
                      selected: {mgr.themeMode},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          mgr.setThemeMode(selection.first);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Oyun verileri otomatik olarak kaydedilir. İstersen tüm ilerlemeyi sıfırlayabilirsin.',
                    style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Kapat'),
              ),
              TextButton(
                onPressed: () {
                  mgr.resetGame();
                  Navigator.pop(ctx);
                },
                child: Text(
                  'Oyunu Sıfırla',
                  style: TextStyle(color: app.negative),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

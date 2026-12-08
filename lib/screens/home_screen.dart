import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/asset_type.dart';
import '../models/business_models.dart';
import '../models/market_news_event.dart';
import '../models/wealth_level.dart';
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
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => FractionallySizedBox(heightFactor: 0.90, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          backgroundColor: const Color(0xFF050913),
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Positioned(
                  top: -90,
                  right: -60,
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.purple.withValues(alpha: 0.18),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                Column(
                  children: [
                    _buildTopNavigationBar(manager),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                        child: Column(
                          children: [
                            if (_selectedTab != 4) ...[
                              if (_selectedTab == 2) ...[
                                _buildMinimalLevelBar(manager),
                                const SizedBox(height: 10),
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
                              const SizedBox(height: 10),
                            ],
                            _buildInGameCalendarBar(manager),
                            const SizedBox(height: 12),
                            _buildSelectedTabBody(manager),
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
                    child: _buildLevelUpBanner(manager.levelUpCelebration!),
                  ),

                if (manager.freshAchievementNotice != null)
                  Positioned(
                    top: 56,
                    left: 16,
                    right: 16,
                    child: _buildNoticeBanner(
                      'BAŞARIM AÇILDI: ${manager.freshAchievementNotice!.title}',
                      Icons.emoji_events_rounded,
                      Colors.amberAccent,
                    ),
                  ),

                if (manager.monthlyDividendNotice != null)
                  Positioned(
                    top: 56,
                    left: 16,
                    right: 16,
                    child: _buildNoticeBanner(
                      manager.monthlyDividendNotice!,
                      Icons.payments_rounded,
                      const Color(0xFF22C55E),
                    ),
                  ),

                if (manager.loanAlertNotice != null)
                  Positioned(
                    top: 56,
                    left: 16,
                    right: 16,
                    child: _buildNoticeBanner(
                      manager.loanAlertNotice!,
                      Icons.warning_amber_rounded,
                      Colors.redAccent,
                    ),
                  ),

                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14 + MediaQuery.of(context).padding.bottom * 0.4,
                  child: _buildFiveTabBottomBar(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopNavigationBar(EconomyManager manager) {
    final running = manager.isRunning;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tabTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  _tabSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _circleNavBtn(
                icon: Icons.forum_rounded,
                color: Colors.cyanAccent,
                onTap: () => _showParodyFeedModal(manager),
              ),
              const SizedBox(width: 6),
              _circleNavBtn(
                icon: Icons.settings_rounded,
                color: Colors.white70,
                onTap: () => _showSettingsDialog(manager),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  if (running) {
                    manager.stopEngine();
                  } else {
                    manager.startEngine();
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1629).withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: (running ? Colors.greenAccent : Colors.orangeAccent)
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
                          color: running
                              ? const Color(0xFF22C55E)
                              : Colors.orangeAccent,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        running ? 'CANLI' : 'DURDU',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: running
                              ? const Color(0xFF22C55E)
                              : Colors.orangeAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circleNavBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1629).withValues(alpha: 0.9),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  Widget _buildMinimalLevelBar(EconomyManager manager) {
    return ValueListenableBuilder<double>(
      valueListenable: manager.netWorthNotifier,
      builder: (_, liveWorth, __) {
        final lvl = manager.wealthLevel;
        final prog = lvl.progress(liveWorth);
        final remaining = lvl.remaining(liveWorth);

        return GestureDetector(
          onTap: () => _showLevelGuideModal(manager),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Icon(lvl.badgeIcon, size: 15, color: lvl.themeAccentColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Sv. ${lvl.level} • ${lvl.title}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${Formatters.formatShort(remaining)} kaldı',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: prog,
                          minHeight: 4,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor:
                              AlwaysStoppedAnimation(lvl.themeAccentColor),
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
    );
  }

  Widget _buildInGameCalendarBar(EconomyManager manager) {
    final session = manager.gameTime.sessionStatus;
    final isRegular = session.name == 'regular';
    final claimed = manager.streakState.hasClaimedToday;

    return SizedBox(
      height: 34,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1629).withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Row(
                children: [
                  Icon(
                    session.icon,
                    size: 13,
                    color: isRegular
                        ? const Color(0xFF22C55E)
                        : Colors.purpleAccent,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Gün ${manager.gameTime.day} • ${manager.gameTime.formattedHour} (${manager.gameTime.monthName})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      final next = manager.gameSpeedMultiplier == 1
                          ? 2
                          : (manager.gameSpeedMultiplier == 2 ? 5 : 1);
                      manager.setGameSpeed(next);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.purpleAccent.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${manager.gameSpeedMultiplier}x',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _openSheet(const DailyStreakModal()),
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1629).withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: claimed
                      ? Colors.white.withValues(alpha: 0.14)
                      : Colors.orangeAccent.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    claimed
                        ? Icons.notifications_rounded
                        : Icons.notifications_active_rounded,
                    size: 13,
                    color: claimed ? Colors.white54 : Colors.orangeAccent,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    manager.streakState.hasVIPBadge
                        ? 'VIP Rozet'
                        : '${manager.streakState.currentStreakCount}. Gün',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: claimed ? Colors.white60 : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedTabBody(EconomyManager manager) {
    switch (_selectedTab) {
      case 0:
        return _buildLiquidMarketsSection(manager);
      case 1:
        return _buildShowroomAndLuxurySection(manager);
      case 2:
        return _buildClickerHomeSection(manager);
      case 3:
        return _buildBusinessSection(manager);
      case 4:
        return _buildProfileSection(manager);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildClickerHomeSection(EconomyManager manager) {
    final post = manager.activeParodyPost;
    return Column(
      children: [
        TapTerminalCard(manager: manager),
        const SizedBox(height: 14),
        _buildVipTycoonOperationsHub(manager),
        const SizedBox(height: 12),
        if (post != null) _buildLatestParodyNewsCard(manager, post),
      ],
    );
  }

  Widget _buildVipTycoonOperationsHub(EconomyManager manager) {
    final bank = manager.bankState;
    final completed = manager.achievementManager.achievements
        .where((a) => a.isCompleted)
        .length;
    final total = manager.achievementManager.achievements.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome_rounded,
                size: 13, color: Colors.amberAccent),
            const SizedBox(width: 6),
            const Text(
              'VIP TYCOON & FİNTEK MERKEZİ',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.9,
                color: Colors.white70,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'VIP Masası',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white60),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 1. Banka & Krediler (Tam Genişlik)
        GestureDetector(
          onTap: () => _openSheet(const BankLoanModal()),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1629).withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Colors.blue, Colors.cyan]),
                  ),
                  child: const Icon(Icons.account_balance_rounded,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Banka & Krediler',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: bank.rating.color.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Findeks: ${bank.creditScore}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: bank.rating.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Findeks Kredi Notu, Taksitler & Kaldıraçlı Borçlanma',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: Colors.white60),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white54),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 2. Yönetim Kurulu & Risk Odası (2 Sütun)
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _openSheet(const ExecutiveBoardModal()),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1629).withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: Colors.purple.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                              colors: [Colors.purple, Colors.indigo]),
                        ),
                        child: const Icon(Icons.groups_rounded,
                            color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'YÖNETİM KURULU',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.purpleAccent,
                              ),
                            ),
                            const Text(
                              'C-Level Menajer',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${manager.executivePool.hiredExecutives.length} Yönetici',
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.white54),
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
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1629).withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                              colors: [Colors.redAccent, Colors.orange]),
                        ),
                        child: const Icon(Icons.casino_rounded,
                            color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'RİSK ODASI',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.redAccent,
                              ),
                            ),
                            Text(
                              'Borsa Slot & 2x',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Şans & Kaldıraç',
                              style: TextStyle(
                                  fontSize: 10, color: Colors.white54),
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
        const SizedBox(height: 10),

        // 3. Kariyer Başarımları & Kart Kasası (Tam Genişlik)
        GestureDetector(
          onTap: () => _openSheet(const AchievementsModal()),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1629).withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient:
                        LinearGradient(colors: [Colors.amber, Colors.orange]),
                  ),
                  child: const Icon(Icons.emoji_events_rounded,
                      color: Colors.white, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Kariyer Başarımları & Kart Kasası',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$completed/$total',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.amberAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        '3D Kart Kaplamalarını Açın ve Prestij Ödülleri Kazanın',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10.5, color: Colors.white60),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white54),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShowroomAndLuxurySection(EconomyManager manager) {
    final showroom = manager.clickerState.showroomState;
    return Column(
      children: [
        GestureDetector(
          onTap: () => _openSheet(const AutoGallerySheet()),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.cyan.withValues(alpha: 0.22),
                  Colors.blue.withValues(alpha: 0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border:
                  Border.all(color: Colors.cyanAccent.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                const Icon(Icons.directions_car_filled_rounded,
                    size: 34, color: Colors.cyanAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Oto Galeri & Lüks Showroom',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Vitrin: ${showroom.displayedCars.length} Araç • Değer: ${Formatters.formatShort(showroom.totalShowroomValue)}',
                        style: const TextStyle(
                            fontSize: 11.5, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => _openSheet(const LuxuryCatalogModal()),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.amber.withValues(alpha: 0.20),
                  Colors.purple.withValues(alpha: 0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border:
                  Border.all(color: Colors.amberAccent.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.diamond_rounded,
                    size: 34, color: Colors.amberAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Lüks Patron Varlıkları (Jet, Yat, Ada)',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Sahip Olunan: ${manager.luxuryState.purchasedCount}/6 • Prestij: ${manager.luxuryState.totalPrestigeScore}',
                        style: const TextStyle(
                            fontSize: 11.5, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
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

  Widget _buildBusinessSection(EconomyManager manager) {
    final activeCount =
        manager.clickerState.businesses.where((b) => b.isUnlocked).length;
    final hourlyTotal = manager.effectivePassiveIncomePerHour;
    final businesses = _sortedBusinesses(manager);

    return Column(
      children: [
        // 1. Holding Header Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1629).withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(18),
            border:
                Border.all(color: Colors.purpleAccent.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient:
                          LinearGradient(colors: [Colors.purple, Colors.indigo]),
                    ),
                    child: const Icon(Icons.apartment_rounded,
                        color: Colors.white, size: 17),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'HOLDİNG & İŞLETMELERİM',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '$activeCount / 16 Aktif Şirket & Şube Ağı',
                          style: const TextStyle(
                              fontSize: 10, color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₺${Formatters.formatIncome(hourlyTotal)}/saat',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF22C55E),
                          ),
                        ),
                        const Text(
                          'Saatlik Net Ciro',
                          style:
                              TextStyle(fontSize: 8.5, color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded,
                      size: 11, color: Colors.purpleAccent),
                  const SizedBox(width: 4),
                  Text(
                    'Günlük (12 Sa): ₺${Formatters.formatIncome(hourlyTotal * 12)}',
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white),
                  ),
                  const Spacer(),
                  const Icon(Icons.shield_rounded,
                      size: 11, color: Colors.orangeAccent),
                  const SizedBox(width: 4),
                  const Text(
                    '12 Saat Çevrimdışı',
                    style: TextStyle(fontSize: 10, color: Colors.white60),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2. Banka Banner
        _buildBankBanner(manager),
        const SizedBox(height: 12),

        // 3. Başlık & Sıralama Menüsü
        Row(
          children: [
            const Icon(Icons.grid_view_rounded,
                size: 13, color: Colors.purpleAccent),
            const SizedBox(width: 6),
            const Text(
              'İŞLETME PORTFÖYÜ',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: Colors.white60,
              ),
            ),
            const Spacer(),
            PopupMenuButton<_BusinessSortOption>(
              color: const Color(0xFF0E1629),
              onSelected: (opt) => setState(() => _businessSort = opt),
              itemBuilder: (_) => _BusinessSortOption.values
                  .map((o) => PopupMenuItem(
                        value: o,
                        child: Row(
                          children: [
                            Icon(o.icon, size: 15, color: Colors.purpleAccent),
                            const SizedBox(width: 8),
                            Text(o.title,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12.5)),
                          ],
                        ),
                      ))
                  .toList(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.purpleAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(_businessSort.icon,
                        size: 12, color: Colors.purpleAccent),
                    const SizedBox(width: 5),
                    Text(
                      _businessSort.title,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.purpleAccent,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(Icons.unfold_more_rounded,
                        size: 13, color: Colors.purpleAccent),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 4. 2 Sütunlu Grid (SwiftUI LazyVGrid birebir)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: businesses.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 176,
          ),
          itemBuilder: (_, idx) => _buildBusinessGridCard(manager, businesses[idx]),
        ),
      ],
    );
  }

  Widget _buildBusinessGridCard(EconomyManager manager, IdleBusiness b) {
    final isUnlocked = b.isUnlocked;
    final isUpgrading = b.isUnderConstruction;
    final cost = manager.getBusinessUpgradeCost(b);
    final canOpen = manager.playerCash >= b.baseCost;
    final effIncome = manager.getBusinessPassiveIncomePerHour(b);
    final rem = b.remainingUpgradeSeconds();
    final totalDur = b.upgradeDuration(b.targetUpgradeLevel ?? (b.level + 1));
    final progress = totalDur > 0 ? (1.0 - (rem / totalDur)).clamp(0.0, 1.0) : 0.0;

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
        decoration: BoxDecoration(
          color: const Color(0xFF0E1629).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isUpgrading
                ? Colors.orangeAccent.withValues(alpha: 0.55)
                : (isUnlocked
                    ? Colors.purpleAccent.withValues(alpha: 0.35)
                    : Colors.white.withValues(alpha: 0.1)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isUnlocked
                        ? Colors.purpleAccent.withValues(alpha: 0.18)
                        : Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    b.icon,
                    size: 18,
                    color: isUnlocked ? Colors.purpleAccent : Colors.white38,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: isUnlocked
                        ? Colors.purpleAccent.withValues(alpha: 0.16)
                        : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isUnlocked ? 'Sv. ${b.level}' : 'Kilitli',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: isUnlocked ? Colors.purpleAccent : Colors.white54,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 34,
              child: Text(
                b.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (isUpgrading)
              SizedBox(
                height: 32,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Text('Yükseltiliyor...',
                            style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.orangeAccent)),
                        const Spacer(),
                        Text('${(progress * 100).round()}%',
                            style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.orangeAccent)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: Colors.white12,
                        valueColor:
                            const AlwaysStoppedAnimation(Colors.orangeAccent),
                      ),
                    ),
                  ],
                ),
              )
            else if (isUnlocked)
              SizedBox(
                height: 32,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        b.id == 'auto_gallery'
                            ? 'Vitrin & Al-Sat'
                            : '₺${Formatters.formatIncome(effIncome)}/saat',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF4ADE80),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(b.selectedLocation.icon,
                            size: 9, color: Colors.white54),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            b.selectedLocation.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 9, color: Colors.white54),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 32,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Açılış Bedeli',
                        style: TextStyle(fontSize: 8.5, color: Colors.white54)),
                    Text(
                      Formatters.formatShort(cost),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            const Spacer(),
            if (!isUnlocked)
              SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: canOpen
                      ? () => manager.unlockOrUpgradeBusiness(b.id)
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      gradient: canOpen
                          ? const LinearGradient(
                              colors: [Colors.purple, Colors.indigo])
                          : null,
                      color: canOpen
                          ? null
                          : Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Aç • ${Formatters.formatShort(b.baseCost)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: canOpen ? Colors.white : Colors.white38,
                      ),
                    ),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: isUpgrading
                      ? Colors.orange.withValues(alpha: 0.16)
                      : Colors.purpleAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  isUpgrading
                      ? 'İnşaat (${rem.ceil()}s)'
                      : 'Yönet ›',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isUpgrading
                        ? Colors.orangeAccent
                        : Colors.purpleAccent,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankBanner(EconomyManager manager) {
    final bank = manager.bankState;
    return GestureDetector(
      onTap: () => _openSheet(const BankLoanModal()),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1629).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Colors.blue, Colors.cyan]),
              ),
              child: const Icon(Icons.account_balance_rounded,
                  size: 17, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Banka & Kredi Finansmanı',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Findeks: ${bank.creditScore}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: bank.rating.color,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'KOBİ Kredisi, Kaldıraçlı Büyüme & Sendikasyon',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: Colors.white60),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  Widget _buildLatestParodyNewsCard(EconomyManager manager, ParodyPost post) {
    return GestureDetector(
      onTap: () => _showParodyFeedModal(manager),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1629).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(18),
          border:
              Border.all(color: Colors.cyanAccent.withValues(alpha: 0.22)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: Colors.cyan.withValues(alpha: 0.18),
                  child: Icon(post.avatarIcon,
                      size: 16, color: Colors.cyanAccent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${post.handle} • ${post.roleBadge}',
                        style: const TextStyle(
                            fontSize: 10.5, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'HABER AKIŞI ›',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyanAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              post.content,
              style: const TextStyle(fontSize: 12.5, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                post.impactSummary,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.amberAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiquidMarketsSection(EconomyManager manager) {
    final assetsInCat = _selectedMarketCategory == null
        ? <AssetType>[]
        : AssetType.values
            .where((a) => a.category == _selectedMarketCategory)
            .toList();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1629).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: manager.activeTrend.color.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(manager.activeTrend.icon,
                  size: 22, color: manager.activeTrend.color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PİYASA TRENDİ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white54,
                      ),
                    ),
                    Text(
                      manager.activeTrend.displayName,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_rounded,
                        size: 13, color: Colors.white60),
                    const SizedBox(width: 4),
                    Text(
                      '${manager.trendRemainingSeconds}s',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _buildBankBanner(manager),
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
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [Colors.blue, Colors.cyan])
                        : null,
                    color: isSelected
                        ? null
                        : const Color(0xFF0E1629).withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? Colors.blueAccent.withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(cat.icon,
                          size: 14,
                          color: isSelected ? Colors.white : Colors.white70),
                      const SizedBox(width: 5),
                      Text(
                        '${cat.title} ($count)',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.white70,
                        ),
                      ),
                    ],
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
              const Text(
                'İşlem Miktarı:',
                style: TextStyle(fontSize: 12, color: Colors.white60),
              ),
              const Spacer(),
              ...[1.0, 10.0, 100.0].map((mult) {
                final active = _tradeMultiplier == mult;
                return GestureDetector(
                  onTap: () => setState(() => _tradeMultiplier = mult),
                  child: Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.purpleAccent
                          : Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${mult.toInt()}x',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: active ? Colors.white : Colors.white70,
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

  Widget _buildProfileSection(EconomyManager manager) {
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
        // 1. Patron Profile Header Card (SwiftUI birebir)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1629).withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(16),
            border:
                Border.all(color: Colors.purpleAccent.withValues(alpha: 0.22)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                          colors: [Colors.purple, Colors.indigo, Colors.blue]),
                    ),
                    child: Icon(manager.wealthLevel.badgeIcon,
                        color: Colors.white, size: 17),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'HOLDİNG PATRONU & CEO',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: Colors.purpleAccent,
                              ),
                            ),
                            if (manager.streakState.hasVIPBadge) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text('VIP',
                                    style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amberAccent)),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          'Sv. ${manager.wealthLevel.level} • ${manager.wealthLevel.title}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _openSheet(const DailyStreakModal()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_fire_department_rounded,
                              size: 13, color: Colors.orangeAccent),
                          const SizedBox(width: 3),
                          Text(
                            '${manager.streakState.currentStreakCount} Gün',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.orangeAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _miniProfilePill(
                    icon: Icons.emoji_events_rounded,
                    color: Colors.amberAccent,
                    label: 'Başarımlar ($doneAch)',
                    onTap: () => _openSheet(const AchievementsModal()),
                  ),
                  const SizedBox(width: 6),
                  _miniProfilePill(
                    icon: Icons.groups_rounded,
                    color: Colors.purpleAccent,
                    label: 'Yönetim ($hiredCount)',
                    onTap: () => _openSheet(const ExecutiveBoardModal()),
                  ),
                  const SizedBox(width: 6),
                  _miniProfilePill(
                    icon: Icons.account_balance_rounded,
                    color: manager.bankState.rating.color,
                    label: 'Findeks: ${manager.bankState.creditScore}',
                    onTap: () => _openSheet(const BankLoanModal()),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2. Forbes 100 & Lüks Koleksiyon 2-Column Bar
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _openSheet(const ForbesLeaderboardModal()),
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1629).withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                              colors: [Colors.amber, Colors.orange]),
                        ),
                        child: const Icon(Icons.emoji_events_rounded,
                            color: Colors.white, size: 16),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('FORBES 100',
                                style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.amberAccent)),
                            Text('#$myRank Sıralama',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          size: 16, color: Colors.white38),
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
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1629).withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: Colors.cyan.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                              colors: [Colors.cyan, Colors.blue]),
                        ),
                        child: const Icon(Icons.diamond_rounded,
                            color: Colors.white, size: 16),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('LÜKS YAŞAM',
                                style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.cyanAccent)),
                            Text('${manager.luxuryState.purchasedCount}/6 Varlık',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          size: 16, color: Colors.white38),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1629).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PORTFÖY ÖZETİ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 10),
              if (ownedEntries.isEmpty)
                const Text(
                  'Henüz borsa veya döviz varlığınız yok. Piyasa sekmesinden alım yapabilirsiniz.',
                  style: TextStyle(fontSize: 12.5, color: Colors.white60),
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
                        Icon(asset.icon, size: 18, color: Colors.cyanAccent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                asset.displayName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                Formatters.formatQuantity(qty),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.white54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Formatters.formatCurrency(totalVal),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            if (pl != null)
                              Text(
                                '${pl.profitPercentage >= 0 ? '+' : ''}${pl.profitPercentage.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: pl.profitAmount >= 0
                                      ? const Color(0xFF22C55E)
                                      : const Color(0xFFEF4444),
                                ),
                              ),
                          ],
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

  Widget _miniProfilePill({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFiveTabBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTabBtn(0, 'Piyasa', Icons.trending_up_rounded),
          _buildTabBtn(1, 'Galeri', Icons.directions_car_rounded),
          _buildCenterMiningTabButton(),
          _buildTabBtn(3, 'İşletme', Icons.business_center_rounded),
          _buildTabBtn(4, 'Profil', Icons.person_rounded),
        ],
      ),
    );
  }

  Widget _buildTabBtn(int index, String title, IconData icon) {
    final selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchTab(index),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: selected
              ? BoxDecoration(
                  color: Colors.purpleAccent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(24),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: selected ? 20 : 19,
                color: selected ? Colors.purpleAccent : Colors.white54,
              ),
              if (selected) ...[
                const SizedBox(height: 2),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.purpleAccent,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterMiningTabButton() {
    final selected = _selectedTab == 2;
    return GestureDetector(
      onTap: () => _switchTab(2),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: selected
                ? const [Color(0xFF22C55E), Color(0xFF14B8A6)]
                : [
                    Colors.green.withValues(alpha: 0.25),
                    Colors.teal.withValues(alpha: 0.25),
                  ],
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                    blurRadius: 12,
                  )
                ]
              : [],
        ),
        child: const Icon(
          Icons.touch_app_rounded,
          size: 22,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildLevelUpBanner(WealthLevel lvl) {
    return _buildNoticeBanner(
      'SEVİYE ATLADIN! Sv. ${lvl.level} • ${lvl.title} (${lvl.perkDescription})',
      lvl.badgeIcon,
      Colors.amber,
    );
  }

  Widget _buildNoticeBanner(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 14),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showOfflineDialog(EconomyManager manager, OfflineEarningsReport rep) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0E1629),
        title: const Text('Hoş Geldin Patron!',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Yokluğunda (${rep.formattedElapsedTime}) ${rep.activeBusinessesCount} işletmen senin için ${Formatters.formatCurrency(rep.totalEarned)} ciro üretti!',
          style: const TextStyle(color: Colors.white70),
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
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E)),
            child: const Text('Kasaya Aktar'),
          ),
        ],
      ),
    );
  }

  void _showParodyFeedModal(EconomyManager manager) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0B1120),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text(
                    'Piyasa & Sosyal Medya Akışı',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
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
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${post.authorName} (${post.handle})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            post.content,
                            style: const TextStyle(
                                fontSize: 12.5, color: Colors.white70),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            post.impactSummary,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.amberAccent,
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
    final tiers = WealthLevel.allTiers;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0B1120),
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
            padding: const EdgeInsets.all(18),
            itemCount: tiers.length + 1,
            itemBuilder: (_, idx) {
              if (idx == 0) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Servet Seviyeleri & Kart Temaları',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                );
              }
              final tier = tiers[idx - 1];
              final unlocked = manager.totalNetWorth >= tier.minThreshold;
              final isCurrent = manager.wealthLevel.level == tier.level;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? tier.themeAccentColor.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isCurrent
                        ? tier.themeAccentColor
                        : Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      tier.badgeIcon,
                      color: unlocked ? tier.themeAccentColor : Colors.white30,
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
                              color: unlocked ? Colors.white : Colors.white54,
                            ),
                          ),
                          Text(
                            '${Formatters.formatShort(tier.minThreshold)} • ${tier.perkDescription}',
                            style: const TextStyle(
                                fontSize: 11.5, color: Colors.white60),
                          ),
                        ],
                      ),
                    ),
                    if (isCurrent)
                      const Icon(Icons.check_circle_rounded,
                          color: Colors.greenAccent, size: 18),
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
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0E1629),
        title: const Text('Ayarlar', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Oyun verileri otomatik olarak kaydedilir. İstersen tüm ilerlemeyi sıfırlayabilirsin.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
          TextButton(
            onPressed: () {
              manager.resetGame();
              Navigator.pop(context);
            },
            child: const Text(
              'Oyunu Sıfırla',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}

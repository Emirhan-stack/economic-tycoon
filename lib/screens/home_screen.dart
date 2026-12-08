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
      builder: (_) => FractionallySizedBox(heightFactor: 0.88, child: child),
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
                          Colors.purple.withOpacity(0.18),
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
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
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
                                portfolioValue:
                                    manager.realFinancialPortfolioValue,
                                level: manager.wealthLevel,
                                transactionBadge: manager.lastTransactionBadge,
                                customSkin: manager.activeCustomSkin,
                                isCompact: _selectedTab == 0 || _selectedTab == 3,
                                onTap: () => _showLevelGuideModal(manager),
                              ),
                              const SizedBox(height: 12),
                            ],
                            _buildInGameCalendarBar(manager),
                            const SizedBox(height: 14),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tabTitle,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Text(
                'Sv. ${manager.wealthLevel.level} • ${manager.wealthLevel.title}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white60,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () => _openSheet(const DailyStreakModal()),
            tooltip: 'Günlük Ödül',
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.card_giftcard_rounded,
                size: 19,
                color: manager.streakState.hasClaimedToday
                    ? Colors.white60
                    : Colors.amberAccent,
              ),
            ),
          ),
          IconButton(
            onPressed: () => _showParodyFeedModal(manager),
            tooltip: 'Piyasa Haberleri',
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.newspaper_rounded,
                  size: 19, color: Colors.cyanAccent),
            ),
          ),
          IconButton(
            onPressed: () => _showSettingsDialog(manager),
            tooltip: 'Ayarlar',
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.settings_rounded,
                  size: 19, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalLevelBar(EconomyManager manager) {
    final lvl = manager.wealthLevel;
    final prog = lvl.progress(manager.totalNetWorth);
    final remaining = lvl.remaining(manager.totalNetWorth);

    return GestureDetector(
      onTap: () => _showLevelGuideModal(manager),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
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
                        'Sonraki: Sv. ${lvl.level + 1}',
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
                      backgroundColor: Colors.white.withOpacity(0.08),
                      valueColor: AlwaysStoppedAnimation(lvl.themeAccentColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInGameCalendarBar(EconomyManager manager) {
    final session = manager.gameTime.sessionStatus;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1629).withOpacity(0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.09)),
      ),
      child: Row(
        children: [
          Icon(
            session.icon,
            size: 14,
            color: session.name == 'regular'
                ? Colors.amberAccent
                : Colors.indigoAccent,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              manager.gameTime.fullDisplayString,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Row(
            children: [1, 2, 5].map((speed) {
              final active = manager.gameSpeedMultiplier == speed;
              return GestureDetector(
                onTap: () => manager.setGameSpeed(speed),
                child: Container(
                  margin: const EdgeInsets.only(left: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: active
                        ? Colors.purpleAccent.withOpacity(0.3)
                        : Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: active ? Colors.purpleAccent : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    '${speed}x',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: active ? Colors.white : Colors.white54,
                    ),
                  ),
                ),
              );
            }).toList(),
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
        const SizedBox(height: 12),

        // VIP Tycoon Hızlı Erişim Merkezi
        Row(
          children: [
            _quickHubButton(
              icon: Icons.groups_rounded,
              title: 'Yönetim Kurulu',
              color: Colors.amberAccent,
              onTap: () => _openSheet(const ExecutiveBoardModal()),
            ),
            const SizedBox(width: 8),
            _quickHubButton(
              icon: Icons.account_balance_rounded,
              title: 'Banka & Kredi',
              color: Colors.cyanAccent,
              onTap: () => _openSheet(const BankLoanModal()),
            ),
            const SizedBox(width: 8),
            _quickHubButton(
              icon: Icons.casino_rounded,
              title: 'Risk Odası',
              color: Colors.purpleAccent,
              onTap: () => _openSheet(const CasinoModal()),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (post != null) _buildLatestParodyNewsCard(manager, post),
      ],
    );
  }

  Widget _quickHubButton({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1629).withOpacity(0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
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
                  Colors.cyan.withOpacity(0.22),
                  Colors.blue.withOpacity(0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.cyanAccent.withOpacity(0.45)),
            ),
            child: Row(
              children: [
                const Icon(Icons.directions_car_filled_rounded,
                    size: 32, color: Colors.cyanAccent),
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
                  Colors.amber.withOpacity(0.2),
                  Colors.purple.withOpacity(0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.amberAccent.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.diamond_rounded,
                    size: 32, color: Colors.amberAccent),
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

  Widget _buildBusinessSection(EconomyManager manager) {
    final hourlyTotal = manager.effectivePassiveIncomePerHour;
    return Column(
      children: [
        // Holding Özet & Hızlı Erişim
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1629).withOpacity(0.92),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HOLDİNG SAATLİK CİRO',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white54,
                    ),
                  ),
                  Text(
                    '${Formatters.formatShort(hourlyTotal)} / saat',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF22C55E),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _openSheet(const ExecutiveBoardModal()),
                icon: const Icon(Icons.groups_rounded, size: 17),
                label: Text(
                    'CEO (${manager.executivePool.hiredExecutives.length})'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _buildBankBanner(manager),
        const SizedBox(height: 12),

        // 16 İşletme Listesi
        ...manager.clickerState.businesses.map((b) {
          final cost = manager.getBusinessUpgradeCost(b);
          final hourly = manager.getBusinessPassiveIncomePerHour(b);
          final canUpgrade =
              !b.isUnderConstruction && manager.playerCash >= cost;

          return GestureDetector(
            onTap: () {
              if (b.id == 'auto_gallery' && b.level > 0) {
                _openSheet(const AutoGallerySheet());
              } else {
                _openSheet(BusinessDetailSheet(businessId: b.id));
              }
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1629).withOpacity(0.92),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: b.level > 0
                      ? Colors.purpleAccent.withOpacity(0.35)
                      : Colors.white.withOpacity(0.09),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: b.level > 0
                          ? Colors.purpleAccent.withOpacity(0.18)
                          : Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      b.icon,
                      color: b.level > 0 ? Colors.purpleAccent : Colors.white38,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (b.isUnderConstruction)
                          Text(
                            'İnşaat: ${b.remainingUpgradeSeconds().ceil()}s kaldı',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.amberAccent,
                            ),
                          )
                        else if (b.level > 0)
                          Text(
                            b.id == 'auto_gallery'
                                ? 'Sv. ${b.level} • Vitrin & Al-Sat Açık'
                                : 'Sv. ${b.level} • ${b.selectedLocation.title} • ${Formatters.formatShort(hourly)}/saat',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF4ADE80),
                            ),
                          )
                        else
                          Text(
                            b.category,
                            style: const TextStyle(
                                fontSize: 11.5, color: Colors.white54),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: canUpgrade
                        ? () => manager.unlockOrUpgradeBusiness(b.id)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: b.level == 0
                          ? const Color(0xFF22C55E)
                          : Colors.purpleAccent,
                      disabledBackgroundColor: Colors.white.withOpacity(0.07),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                    ),
                    child: Text(
                      b.isUnderConstruction
                          ? '${b.remainingUpgradeSeconds().ceil()}s'
                          : (b.level == 0
                              ? 'Aç ${Formatters.formatShort(cost)}'
                              : Formatters.formatShort(cost)),
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBankBanner(EconomyManager manager) {
    final bank = manager.bankState;
    return GestureDetector(
      onTap: () => _openSheet(const BankLoanModal()),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1629).withOpacity(0.92),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: bank.rating.color.withOpacity(0.35)),
        ),
        child: Row(
          children: [
            Icon(Icons.account_balance_rounded,
                size: 18, color: bank.rating.color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Banka & Kredi • Findeks: ${bank.creditScore} (${bank.rating.title})',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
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
          color: const Color(0xFF0E1629).withOpacity(0.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.22)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: Colors.cyan.withOpacity(0.18),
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
                color: Colors.white.withOpacity(0.06),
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
            color: const Color(0xFF0E1629).withOpacity(0.92),
            borderRadius: BorderRadius.circular(16),
            border:
                Border.all(color: manager.activeTrend.color.withOpacity(0.3)),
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
                  color: Colors.white.withOpacity(0.07),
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
                        : const Color(0xFF0E1629).withOpacity(0.92),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? Colors.blueAccent.withOpacity(0.5)
                          : Colors.white.withOpacity(0.1),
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
                          : Colors.white.withOpacity(0.08),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ModernFintechCard(
          netWorth: manager.totalNetWorth,
          cash: manager.playerCash,
          portfolioValue: manager.realFinancialPortfolioValue,
          level: manager.wealthLevel,
          transactionBadge: manager.lastTransactionBadge,
          customSkin: manager.activeCustomSkin,
          onTap: () => _showLevelGuideModal(manager),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            _quickHubButton(
              icon: Icons.emoji_events_rounded,
              title: 'Forbes #$myRank',
              color: Colors.amberAccent,
              onTap: () => _openSheet(const ForbesLeaderboardModal()),
            ),
            const SizedBox(width: 8),
            _quickHubButton(
              icon: Icons.diamond_rounded,
              title: 'Lüks Varlık',
              color: Colors.cyanAccent,
              onTap: () => _openSheet(const LuxuryCatalogModal()),
            ),
            const SizedBox(width: 8),
            _quickHubButton(
              icon: Icons.workspace_premium_rounded,
              title: 'Başarımlar',
              color: Colors.purpleAccent,
              onTap: () => _openSheet(const AchievementsModal()),
            ),
          ],
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1629).withOpacity(0.92),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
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

  Widget _buildFiveTabBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withOpacity(0.95),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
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
                  color: Colors.purpleAccent.withOpacity(0.16),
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
                    Colors.green.withOpacity(0.25),
                    Colors.teal.withOpacity(0.25),
                  ],
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF22C55E).withOpacity(0.5),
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
        color: const Color(0xFF111827).withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.3), blurRadius: 14),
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
                        color: Colors.white.withOpacity(0.05),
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
                      ? tier.themeAccentColor.withOpacity(0.18)
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isCurrent
                        ? tier.themeAccentColor
                        : Colors.white.withOpacity(0.08),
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

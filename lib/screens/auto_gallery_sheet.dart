import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/showroom_models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class AutoGallerySheet extends StatefulWidget {
  final bool embedded;

  const AutoGallerySheet({super.key, this.embedded = false});

  @override
  State<AutoGallerySheet> createState() => _AutoGallerySheetState();
}

enum _MarketQuickFilter {
  all('Tümü'),
  rare('Nadir'),
  standard('Standart'),
  luxury('Lüks');

  final String label;
  const _MarketQuickFilter(this.label);
}

class _AutoGallerySheetState extends State<AutoGallerySheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  _MarketQuickFilter _marketFilter = _MarketQuickFilter.all;
  int _activeTabIndex = 0;

  String _formatCountdown(double seconds) {
    final total = seconds.ceil().clamp(0, 999999);
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final sec = total % 60;
    if (h > 0) return '${h}s ${m.toString().padLeft(2, '0')}dk';
    if (m > 0) return '${m}dk ${sec.toString().padLeft(2, '0')}sn';
    return '${sec}sn';
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.index != _activeTabIndex && mounted) {
        setState(() => _activeTabIndex = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final s = manager.clickerState.showroomState;
        return Column(
          children: [
            Padding(
              padding: widget.embedded
                  ? const EdgeInsets.fromLTRB(2, 0, 2, 6)
                  : const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Row(
                children: [
                  Icon(Icons.directions_car_filled_rounded,
                      color: app.info, size: 20),
                  const SizedBox(width: 7),
                  Text(
                    'Oto Galeri',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: cs.onSurface,
                    ),
                  ),
                  const Spacer(),
                  _inlineMiniStat(
                    context,
                    Formatters.formatShort(s.totalShowroomValue),
                    app.info,
                  ),
                  const SizedBox(width: 5),
                  _inlineMiniStat(
                    context,
                    '${s.totalPrestigeScore}P',
                    app.warning,
                  ),
                  const SizedBox(width: 5),
                  _inlineMiniStat(
                    context,
                    '${s.totalCarsSold} Satış',
                    app.positive,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 36,
              child: TabBar(
                controller: _tabController,
                indicatorColor: cs.primary,
                indicatorWeight: 2.5,
                labelColor: cs.primary,
                unselectedLabelColor: cs.onSurfaceVariant,
                dividerColor: cs.outlineVariant,
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                labelStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                tabs: [
                  Tab(
                    height: 34,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Pazar (${s.marketAuctionCars.length})'),
                    ),
                  ),
                  Tab(
                    height: 34,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Garaj (${s.inventoryCars.length})'),
                    ),
                  ),
                  Tab(
                    height: 34,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Vitrin (${s.displayedCars.length})'),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.embedded)
              switch (_activeTabIndex) {
                0 => _buildMarketTab(context, manager, s),
                1 => _buildInventoryTab(context, manager, s),
                _ => _buildShowroomTab(context, manager, s),
              }
            else
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMarketTab(context, manager, s),
                    _buildInventoryTab(context, manager, s),
                    _buildShowroomTab(context, manager, s),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _inlineMiniStat(BuildContext context, String val, Color color) {
    final cs = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outlineVariant, width: 0.7),
      ),
      child: Text(
        val,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _buildShowroomTab(
      BuildContext context, EconomyManager manager, ShowroomState s) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final vip = s.activeVIPOffer;

    return ListView(
      shrinkWrap: widget.embedded,
      physics: widget.embedded ? const NeverScrollableScrollPhysics() : null,
      padding: widget.embedded
          ? const EdgeInsets.fromLTRB(0, 10, 0, 16)
          : const EdgeInsets.all(16),
      children: [
        if (vip != null && !vip.isExpired)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.surfaceCard(
              context,
              radius: 16,
              backgroundColor: app.warning.withValues(alpha: 0.10),
              borderColor: app.warning.withValues(alpha: 0.6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '👑 ${vip.title} (${vip.customerName})',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: app.warning),
                ),
                const SizedBox(height: 4),
                Text(vip.descriptionText,
                    style: TextStyle(fontSize: 12, color: cs.onSurface)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Formatters.formatShort(vip.cashOfferAmount),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: app.positive,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: manager.declineVIPOffer,
                      child: Text('Reddet',
                          style: TextStyle(color: app.negative)),
                    ),
                    ElevatedButton(
                      onPressed: manager.acceptVIPOffer,
                      child: const Text('Kabul Et'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        _buildLicenseCard(context, manager, s),
        if (s.activeSynergies.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.surfaceCard(
              context,
              radius: 14,
              backgroundColor: app.positive.withValues(alpha: 0.08),
              borderColor: app.positive.withValues(alpha: 0.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aktif Koleksiyon Sinerjileri (${s.activeSynergies.length})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: app.positive,
                  ),
                ),
                const SizedBox(height: 4),
                ...s.activeSynergies.map(
                  (cls) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '• ${cls.synergyDescription}',
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ...s.slots.map((slot) {
          if (!slot.isUnlocked) {
            final canUnlock = manager.playerCash >= slot.unlockCost;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.surfaceCard(context, radius: 16),
              child: Row(
                children: [
                  Icon(Icons.lock_rounded, color: cs.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Vitrin Slotu #${slot.id}',
                        style: TextStyle(color: cs.onSurfaceVariant)),
                  ),
                  ElevatedButton(
                    onPressed: canUnlock
                        ? () => manager.unlockShowroomSlot(slot.id)
                        : null,
                    child: Text(Formatters.formatShort(slot.unlockCost)),
                  ),
                ],
              ),
            );
          }
          final car = slot.car;
          if (car == null) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.surfaceCard(
                context,
                radius: 16,
                borderColor: app.info.withValues(alpha: 0.3),
              ),
              child: Row(
                children: [
                  Icon(Icons.add_circle_outline_rounded, color: app.info),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Vitrin Slotu #${slot.id} (Boş) — Garajdan araç yerleştir',
                      style: TextStyle(
                          fontSize: 12.5, color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            );
          }
          return _buildCarCard(
            context: context,
            manager: manager,
            car: car,
            inShowroomSlotId: slot.id,
          );
        }),
      ],
    );
  }

  Widget _buildLicenseCard(
      BuildContext context, EconomyManager manager, ShowroomState s) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final nextInfo = s.nextLicenseInfo;
    final isUpgrading = s.isLicenseUpgrading;

    if (nextInfo == null && !isUpgrading) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: AppTheme.surfaceCard(
          context,
          radius: 11,
          backgroundColor: app.positive.withValues(alpha: 0.08),
          borderColor: app.positive.withValues(alpha: 0.35),
        ),
        child: Row(
          children: [
            Icon(Icons.verified_rounded, color: app.positive, size: 15),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Kademe 4/4 • Tüm Araç Lisansları Açık',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final targetInfo = isUpgrading
        ? ShowroomState.licenseInfoFor(s.pendingLicenseTier ?? s.licenseTier)
        : nextInfo!;
    final remSecs = s.remainingLicenseSeconds();
    final progress = s.licenseUpgradeProgress();
    final canStart = !isUpgrading && manager.playerCash >= targetInfo.cost;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: AppTheme.surfaceCard(
        context,
        radius: 12,
        backgroundColor: (isUpgrading ? app.info : app.accentPurple)
            .withValues(alpha: 0.08),
        borderColor: (isUpgrading ? app.info : app.warning)
            .withValues(alpha: 0.40),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                isUpgrading
                    ? Icons.hourglass_top_rounded
                    : Icons.workspace_premium_rounded,
                color: isUpgrading ? app.info : app.warning,
                size: 16,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  isUpgrading
                      ? 'Ruhsat ${s.licenseTier}→${targetInfo.tier} • ${_formatCountdown(remSecs)}'
                      : 'Ruhsat ${s.licenseTier}/4 • K${targetInfo.tier} (${targetInfo.durationLabel})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
              if (!isUpgrading) ...[
                const SizedBox(width: 6),
                Material(
                  color: canStart ? cs.primary : cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: canStart
                        ? () {
                            manager.hapticMedium();
                            final res = manager.startShowroomLicenseUpgrade();
                            if (mounted) {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(content: Text(res.message)),
                                );
                            }
                          }
                        : () => manager.hapticLight(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      child: Text(
                        Formatters.formatShort(targetInfo.cost),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: canStart
                              ? cs.onPrimary
                              : cs.onSurfaceVariant.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (isUpgrading) ...[
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 3.5,
                backgroundColor: cs.outlineVariant.withValues(alpha: 0.4),
                valueColor: AlwaysStoppedAnimation<Color>(app.info),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMarketTab(
      BuildContext context, EconomyManager manager, ShowroomState s) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;
    final filteredCars = s.marketAuctionCars.where((c) {
      return switch (_marketFilter) {
        _MarketQuickFilter.all => true,
        _MarketQuickFilter.rare => c.isRareCollector,
        _MarketQuickFilter.standard =>
          !c.isRareCollector &&
              (c.carClass == CarClass.economy ||
                  c.carClass == CarClass.electric ||
                  c.carClass == CarClass.suv4x4 ||
                  c.carClass == CarClass.classicRetro ||
                  c.carClass == CarClass.jdmStreet),
        _MarketQuickFilter.luxury =>
          c.carClass == CarClass.ultraLuxury ||
              c.carClass == CarClass.superSport ||
              c.carClass == CarClass.hyperExotic,
      };
    }).toList();

    return ListView(
      shrinkWrap: widget.embedded,
      physics: widget.embedded ? const NeverScrollableScrollPhysics() : null,
      padding: widget.embedded
          ? const EdgeInsets.fromLTRB(0, 10, 0, 16)
          : const EdgeInsets.all(16),
      children: [
        _buildLicenseCard(context, manager, s),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 4,
          children: [
            Text(
              'Fırsat Pazarı (${s.marketAuctionCars.length})',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: cs.onSurfaceVariant),
            ),
            TextButton.icon(
              onPressed: () {
                manager.hapticSelection();
                _openCatalogDialog(context, s);
              },
              icon: const Icon(Icons.auto_awesome_mosaic_rounded, size: 16),
              label: const Text('Katalog (31)'),
            ),
            TextButton.icon(
              onPressed: () {
                manager.hapticLight();
                manager.refreshAuctionMarket();
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Yenile'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _MarketQuickFilter.values.map((f) {
              final selected = _marketFilter == f;
              final isRare = f == _MarketQuickFilter.rare;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  avatar: isRare
                      ? Icon(Icons.auto_awesome_rounded,
                          size: 14, color: app.warning)
                      : null,
                  label: Text(f.label),
                  selected: selected,
                  onSelected: (_) {
                    manager.hapticSelection();
                    setState(() => _marketFilter = f);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        // Kompakt Özel Fırsatlar Şeridi (Müzayede + Hurdalık)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: AppTheme.surfaceCard(context, radius: 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'Özel Fırsatlar',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurfaceVariant,
                ),
              ),
              Wrap(
                spacing: 4,
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () => _openLiveAuctionDialog(context, manager),
                    icon: Icon(Icons.gavel_rounded,
                        size: 15, color: app.accentPurple),
                    label: const Text('Müzayede'),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () => _openBarnFindDialog(context, manager),
                    icon: Icon(Icons.manage_search_rounded,
                        size: 15, color: app.warning),
                    label: const Text('Hurdalık'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filteredCars.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.surfaceCard(context, radius: 16),
            child: Column(
              children: [
                Icon(
                  Icons.directions_car_rounded,
                  size: 32,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  _marketFilter == _MarketQuickFilter.rare
                      ? 'Şu an pazarda nadir koleksiyon aracı yok.'
                      : 'Seçili filtrede aktif pazar ilanı yok.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () =>
                          setState(() => _marketFilter = _MarketQuickFilter.all),
                      child: const Text('Tümünü Göster'),
                    ),
                    ElevatedButton(
                      onPressed: manager.refreshAuctionMarket,
                      child: const Text('Pazarı Yenile'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ...filteredCars.map((car) {
          final carColor = car.isRareCollector
              ? app.warning
              : app.adaptiveAccent(car.carClass.themeColor, brightness);
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.surfaceCard(
              context,
              radius: 18,
              borderColor:
                  carColor.withValues(alpha: car.isRareCollector ? 0.78 : 0.32),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CarStudioArtwork(
                  car: car,
                  onTap: () => _open3DShowcase(
                    context,
                    manager,
                    car,
                    isMarketListing: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            car.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${car.carClass.title} • ${Formatters.formatShort(car.purchasePrice)}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: car.isRareCollector
                                  ? app.warning
                                  : app.positive,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        manager.hapticLight();
                        _open3DShowcase(
                          context,
                          manager,
                          car,
                          isMarketListing: true,
                        );
                      },
                      child: const Text('İncele / Al'),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        ..._buildLockedMarketPreviewSection(context, s),
      ],
    );
  }

  List<Widget> _buildLockedMarketPreviewSection(
      BuildContext context, ShowroomState s) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final lockedItems = [
      ...ShowroomState.standardCatalog,
      ...ShowroomState.luxuryCatalog,
    ].where((item) {
      if (s.isCarClassUnlocked(item.$3)) return false;
      return switch (_marketFilter) {
        _MarketQuickFilter.all => true,
        _MarketQuickFilter.rare => false,
        _MarketQuickFilter.standard =>
          item.$3 == CarClass.economy ||
              item.$3 == CarClass.electric ||
              item.$3 == CarClass.suv4x4 ||
              item.$3 == CarClass.classicRetro ||
              item.$3 == CarClass.jdmStreet,
        _MarketQuickFilter.luxury =>
          item.$3 == CarClass.ultraLuxury ||
              item.$3 == CarClass.superSport ||
              item.$3 == CarClass.hyperExotic,
      };
    }).toList();

    if (lockedItems.isEmpty) return const [];

    return [
      const SizedBox(height: 8),
      Row(
        children: [
          Icon(Icons.lock_outline_rounded,
              size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Kilitli Araç Önizlemesi (${lockedItems.length})',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 150,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: lockedItems.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (ctx, idx) {
            final item = lockedItems[idx];
            final reqTier = ShowroomState.requiredLicenseTierFor(item.$3);
            return GestureDetector(
              onTap: () => _openCatalogDialog(ctx, s),
              child: Container(
                width: 184,
                decoration: AppTheme.surfaceCard(
                  ctx,
                  radius: 14,
                  borderColor: cs.outlineVariant,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.$6 != null)
                      Opacity(
                        opacity: 0.45,
                        child: Image.asset(
                          item.$6!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            item.$3.icon,
                            size: 32,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      Icon(item.$3.icon, size: 32, color: cs.onSurfaceVariant),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.25),
                            Colors.black.withValues(alpha: 0.78),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: app.warning.withValues(alpha: 0.65),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_rounded,
                                size: 11, color: app.warning),
                            const SizedBox(width: 4),
                            Text(
                              'Kademe $reqTier',
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 9,
                      right: 9,
                      bottom: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${item.$3.title} • ${Formatters.formatShort(item.$4)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white.withValues(alpha: 0.85),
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
    ];
  }

  Widget _buildInventoryTab(
      BuildContext context, EconomyManager manager, ShowroomState s) {
    final cs = context.colorScheme;
    if (s.inventoryCars.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Garajınız boş. Pazardan araç satın alabilirsiniz.',
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        ),
      );
    }
    return ListView(
      shrinkWrap: widget.embedded,
      physics: widget.embedded ? const NeverScrollableScrollPhysics() : null,
      padding: widget.embedded
          ? const EdgeInsets.fromLTRB(0, 10, 0, 16)
          : const EdgeInsets.all(16),
      children: s.inventoryCars
          .map((car) => _buildCarCard(
                context: context,
                manager: manager,
                car: car,
              ))
          .toList(),
    );
  }

  Widget _buildCarCard({
    required BuildContext context,
    required EconomyManager manager,
    required ShowroomCar car,
    int? inShowroomSlotId,
  }) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;
    final carColor = app.adaptiveAccent(car.carClass.themeColor, brightness);

    final mult = manager.clickerState.showroomState.synergySaleMultiplier *
        manager.autoGallerySaleBonusMultiplier;
    final salePrice = car.currentMarketValue * mult;
    final profit = salePrice - car.purchasePrice;
    final canRestore = !car.isRestored &&
        !car.isRestoring &&
        manager.playerCash >= car.restorationCost;
    final emptySlot = manager.clickerState.showroomState.slots
        .where((s) => s.isUnlocked && s.car == null)
        .firstOrNull;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.surfaceCard(
        context,
        radius: 18,
        borderColor: carColor.withValues(alpha: 0.35),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CarStudioArtwork(
            car: car,
            onTap: () => _open3DShowcase(context, manager, car),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  car.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                car.isRestored
                    ? 'Restore ✓'
                    : (car.isRestoring
                        ? '${car.remainingRestoreSeconds().ceil()}s'
                        : '${car.averageCondition}%'),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: car.isRestored ? app.positive : app.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${car.brand} • ${car.carClass.title} • ${car.prestigePoints} Prestij',
            style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            'Satış Değeri: ${Formatters.formatShort(salePrice)} (${profit >= 0 ? '+' : ''}${Formatters.formatShort(profit)})',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: profit >= 0 ? app.positive : app.negative,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                onPressed: () => _open3DShowcase(context, manager, car),
                icon: const Icon(Icons.threed_rotation_rounded, size: 16),
                label: const Text('3D Vitrin'),
              ),
              if (!car.isRestored && !car.isRestoring)
                ElevatedButton(
                  onPressed: canRestore
                      ? () => manager.startCarRestoration(car.id)
                      : null,
                  child: Text(
                      'Restore Et (${Formatters.formatShort(car.restorationCost)})'),
                ),
              if (inShowroomSlotId == null && emptySlot != null)
                OutlinedButton(
                  onPressed: () =>
                      manager.placeCarInShowroom(car.id, emptySlot.id),
                  child: Text('Vitrine Koy (#${emptySlot.id})'),
                ),
              if (inShowroomSlotId != null)
                OutlinedButton(
                  onPressed: () =>
                      manager.removeCarFromShowroom(inShowroomSlotId),
                  child: const Text('Garaja Çek'),
                ),
              ElevatedButton(
                onPressed: () => manager.sellShowroomCar(car.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.secondary,
                  foregroundColor: cs.onSecondary,
                ),
                child: const Text('Sat'),
              ),
              TextButton(
                onPressed: () => _showExpertiseDialog(context, car),
                child: const Text('Ekspertiz'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showExpertiseDialog(BuildContext context, ShowroomCar car) {
    final cs = context.colorScheme;
    context.read<EconomyManager>().hapticSelection();
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surfaceContainerLow,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.96,
        child: _ExpertiseReportSheet(carId: car.id, fallbackCar: car),
      ),
    );
  }

  void _openBarnFindDialog(BuildContext context, EconomyManager manager) {
    final cs = context.colorScheme;
    const cost = 500000.0;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Gizli Ahır & Hurdalık Keşfi'),
        content: Text(
          'Terk edilmiş eski garajlarda nadir klasik veya süper spor araçlar arayabilirsin. Keşif maliyeti: ${Formatters.formatShort(cost)}',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: manager.playerCash >= cost
                ? () {
                    final car = manager.runBarnFindExpedition(
                        expeditionCost: cost);
                    Navigator.pop(context);
                    if (car != null && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text('Bulundu: ${car.name} garaja eklendi!')),
                      );
                    }
                  }
                : null,
            child: const Text('Keşfe Çık'),
          ),
        ],
      ),
    );
  }

  void _openLiveAuctionDialog(BuildContext context, EconomyManager manager) {
    final pool =
        ShowroomState.generateSampleAuctionCars(isLuxuryUnlocked: true);
    final car = pool.first;
    double currentBid = car.purchasePrice * 0.85;
    final rng = math.Random();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setStateDlg) {
          final cs = ctx.colorScheme;
          final app = ctx.appColors;
          final canBid = manager.playerCash >= currentBid + 50000;
          return AlertDialog(
            title: const Text('Canlı Müzayede Arenası'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CarStudioArtwork(car: car, compact: true),
                  const SizedBox(height: 10),
                  Text(
                    car.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: app.warning,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Piyasa Tavanı: ${Formatters.formatShort(car.baseMarketValue)}',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Mevcut Teklif: ${Formatters.formatShort(currentBid)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: app.positive,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Çekil'),
              ),
              OutlinedButton(
                onPressed: canBid
                    ? () {
                        setStateDlg(() {
                          currentBid += 50000 + rng.nextInt(4) * 25000;
                        });
                      }
                    : null,
                child: const Text('+Teklif Artır'),
              ),
              ElevatedButton(
                onPressed: manager.playerCash >= currentBid
                    ? () {
                        manager.winLiveAuctionCar(car, currentBid);
                        Navigator.pop(ctx);
                      }
                    : null,
                child: const Text('Çekici İndir (Al)'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _open3DShowcase(
    BuildContext context,
    EconomyManager manager,
    ShowroomCar car, {
    bool isMarketListing = false,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => _Car3DShowcaseDialog(
        car: car,
        canBuyFromMarket:
            isMarketListing && manager.playerCash >= car.purchasePrice,
        isMarketListing: isMarketListing,
        onBuy: isMarketListing
            ? () {
                manager.buyAuctionCar(car);
                Navigator.pop(ctx);
              }
            : null,
        onOpenExpertise: () {
          Navigator.pop(ctx);
          _showExpertiseDialog(context, car);
        },
      ),
    );
  }

  void _openCatalogDialog(BuildContext context, ShowroomState s) {
    final allItems = [
      ...ShowroomState.standardCatalog,
      ...ShowroomState.rareCollectorCatalog,
      ...ShowroomState.luxuryCatalog,
    ];
    showDialog(
      context: context,
      builder: (ctx) {
        final cs = ctx.colorScheme;
        final app = ctx.appColors;
        final brightness = Theme.of(ctx).brightness;
        return AlertDialog(
          title: const Text('8 Segment / 31 Araç Kataloğu'),
          content: SizedBox(
            width: double.maxFinite,
            height: 420,
            child: ListView.builder(
              itemCount: allItems.length,
              itemBuilder: (_, idx) {
                final item = allItems[idx];
                final isRare = ShowroomState.rareCollectorCatalog
                    .any((e) => e.$1 == item.$1);
                final locked =
                    isRare ? false : !s.isCarClassUnlocked(item.$3);
                final reqTier = ShowroomState.requiredLicenseTierFor(item.$3);
                final clsColor = isRare
                    ? app.warning
                    : app.adaptiveAccent(item.$3.themeColor, brightness);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: AppTheme.surfaceCard(
                    ctx,
                    radius: 12,
                    borderColor: clsColor.withValues(alpha: 0.35),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: clsColor.withValues(alpha: 0.14),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: item.$6 != null
                            ? Image.asset(
                                item.$6!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    Icon(item.$3.icon, color: clsColor, size: 18),
                              )
                            : Icon(item.$3.icon, color: clsColor, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              '${item.$3.title} • ${Formatters.formatShort(item.$4)}',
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
                      const SizedBox(width: 6),
                      if (locked)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_rounded,
                                  size: 12, color: cs.onSurfaceVariant),
                              const SizedBox(width: 3),
                              Text(
                                'K$reqTier',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (isRare)
                        Icon(Icons.auto_awesome_rounded,
                            size: 16, color: app.warning)
                      else if (item.$6 != null)
                        Icon(Icons.verified_rounded,
                            size: 16, color: app.positive),
                    ],
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Kapat'),
            ),
          ],
        );
      },
    );
  }
}

class _CarStudioArtwork extends StatelessWidget {
  final ShowroomCar car;
  final VoidCallback? onTap;
  final bool compact;

  const _CarStudioArtwork({
    required this.car,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final app = context.appColors;
    final accent = app.adaptiveAccent(car.carClass.themeColor, brightness);

    final content = AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (car.imageAsset != null)
              Image.asset(
                car.imageAsset!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _CarConceptStage(
                  carClass: car.carClass,
                  brand: car.brand,
                  accent: accent,
                ),
              )
            else
              _CarConceptStage(
                carClass: car.carClass,
                brand: car.brand,
                accent: accent,
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.10),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: accent.withValues(alpha: 0.55)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(car.carClass.icon, size: 12, color: accent),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              car.carClass.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (car.isRareCollector) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF59E0B), Color(0xFF0EA5E9)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome_rounded,
                              size: 11, color: Colors.white),
                          SizedBox(width: 3),
                          Text(
                            'NADİR',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.threed_rotation_rounded,
                              size: 12, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            '3D',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 8,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${car.brand} • ${car.modelYear}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    car.imageAsset == null ? 'Konsept 3D' : car.plateNumber,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}

class _CarConceptStage extends StatelessWidget {
  final CarClass carClass;
  final String brand;
  final Color accent;

  const _CarConceptStage({
    required this.carClass,
    required this.brand,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.25),
          radius: 1.05,
          colors: [
            accent.withValues(alpha: 0.34),
            const Color(0xFF141B29),
            const Color(0xFF0A0F1A),
          ],
        ),
      ),
      child: CustomPaint(
        painter: _ShowroomStagePainter(accent: accent),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.16),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.55),
                    width: 1.4,
                  ),
                ),
                child: Icon(carClass.icon, size: 34, color: accent),
              ),
              const SizedBox(height: 6),
              Text(
                brand.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShowroomStagePainter extends CustomPainter {
  final Color accent;

  const _ShowroomStagePainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.68);
    final outerRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.74,
      height: size.height * 0.38,
    );
    final innerRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.52,
      height: size.height * 0.24,
    );

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = accent.withValues(alpha: 0.35);
    canvas.drawOval(outerRect, ringPaint);

    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.white.withValues(alpha: 0.22);
    canvas.drawOval(innerRect, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _ShowroomStagePainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class _Car3DShowcaseDialog extends StatefulWidget {
  final ShowroomCar car;
  final bool isMarketListing;
  final bool canBuyFromMarket;
  final VoidCallback? onBuy;
  final VoidCallback onOpenExpertise;

  const _Car3DShowcaseDialog({
    required this.car,
    required this.isMarketListing,
    required this.canBuyFromMarket,
    required this.onBuy,
    required this.onOpenExpertise,
  });

  @override
  State<_Car3DShowcaseDialog> createState() => _Car3DShowcaseDialogState();
}

class _Car3DShowcaseDialogState extends State<_Car3DShowcaseDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turntableCtrl;
  double _rotX = 0.05;
  double _rotY = -0.10;
  bool _autoRotate = true;

  @override
  void initState() {
    super.initState();
    _turntableCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _turntableCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;
    final car = widget.car;
    final accent = app.adaptiveAccent(car.carClass.themeColor, brightness);

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      titlePadding: const EdgeInsets.fromLTRB(16, 14, 10, 0),
      title: Row(
        children: [
          Icon(Icons.threed_rotation_rounded, color: accent, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              car.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            tooltip: _autoRotate ? 'Otomatik Turu Durdur' : 'Otomatik Tur',
            onPressed: () => setState(() => _autoRotate = !_autoRotate),
            icon: Icon(
              _autoRotate ? Icons.pause_circle_outline : Icons.play_circle_outline,
              size: 20,
              color: accent,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    _autoRotate = false;
                    _rotY = (_rotY + details.delta.dx * 0.008).clamp(-0.52, 0.52);
                    _rotX = (_rotX - details.delta.dy * 0.006).clamp(-0.34, 0.34);
                  });
                },
                onDoubleTap: () {
                  setState(() {
                    _rotX = 0.05;
                    _rotY = -0.10;
                    _autoRotate = true;
                  });
                },
                child: AnimatedBuilder(
                  animation: _turntableCtrl,
                  builder: (_, __) {
                    final wave =
                        math.sin(_turntableCtrl.value * 2 * math.pi);
                    final effY = _autoRotate ? wave * 0.22 : _rotY;
                    final effX =
                        _autoRotate ? 0.05 + (wave.abs() * 0.04) : _rotX;

                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0014)
                        ..rotateX(effX)
                        ..rotateY(effY),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.28),
                              blurRadius: 18,
                              offset: Offset(-effY * 18, 10),
                            ),
                          ],
                          border: Border.all(
                            color: accent.withValues(alpha: 0.65),
                            width: 1.4,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Stack(
                            children: [
                              Transform.translate(
                                offset: Offset(effY * 10, effX * 8),
                                child: _CarStudioArtwork(
                                  car: car,
                                  compact: true,
                                ),
                              ),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment(
                                            -0.9 + effY * 1.6, -1.0),
                                        end: Alignment(0.9 + effY * 1.6, 1.0),
                                        colors: [
                                          Colors.white.withValues(alpha: 0.0),
                                          Colors.white.withValues(alpha: 0.16),
                                          Colors.white.withValues(alpha: 0.0),
                                        ],
                                        stops: const [0.25, 0.48, 0.72],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Parmakla sürükleyerek 3D açıyı çevir • Çift dokun: sıfırla',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  _angleChip('Sol 3/4', 0.05, -0.34, accent),
                  _angleChip('Ön Merkez', 0.02, 0.0, accent),
                  _angleChip('Sağ 3/4', 0.05, 0.34, accent),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _specTile(
                    context,
                    'Piyasa Değeri',
                    Formatters.formatShort(car.currentMarketValue),
                    app.positive,
                  ),
                  const SizedBox(width: 8),
                  _specTile(
                    context,
                    'Kondisyon',
                    '%${car.averageCondition}',
                    app.warning,
                  ),
                  const SizedBox(width: 8),
                  _specTile(
                    context,
                    'Prestij',
                    '+${car.prestigePoints}',
                    accent,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onOpenExpertise,
          child: Text(
            (widget.car.hasPaidExpertise || widget.car.isRestored)
                ? 'Ekspertiz'
                : 'Ekspertiz (${Formatters.formatShort(widget.car.expertiseFee)})',
          ),
        ),
        if (widget.isMarketListing && widget.onBuy != null)
          ElevatedButton(
            onPressed: widget.canBuyFromMarket ? widget.onBuy : null,
            child: Text('Satın Al (${Formatters.formatShort(car.purchasePrice)})'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Kapat'),
        ),
      ],
    );
  }

  Widget _angleChip(String label, double x, double y, Color accent) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      side: BorderSide(color: accent.withValues(alpha: 0.45)),
      onPressed: () {
        setState(() {
          _autoRotate = false;
          _rotX = x;
          _rotY = y;
        });
      },
    );
  }

  Widget _specTile(
      BuildContext context, String label, String value, Color color) {
    final cs = context.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 9.5, color: cs.onSurfaceVariant),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpertiseReportSheet extends StatelessWidget {
  final String carId;
  final ShowroomCar fallbackCar;

  const _ExpertiseReportSheet({
    required this.carId,
    required this.fallbackCar,
  });

  ShowroomCar _findLiveCar(EconomyManager mgr) {
    for (final c in mgr.clickerState.showroomState.marketAuctionCars) {
      if (c.id == carId) return c;
    }
    for (final c in mgr.clickerState.showroomState.inventoryCars) {
      if (c.id == carId) return c;
    }
    for (final slot in mgr.clickerState.showroomState.slots) {
      if (slot.car?.id == carId) return slot.car!;
    }
    return fallbackCar;
  }

  Color _conditionColor(PartCondition cond) => switch (cond) {
        PartCondition.original => const Color(0xFF10B981),
        PartCondition.localPaint => const Color(0xFFF59E0B),
        PartCondition.replaced => const Color(0xFFEF4444),
        PartCondition.repaired => const Color(0xFF8B5CF6),
      };

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return Consumer<EconomyManager>(
      builder: (context, mgr, _) {
        final car = _findLiveCar(mgr);
        final isUnlocked = car.hasPaidExpertise || car.isRestored;
        final fee = car.expertiseFee;
        final canAfford = mgr.playerCash >= fee;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Apple-style Header
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: app.info.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.fact_check_rounded,
                        color: app.info, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          car.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                            color: cs.onSurface,
                          ),
                        ),
                        Text(
                          '${car.plateNumber} • ${car.modelYear} • ${car.mileageKm} km',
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
              const SizedBox(height: 14),

              if (!isUnlocked) ...[
                // Paid Gate (Apple HIG clean card)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.surfaceCard(context, radius: 22),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          height: 132,
                          width: double.infinity,
                          child: car.imageAsset != null
                              ? Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.asset(
                                      car.imageAsset!,
                                      fit: BoxFit.cover,
                                    ),
                                    Container(
                                      color: Colors.black.withValues(alpha: 0.45),
                                      alignment: Alignment.center,
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white
                                              .withValues(alpha: 0.16),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: const Icon(Icons.lock_rounded,
                                            color: Colors.white, size: 28),
                                      ),
                                    ),
                                  ],
                                )
                              : Icon(Icons.directions_car_filled_rounded,
                                  size: 48, color: cs.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Detaylı Ekspertiz Raporu',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '10 nokta boya/değişen şeması, tramer kaydı, motor-kaporta yüzdeleri ve gizli mekanik arıza taraması.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: canAfford
                              ? () {
                                  final res = mgr.payForCarExpertise(car.id);
                                  if (!res.success && context.mounted) {
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(content: Text(res.message)),
                                      );
                                  }
                                }
                              : () => mgr.hapticLight(),
                          icon: const Icon(Icons.verified_user_rounded, size: 18),
                          label: Text(
                            'Ekspertiz Yaptır • ${Formatters.formatShort(fee)}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: canAfford
                                ? cs.primary
                                : cs.surfaceContainerHigh,
                            foregroundColor: canAfford
                                ? cs.onPrimary
                                : cs.onSurfaceVariant,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Unlocked Apple HIG Summary Strip
                Row(
                  children: [
                    _expMiniStat(
                      context,
                      'Tramer',
                      car.tramerAmount <= 0
                          ? 'Temiz'
                          : Formatters.formatShort(car.tramerAmount),
                      car.tramerAmount <= 0 ? app.positive : app.warning,
                    ),
                    const SizedBox(width: 8),
                    _expMiniStat(
                      context,
                      'Puan',
                      '${'★' * car.expertiseStars} (${car.averageCondition}%)',
                      app.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Top-Down Interactive Damage Blueprint Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.surfaceCard(context, radius: 20),
                  child: Column(
                    children: [
                      Text(
                        'ÜSTTEN HASAR & BOYA ŞEMASI',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 156,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _CarDamageBlueprintPainter(
                            parts: car.bodyParts,
                            baseColor: cs.onSurfaceVariant
                                .withValues(alpha: 0.16),
                            outlineColor: cs.outlineVariant,
                            labelColor: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: PartCondition.values
                            .map(
                              (pc) => Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: _conditionColor(pc),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    pc.label,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Motor & Kaporta Gauges
                Row(
                  children: [
                    Expanded(
                      child: _gaugeCard(
                        context,
                        'Motor',
                        car.engineCondition,
                        Icons.settings_rounded,
                        car.engineCondition >= 75
                            ? app.positive
                            : (car.engineCondition >= 50
                                ? app.warning
                                : app.negative),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _gaugeCard(
                        context,
                        'Kaporta',
                        car.bodyCondition,
                        Icons.shield_outlined,
                        car.bodyCondition >= 75
                            ? app.positive
                            : (car.bodyCondition >= 50
                                ? app.warning
                                : app.negative),
                      ),
                    ),
                  ],
                ),
                if (car.hasHiddenFlaw) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: app.negative.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: app.negative.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: app.negative, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            car.hiddenFlawTitle ?? 'Gizli Mekanik Kusur',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: app.negative,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),

                // 2-Column Clean Part Status Grid
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: car.bodyParts.map((part) {
                    final color = _conditionColor(part.condition);
                    return LayoutBuilder(
                      builder: (ctx, _) => Container(
                        width: (MediaQuery.of(ctx).size.width - 44) / 2,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: color.withValues(alpha: 0.40),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              part.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              part.condition.label,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _expMiniStat(
      BuildContext context, String label, String value, Color color) {
    final cs = context.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: AppTheme.surfaceCard(context, radius: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gaugeCard(
    BuildContext context,
    String title,
    int pct,
    IconData icon,
    Color color,
  ) {
    final cs = context.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.surfaceCard(context, radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
              Text(
                '%$pct',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: (pct / 100.0).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: cs.outlineVariant.withValues(alpha: 0.35),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Detailed horizontal Apple-style top-down car blueprint (nose pointing LEFT)
/// coloring all 10 panels live with wheels, mirrors, glass & lights.
class _CarDamageBlueprintPainter extends CustomPainter {
  final List<CarPartDetail> parts;
  final Color baseColor;
  final Color outlineColor;
  final Color labelColor;

  const _CarDamageBlueprintPainter({
    required this.parts,
    required this.baseColor,
    required this.outlineColor,
    required this.labelColor,
  });

  Color _colorFor(String partName) {
    for (final p in parts) {
      if (p.name == partName) {
        return switch (p.condition) {
          PartCondition.original => const Color(0xFF10B981),
          PartCondition.localPaint => const Color(0xFFF59E0B),
          PartCondition.replaced => const Color(0xFFEF4444),
          PartCondition.repaired => const Color(0xFF8B5CF6),
        };
      }
    }
    return baseColor;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final bodyW = (size.width - 36).clamp(210.0, 310.0);
    final bodyH = 92.0;
    final left = (size.width - bodyW) / 2;
    final top = cy - bodyH / 2;

    // Subtle 4 wheels peeking out under fenders
    final wheelPaint = Paint()..color = labelColor.withValues(alpha: 0.28);
    final wheelPositions = [
      Rect.fromLTWH(left + bodyW * 0.16, top - 6, bodyW * 0.15, 7),
      Rect.fromLTWH(left + bodyW * 0.16, top + bodyH - 1, bodyW * 0.15, 7),
      Rect.fromLTWH(left + bodyW * 0.69, top - 6, bodyW * 0.15, 7),
      Rect.fromLTWH(left + bodyW * 0.69, top + bodyH - 1, bodyW * 0.15, 7),
    ];
    for (final wr in wheelPositions) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(wr, const Radius.circular(3)),
        wheelPaint,
      );
    }

    // Chassis halo border (Şasi & Podye)
    final chassisColor = _colorFor('Şasi & Podye');
    final bodyOuter = RRect.fromRectAndCorners(
      Rect.fromLTWH(left - 5, top - 3, bodyW + 10, bodyH + 6),
      topLeft: const Radius.circular(28),
      bottomLeft: const Radius.circular(28),
      topRight: const Radius.circular(22),
      bottomRight: const Radius.circular(22),
    );
    canvas.drawRRect(
      bodyOuter,
      Paint()
        ..color = chassisColor.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      bodyOuter,
      Paint()
        ..color = chassisColor.withValues(alpha: 0.58)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    void drawPanel(Rect rect, String name, double r) {
      final c = _colorFor(name);
      final rr = RRect.fromRectAndRadius(rect, Radius.circular(r));
      canvas.drawRRect(rr, Paint()..color = c.withValues(alpha: 0.78));
      canvas.drawRRect(
        rr,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }

    final pad = 3.0;
    final x0 = left;
    final xBumperF = x0 + bodyW * 0.08;
    final xHoodEnd = x0 + bodyW * 0.31;
    final xRoofEnd = x0 + bodyW * 0.71;
    final xTrunkEnd = x0 + bodyW * 0.91;
    final xEnd = x0 + bodyW;

    // Front Bumper (left nose)
    drawPanel(
      Rect.fromLTWH(x0, top + 8, xBumperF - x0, bodyH - 16),
      'Ön Tampon',
      7,
    );
    // Subtle headlights on nose
    final hlPaint = Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(x0 + 2, top + 12, 6, 13), const Radius.circular(3)),
      hlPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(x0 + 2, top + bodyH - 25, 6, 13),
          const Radius.circular(3)),
      hlPaint,
    );

    // Front Left & Right Fenders (Sol top / Sağ bottom relative to LEFT-facing car)
    drawPanel(
      Rect.fromLTWH(xBumperF + pad, top + 1, xHoodEnd - xBumperF - pad, 13),
      'Sol Ön Çamurluk',
      5,
    );
    drawPanel(
      Rect.fromLTWH(
          xBumperF + pad, top + bodyH - 14, xHoodEnd - xBumperF - pad, 13),
      'Sağ Ön Çamurluk',
      5,
    );

    // Hood (Ön Kaput)
    drawPanel(
      Rect.fromLTWH(
          xBumperF + pad, top + 17, xHoodEnd - xBumperF - pad, bodyH - 34),
      'Ön Kaput',
      8,
    );

    // Windshield glass bar
    final glassPaint = Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(xHoodEnd + 2, top + 18, 12, bodyH - 36),
        const Radius.circular(4),
      ),
      glassPaint,
    );

    // Side wing mirrors
    final mirrorPaint = Paint()..color = labelColor.withValues(alpha: 0.45);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(xHoodEnd + 4, top - 7, 7, 9), const Radius.circular(3)),
      mirrorPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(xHoodEnd + 4, top + bodyH - 2, 7, 9),
          const Radius.circular(3)),
      mirrorPaint,
    );

    // Left & Right Doors
    drawPanel(
      Rect.fromLTWH(xHoodEnd + pad, top + 1, xRoofEnd - xHoodEnd - pad, 13),
      'Sol Kapılar',
      5,
    );
    drawPanel(
      Rect.fromLTWH(
          xHoodEnd + pad, top + bodyH - 14, xRoofEnd - xHoodEnd - pad, 13),
      'Sağ Kapılar',
      5,
    );

    // Roof (Tavan)
    drawPanel(
      Rect.fromLTWH(
          xHoodEnd + 16, top + 18, xRoofEnd - xHoodEnd - 28, bodyH - 36),
      'Tavan',
      9,
    );

    // Rear glass bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(xRoofEnd - 10, top + 19, 10, bodyH - 38),
        const Radius.circular(4),
      ),
      glassPaint,
    );

    // Trunk (Bagaj Kapağı)
    drawPanel(
      Rect.fromLTWH(
          xRoofEnd + pad, top + 14, xTrunkEnd - xRoofEnd - pad, bodyH - 28),
      'Bagaj Kapağı',
      7,
    );

    // Rear Bumper
    drawPanel(
      Rect.fromLTWH(xTrunkEnd + pad, top + 8, xEnd - xTrunkEnd - pad, bodyH - 16),
      'Arka Tampon',
      7,
    );
    // Subtle taillights
    final tlPaint = Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.85);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(xEnd - 6, top + 12, 5, 13), const Radius.circular(2.5)),
      tlPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(xEnd - 6, top + bodyH - 25, 5, 13),
          const Radius.circular(2.5)),
      tlPaint,
    );

    // Compact direction labels: ÖN (left), ARKA (right), SOL (top), SAĞ (bottom)
    final tp = TextPainter(textDirection: TextDirection.ltr);
    void paintText(String text, Offset pos, {bool centerX = false}) {
      tp.text = TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          color: labelColor.withValues(alpha: 0.58),
          letterSpacing: 0.9,
        ),
      );
      tp.layout();
      tp.paint(
        canvas,
        Offset(centerX ? pos.dx - tp.width / 2 : pos.dx, pos.dy - tp.height / 2),
      );
    }

    paintText('ÖN', Offset(x0 - 11, cy), centerX: true);
    paintText('ARKA', Offset(xEnd + 16, cy), centerX: true);
    paintText('SOL', Offset(size.width / 2, top - 16), centerX: true);
    paintText('SAĞ', Offset(size.width / 2, top + bodyH + 16), centerX: true);
  }

  @override
  bool shouldRepaint(covariant _CarDamageBlueprintPainter oldDelegate) =>
      oldDelegate.parts != parts || oldDelegate.labelColor != labelColor;
}

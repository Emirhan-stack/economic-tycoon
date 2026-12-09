import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/showroom_models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class AutoGallerySheet extends StatefulWidget {
  const AutoGallerySheet({super.key});

  @override
  State<AutoGallerySheet> createState() => _AutoGallerySheetState();
}

class _AutoGallerySheetState extends State<AutoGallerySheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
              padding: const EdgeInsets.fromLTRB(18, 4, 12, 8),
              child: Row(
                children: [
                  Icon(Icons.directions_car_filled_rounded,
                      color: app.info, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Oto Galeri & Lüks Showroom',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                        Text(
                          'Al • Restore Et • Vitrinde Sergile • Kârla Sat',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _openBarnFindDialog(context, manager),
                    tooltip: 'Hurdalık Keşfi',
                    icon: Icon(Icons.manage_search_rounded, color: app.warning),
                  ),
                  IconButton(
                    onPressed: () => _openLiveAuctionDialog(context, manager),
                    tooltip: 'Canlı Müzayede',
                    icon: Icon(Icons.gavel_rounded, color: app.accentPurple),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  _statPill(
                    context,
                    'Vitrin Değeri',
                    Formatters.formatShort(s.totalShowroomValue),
                    app.info,
                  ),
                  const SizedBox(width: 8),
                  _statPill(
                    context,
                    'Prestij',
                    '${s.totalPrestigeScore} Puan',
                    app.warning,
                  ),
                  const SizedBox(width: 8),
                  _statPill(
                    context,
                    'Satılan',
                    '${s.totalCarsSold} Araç',
                    app.positive,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TabBar(
              controller: _tabController,
              indicatorColor: cs.primary,
              labelColor: cs.primary,
              unselectedLabelColor: cs.onSurfaceVariant,
              dividerColor: cs.outlineVariant,
              tabs: [
                Tab(text: 'Vitrin (${s.displayedCars.length})'),
                Tab(text: 'Pazar (${s.marketAuctionCars.length})'),
                Tab(text: 'Garaj (${s.inventoryCars.length})'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildShowroomTab(context, manager, s),
                  _buildMarketTab(context, manager, s),
                  _buildInventoryTab(context, manager, s),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statPill(
      BuildContext context, String title, String val, Color color) {
    final cs = context.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 9.5, color: cs.onSurfaceVariant),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                val,
                maxLines: 1,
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

  Widget _buildShowroomTab(
      BuildContext context, EconomyManager manager, ShowroomState s) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final vip = s.activeVIPOffer;

    return ListView(
      padding: const EdgeInsets.all(16),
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
        if (!s.isLuxuryShowroomUnlocked)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.surfaceCard(
              context,
              radius: 14,
              backgroundColor: app.accentPurple.withValues(alpha: 0.08),
              borderColor: app.warning.withValues(alpha: 0.45),
            ),
            child: Row(
              children: [
                Icon(Icons.workspace_premium_rounded, color: app.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Lüks & Hiper Araç Lisansı',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface)),
                      Text('Bugatti, Ferrari, Koenigsegg modellerini aç!',
                          style: TextStyle(
                              fontSize: 11, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: manager.playerCash >= s.luxuryShowroomUnlockCost
                      ? manager.unlockLuxuryShowroom
                      : null,
                  child:
                      Text(Formatters.formatShort(s.luxuryShowroomUnlockCost)),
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

  Widget _buildMarketTab(
      BuildContext context, EconomyManager manager, ShowroomState s) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'İkinci El & Fırsat Pazarı',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: cs.onSurfaceVariant),
              ),
            ),
            TextButton.icon(
              onPressed: manager.refreshAuctionMarket,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Yenile'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...s.marketAuctionCars.map((car) {
          final canBuy = manager.playerCash >= car.purchasePrice;
          final carColor =
              app.adaptiveAccent(car.carClass.themeColor, brightness);
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.surfaceCard(
              context,
              radius: 16,
              borderColor: carColor.withValues(alpha: 0.35),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (car.imageAsset != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          car.imageAsset!,
                          width: 54,
                          height: 36,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Icon(car.carClass.icon, color: carColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        car.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${'★' * car.expertiseStars} (${car.averageCondition}%)',
                      style: TextStyle(fontSize: 11.5, color: app.warning),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${car.modelYear} • ${car.carClass.title} • ${car.expertiseGrade}',
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
                if (car.hasHiddenFlaw)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '⚠️ ${car.hiddenFlawTitle ?? 'Mekanik Kusur Mevcut'}',
                      style: TextStyle(fontSize: 11, color: app.warning),
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Alış: ${Formatters.formatShort(car.purchasePrice)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurface),
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Tavan Değer: ${Formatters.formatShort(car.baseMarketValue)}',
                              style: TextStyle(
                                  fontSize: 11, color: app.positive),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showExpertiseDialog(context, car),
                      child: const Text('Ekspertiz'),
                    ),
                    ElevatedButton(
                      onPressed:
                          canBuy ? () => manager.buyAuctionCar(car) : null,
                      child: const Text('Satın Al'),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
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
      padding: const EdgeInsets.all(16),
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

    final mult = manager.clickerState.showroomState.synergySaleMultiplier;
    final salePrice = car.currentMarketValue * mult;
    final profit = salePrice - car.purchasePrice;
    final canRestore = !car.isRestored &&
        !car.isRestoring &&
        manager.playerCash >= car.restorationCost;
    final emptySlot = manager.clickerState.showroomState.slots
        .where((s) => s.isUnlocked && s.car == null)
        .firstOrNull;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.surfaceCard(
        context,
        radius: 16,
        borderColor: carColor.withValues(alpha: 0.35),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (car.imageAsset != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    car.imageAsset!,
                    width: 54,
                    height: 36,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Icon(car.carClass.icon, color: carColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  car.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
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
          const SizedBox(height: 6),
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
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${car.name} • Ekspertiz',
            style: const TextStyle(fontSize: 16)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Plaka: ${car.plateNumber} • ${car.modelYear} • ${car.mileageKm} km',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(
                  'Motor: %${car.engineCondition} • Kaporta: %${car.bodyCondition} • Tramer: ${Formatters.formatCurrency(car.tramerAmount)}',
                  style: TextStyle(fontSize: 12, color: app.warning),
                ),
                if (car.hasHiddenFlaw)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '⚠️ ${car.hiddenFlawTitle ?? 'Gizli Mekanik Kusur'}',
                      style: TextStyle(fontSize: 12, color: app.negative),
                    ),
                  ),
                Divider(color: cs.outlineVariant, height: 18),
                ...car.bodyParts.map(
                  (part) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(part.name,
                              style: TextStyle(
                                  fontSize: 12.5, color: cs.onSurface)),
                        ),
                        Text(
                          part.condition.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: app.adaptiveAccent(
                                part.condition.color, brightness),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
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
    final rng = Random();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setStateDlg) {
          final cs = ctx.colorScheme;
          final app = ctx.appColors;
          final canBid = manager.playerCash >= currentBid + 50000;
          return AlertDialog(
            title: const Text('Canlı Müzayede Arenası'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
}

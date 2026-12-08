import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/showroom_models.dart';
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
    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final s = manager.clickerState.showroomState;
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0B1120),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                child: Row(
                  children: [
                    const Icon(Icons.directions_car_filled_rounded,
                        color: Colors.cyanAccent, size: 24),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Oto Galeri & Lüks Showroom',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Al • Restore Et • Vitrinde Sergile • Kârla Sat',
                            style: TextStyle(
                                fontSize: 11, color: Colors.white60),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openBarnFindDialog(context, manager),
                      tooltip: 'Hurdalık Keşfi',
                      icon: const Icon(Icons.manage_search_rounded,
                          color: Colors.amberAccent),
                    ),
                    IconButton(
                      onPressed: () => _openLiveAuctionDialog(context, manager),
                      tooltip: 'Canlı Müzayede',
                      icon: const Icon(Icons.gavel_rounded,
                          color: Colors.purpleAccent),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    _statPill('Vitrin Değeri',
                        Formatters.formatShort(s.totalShowroomValue), Colors.cyanAccent),
                    const SizedBox(width: 8),
                    _statPill('Prestij', '${s.totalPrestigeScore} Puan',
                        Colors.amberAccent),
                    const SizedBox(width: 8),
                    _statPill('Satılan', '${s.totalCarsSold} Araç',
                        Colors.greenAccent),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.cyanAccent,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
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
                    _buildShowroomTab(manager, s),
                    _buildMarketTab(manager, s),
                    _buildInventoryTab(manager, s),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statPill(String title, String val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 9.5, color: Colors.white54)),
            Text(val,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildShowroomTab(EconomyManager manager, ShowroomState s) {
    final vip = s.activeVIPOffer;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (vip != null && !vip.isExpired)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.amber.withOpacity(0.25),
                  Colors.green.withOpacity(0.15)
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amberAccent),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '👑 ${vip.title} (${vip.customerName})',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.amberAccent),
                ),
                const SizedBox(height: 4),
                Text(vip.descriptionText,
                    style: const TextStyle(fontSize: 12, color: Colors.white)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      Formatters.formatShort(vip.cashOfferAmount),
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.greenAccent),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: manager.declineVIPOffer,
                      child: const Text('Reddet',
                          style: TextStyle(color: Colors.redAccent)),
                    ),
                    ElevatedButton(
                      onPressed: manager.acceptVIPOffer,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E)),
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
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withOpacity(0.25),
                  Colors.amber.withOpacity(0.15)
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amberAccent.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.workspace_premium_rounded,
                    color: Colors.amberAccent),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Lüks & Hiper Araç Lisansı',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      Text('Bugatti, Ferrari, Koenigsegg modellerini aç!',
                          style:
                              TextStyle(fontSize: 11, color: Colors.white70)),
                    ],
                  ),
                ),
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
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_rounded, color: Colors.white38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Vitrin Slotu #${slot.id}',
                        style: const TextStyle(color: Colors.white60)),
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
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.cyanAccent.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_circle_outline_rounded,
                      color: Colors.cyanAccent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Vitrin Slotu #${slot.id} (Boş) — Garajdan araç yerleştir',
                      style: const TextStyle(
                          fontSize: 12.5, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            );
          }
          return _buildCarCard(
            manager: manager,
            car: car,
            inShowroomSlotId: slot.id,
          );
        }),
      ],
    );
  }

  Widget _buildMarketTab(EconomyManager manager, ShowroomState s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text('İkinci El & Fırsat Pazarı',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white70)),
            const Spacer(),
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
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: car.carClass.themeColor.withOpacity(0.4)),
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
                      Icon(car.carClass.icon, color: car.carClass.themeColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        car.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      '${'★' * car.expertiseStars} (${car.averageCondition}%)',
                      style: const TextStyle(
                          fontSize: 11.5, color: Colors.amberAccent),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${car.modelYear} • ${car.carClass.title} • ${car.expertiseGrade}',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white60),
                ),
                if (car.hasHiddenFlaw)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '⚠️ ${car.hiddenFlawTitle ?? 'Mekanik Kusur Mevcut'}',
                      style: const TextStyle(
                          fontSize: 11, color: Colors.orangeAccent),
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alış: ${Formatters.formatShort(car.purchasePrice)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        Text(
                          'Tavan Değer: ${Formatters.formatShort(car.baseMarketValue)}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.greenAccent),
                        ),
                      ],
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _showExpertiseDialog(context, car),
                      child: const Text('Ekspertiz'),
                    ),
                    ElevatedButton(
                      onPressed:
                          canBuy ? () => manager.buyAuctionCar(car) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF22C55E),
                        foregroundColor: Colors.white,
                      ),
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

  Widget _buildInventoryTab(EconomyManager manager, ShowroomState s) {
    if (s.inventoryCars.isEmpty) {
      return const Center(
        child: Text(
          'Garajınız boş. Pazardan araç satın alabilirsiniz.',
          style: TextStyle(color: Colors.white60),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: s.inventoryCars
          .map((car) => _buildCarCard(manager: manager, car: car))
          .toList(),
    );
  }

  Widget _buildCarCard({
    required EconomyManager manager,
    required ShowroomCar car,
    int? inShowroomSlotId,
  }) {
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
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: car.carClass.themeColor.withOpacity(0.4)),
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
                Icon(car.carClass.icon, color: car.carClass.themeColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  car.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                car.isRestored
                    ? 'Restore ✓'
                    : (car.isRestoring
                        ? '${car.remainingRestoreSeconds().ceil()}s'
                        : '${car.averageCondition}%'),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: car.isRestored
                      ? Colors.greenAccent
                      : Colors.amberAccent,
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
              color: profit >= 0 ? Colors.greenAccent : Colors.redAccent,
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
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.white,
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
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0E1629),
        title: Text('${car.name} • Ekspertiz',
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Plaka: ${car.plateNumber} • ${car.modelYear} • ${car.mileageKm} km',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                Text(
                  'Motor: %${car.engineCondition} • Kaporta: %${car.bodyCondition} • Tramer: ${Formatters.formatCurrency(car.tramerAmount)}',
                  style: const TextStyle(fontSize: 12, color: Colors.amberAccent),
                ),
                if (car.hasHiddenFlaw)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '⚠️ ${car.hiddenFlawTitle ?? 'Gizli Mekanik Kusur'}',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.redAccent),
                    ),
                  ),
                const Divider(color: Colors.white24),
                ...car.bodyParts.map(
                  (part) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(part.name,
                              style: const TextStyle(
                                  fontSize: 12.5, color: Colors.white)),
                        ),
                        Text(
                          part.condition.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: part.condition.color,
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
    const cost = 500000.0;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0E1629),
        title: const Text('Gizli Ahır & Hurdalık Keşfi',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Terk edilmiş eski garajlarda nadir klasik veya süper spor araçlar arayabilirsin. Keşif maliyeti: ${Formatters.formatShort(cost)}',
          style: const TextStyle(color: Colors.white70),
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
    final pool = ShowroomState.generateSampleAuctionCars(isLuxuryUnlocked: true);
    final car = pool.first;
    double currentBid = car.purchasePrice * 0.85;
    final rng = Random();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setStateDlg) {
          final canBid = manager.playerCash >= currentBid + 50000;
          return AlertDialog(
            backgroundColor: const Color(0xFF0E1629),
            title: const Text('Canlı Müzayede Arenası',
                style: TextStyle(color: Colors.white)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(car.name,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.amberAccent)),
                const SizedBox(height: 4),
                Text(
                    'Piyasa Tavanı: ${Formatters.formatShort(car.baseMarketValue)}',
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 10),
                Text('Mevcut Teklif: ${Formatters.formatShort(currentBid)}',
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.greenAccent)),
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

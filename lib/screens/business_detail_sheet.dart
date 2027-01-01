import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/business_models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'auto_gallery_sheet.dart';

class BusinessDetailSheet extends StatelessWidget {
  final String businessId;

  const BusinessDetailSheet({super.key, required this.businessId});

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final business = manager.clickerState.businesses
            .firstWhere((b) => b.id == businessId);
        final upgradeCost = manager.getBusinessUpgradeCost(business);
        final canUpgrade = !business.isUnderConstruction &&
            manager.playerCash >= upgradeCost;
        final hourlyNet = manager.getBusinessPassiveIncomePerHour(business);
        final remSec = business.remainingUpgradeSeconds().ceil();

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(business.icon,
                      color: cs.onPrimaryContainer, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        business.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        '${business.category} • Sv. ${business.level}',
                        style: TextStyle(
                            fontSize: 12, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Finansal Özet & Yükseltme
            Container(
              padding: const EdgeInsets.all(14),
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
                              'SAATLİK NET CİRO',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                business.id == 'auto_gallery'
                                    ? (business.level > 0
                                        ? '+%${((manager.autoGallerySaleBonusMultiplier - 1) * 100).round()} Araç Satış Bonusu'
                                        : 'Ticaret & Al-Sat Sinerjisi')
                                    : '${Formatters.formatCurrency(hourlyNet)}/saat',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: app.positive,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (business.totalRevenueGenerated > 0) ...[
                        const SizedBox(width: 10),
                        Flexible(
                          flex: 0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'TOPLAM HASILAT',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  Formatters.formatShort(
                                      business.totalRevenueGenerated),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (business.id == 'auto_gallery') ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: app.info.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: app.info.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.directions_car_filled_rounded,
                              size: 18, color: app.info),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Holding Sinerjisi: Restorasyon %${(manager.autoGalleryRestoreSpeedDiscount * 100).round()} daha hızlı • Satış +%${((manager.autoGallerySaleBonusMultiplier - 1) * 100).round()}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: cs.surfaceContainerLow,
                                showDragHandle: true,
                                useSafeArea: true,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(24)),
                                ),
                                builder: (_) => const FractionallySizedBox(
                                  heightFactor: 0.96,
                                  child: AutoGallerySheet(),
                                ),
                              );
                            },
                            child: const Text('Vitrine Git →'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: canUpgrade
                          ? () => manager.unlockOrUpgradeBusiness(business.id)
                          : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 12),
                      ),
                      icon: Icon(business.isUnderConstruction
                          ? Icons.hourglass_top_rounded
                          : Icons.upgrade_rounded),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          business.isUnderConstruction
                              ? 'İnşaat Devam Ediyor (${remSec}s)'
                              : (business.level == 0
                                  ? 'İşletmeyi Aç (${Formatters.formatShort(upgradeCost)})'
                                  : 'Seviye ${business.level + 1}\'e Yükselt (${Formatters.formatShort(upgradeCost)})'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Lokasyon Seçimi
            if (business.level > 0) ...[
              Text(
                'ŞUBE LOKASYONU',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ...BusinessLocation.values.map((loc) {
                final isCurrent = business.selectedLocation == loc;
                final moveCost = business.baseCost * loc.costFactor;
                final canMove = !isCurrent && manager.playerCash >= moveCost;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.surfaceCard(
                    context,
                    radius: 14,
                    backgroundColor: isCurrent
                        ? cs.primaryContainer.withValues(alpha: 0.45)
                        : cs.surfaceContainer,
                    borderColor: isCurrent ? cs.primary : cs.outlineVariant,
                  ),
                  child: Row(
                    children: [
                      Icon(loc.icon,
                          color: isCurrent ? cs.primary : cs.onSurfaceVariant),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${loc.fullTitle} (${loc.multiplier}x)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              loc.descriptionText,
                              style: TextStyle(
                                  fontSize: 11, color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isCurrent)
                        Icon(Icons.check_circle_rounded, color: app.positive)
                      else
                        TextButton(
                          onPressed: canMove
                              ? () => manager.changeBusinessLocation(
                                  business.id, loc)
                              : null,
                          child: Text(
                            moveCost <= 0
                                ? 'Taşı'
                                : Formatters.formatShort(moveCost),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: canMove
                                  ? cs.primary
                                  : cs.onSurfaceVariant
                                      .withValues(alpha: 0.45),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],

            // İş Modeli / Şube Seçimi
            if (business.branchOptions != null && business.level > 0) ...[
              Text(
                'İŞ MODELİ / ŞUBE TÜRÜ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ...business.branchOptions!.map((opt) {
                final selected = business.selectedBranch == opt.name;
                return GestureDetector(
                  onTap: () =>
                      manager.selectBusinessBranch(business.id, opt.name),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: AppTheme.surfaceCard(
                      context,
                      radius: 14,
                      backgroundColor: selected
                          ? cs.secondaryContainer.withValues(alpha: 0.45)
                          : cs.surfaceContainer,
                      borderColor:
                          selected ? cs.secondary : cs.outlineVariant,
                    ),
                    child: Row(
                      children: [
                        Icon(opt.icon,
                            color: selected
                                ? cs.secondary
                                : cs.onSurfaceVariant),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                opt.name,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                opt.descriptionText,
                                style: TextStyle(
                                    fontSize: 11, color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          Icon(Icons.check_circle_rounded, color: cs.secondary),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],

            // Ekipmanlar & Geliştirmeler
            if (business.level > 0 && business.activeItems.isNotEmpty) ...[
              Text(
                'EKİPMAN & YATIRIMLAR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ...business.activeItems.map((item) {
                final canBuy =
                    !item.isPurchased && manager.playerCash >= item.cost;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.surfaceCard(context, radius: 14),
                  child: Row(
                    children: [
                      Icon(item.icon,
                          color:
                              item.isPurchased ? app.positive : app.warning),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                            if (item.incomeBonusPerHour > 0)
                              Text(
                                '+${Formatters.formatShort(item.incomeBonusPerHour)}/saat',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: app.positive,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (item.isPurchased)
                        Text(
                          'Alındı ✓',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: app.positive,
                          ),
                        )
                      else
                        ElevatedButton(
                          onPressed: canBuy
                              ? () =>
                                  manager.buyBusinessItem(business.id, item.id)
                              : null,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          child: Text(
                            Formatters.formatShort(item.cost),
                            style: const TextStyle(
                                fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ],

            // Yönetici Atama
            if (business.level > 0 &&
                manager.executivePool.hiredExecutives.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'ATANMIŞ YÖNETİCİ / CEO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ...manager.executivePool.hiredExecutives.map((exec) {
                final assignedHere = business.assignedExecutiveId == exec.id;
                final roleColor =
                    app.adaptiveAccent(exec.role.themeColor, brightness);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: AppTheme.surfaceCard(
                    context,
                    radius: 12,
                    backgroundColor: assignedHere
                        ? roleColor.withValues(alpha: 0.12)
                        : cs.surfaceContainer,
                    borderColor: assignedHere ? roleColor : cs.outlineVariant,
                  ),
                  child: Row(
                    children: [
                      Icon(exec.role.icon, color: roleColor),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${exec.name} (Sv.${exec.level})',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              exec.role.shortTitle,
                              style: TextStyle(
                                  fontSize: 11, color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          if (assignedHere) {
                            manager.unassignExecutive(business.id);
                          } else {
                            manager.assignExecutive(exec.id, business.id);
                          }
                        },
                        child: Text(assignedHere ? 'Görevden Al' : 'Ata'),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        );
      },
    );
  }
}

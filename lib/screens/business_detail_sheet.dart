import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/business_models.dart';
import '../utils/formatters.dart';

class BusinessDetailSheet extends StatelessWidget {
  final String businessId;

  const BusinessDetailSheet({super.key, required this.businessId});

  @override
  Widget build(BuildContext context) {
    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final business = manager.clickerState.businesses
            .firstWhere((b) => b.id == businessId);
        final upgradeCost = manager.getBusinessUpgradeCost(business);
        final canUpgrade = !business.isUnderConstruction &&
            manager.playerCash >= upgradeCost;
        final hourlyNet = manager.getBusinessPassiveIncomePerHour(business);
        final remSec = business.remainingUpgradeSeconds().ceil();

        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0B1120),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.purpleAccent.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(business.icon,
                        color: Colors.purpleAccent, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          business.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${business.category} • Sv. ${business.level}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white60),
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
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'SAATLİK NET CİRO',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white54),
                            ),
                            Text(
                              business.id == 'auto_gallery'
                                  ? 'Ticaret & Al-Sat Geliri'
                                  : '${Formatters.formatCurrency(hourlyNet)}/saat',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF22C55E),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (business.totalRevenueGenerated > 0)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'TOPLAM HASILAT',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white54),
                              ),
                              Text(
                                Formatters.formatShort(
                                    business.totalRevenueGenerated),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: canUpgrade
                            ? () => manager.unlockOrUpgradeBusiness(business.id)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E),
                          disabledBackgroundColor:
                              Colors.white.withOpacity(0.08),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: Icon(business.isUnderConstruction
                            ? Icons.hourglass_top_rounded
                            : Icons.upgrade_rounded),
                        label: Text(
                          business.isUnderConstruction
                              ? 'İnşaat Devam Ediyor (${remSec}s)'
                              : (business.level == 0
                                  ? 'İşletmeyi Aç (${Formatters.formatShort(upgradeCost)})'
                                  : 'Seviye ${business.level + 1}\'e Yükselt (${Formatters.formatShort(upgradeCost)})'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Lokasyon Seçimi
              if (business.level > 0) ...[
                const Text(
                  'ŞUBE LOKASYONU',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 8),
                ...BusinessLocation.values.map((loc) {
                  final isCurrent = business.selectedLocation == loc;
                  final moveCost = business.baseCost * loc.costFactor;
                  final canMove =
                      !isCurrent && manager.playerCash >= moveCost;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? Colors.purpleAccent.withOpacity(0.15)
                          : Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCurrent
                            ? Colors.purpleAccent
                            : Colors.white.withOpacity(0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(loc.icon,
                            color:
                                isCurrent ? Colors.purpleAccent : Colors.white60),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${loc.fullTitle} (${loc.multiplier}x)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                loc.descriptionText,
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.white60),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (isCurrent)
                          const Icon(Icons.check_circle_rounded,
                              color: Colors.greenAccent)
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
                                    ? Colors.cyanAccent
                                    : Colors.white30,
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
                const Text(
                  'İŞ MODELİ / ŞUBE TÜRÜ',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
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
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.blueAccent.withOpacity(0.16)
                            : Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? Colors.blueAccent
                              : Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(opt.icon,
                              color: selected
                                  ? Colors.blueAccent
                                  : Colors.white60),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  opt.name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  opt.descriptionText,
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.white60),
                                ),
                              ],
                            ),
                          ),
                          if (selected)
                            const Icon(Icons.check_circle_rounded,
                                color: Colors.blueAccent),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
              ],

              // Ekipmanlar & Geliştirmeler
              if (business.level > 0 && business.activeItems.isNotEmpty) ...[
                const Text(
                  'EKİPMAN & YATIRIMLAR',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 8),
                ...business.activeItems.map((item) {
                  final canBuy =
                      !item.isPurchased && manager.playerCash >= item.cost;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(item.icon,
                            color: item.isPurchased
                                ? Colors.greenAccent
                                : Colors.amberAccent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              if (item.incomeBonusPerHour > 0)
                                Text(
                                  '+${Formatters.formatShort(item.incomeBonusPerHour)}/saat',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF22C55E),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (item.isPurchased)
                          const Text(
                            'Alındı ✓',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.greenAccent,
                            ),
                          )
                        else
                          ElevatedButton(
                            onPressed: canBuy
                                ? () => manager.buyBusinessItem(
                                    business.id, item.id)
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              disabledBackgroundColor:
                                  Colors.white.withOpacity(0.08),
                              foregroundColor: Colors.black,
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
                const Text(
                  'ATANMIŞ YÖNETİCİ / CEO',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 8),
                ...manager.executivePool.hiredExecutives.map((exec) {
                  final assignedHere =
                      business.assignedExecutiveId == exec.id;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: assignedHere
                          ? exec.role.themeColor.withOpacity(0.16)
                          : Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: assignedHere
                            ? exec.role.themeColor
                            : Colors.white12,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(exec.role.icon, color: exec.role.themeColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${exec.name} (Sv.${exec.level})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                              Text(
                                exec.role.shortTitle,
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.white60),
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
          ),
        );
      },
    );
  }
}

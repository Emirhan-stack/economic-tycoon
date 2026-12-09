import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class ExecutiveBoardModal extends StatelessWidget {
  const ExecutiveBoardModal({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final pool = manager.executivePool;

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
          children: [
            Row(
              children: [
                Icon(Icons.groups_rounded, color: app.warning, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Yönetim Kurulu & Headhunting',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        'CMO, CFO, COO ve CEO transfer et, işletmelere ata',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    final res = manager.forceRefreshScoutPool();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(res.message)),
                    );
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Yenile'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'TRANSFER HAVUZU',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...pool.availableCandidates.map((cand) {
              final canHire = manager.playerCash >= cand.hiringCost;
              final roleColor =
                  app.adaptiveAccent(cand.role.themeColor, brightness);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(
                  context,
                  radius: 16,
                  borderColor: roleColor.withValues(alpha: 0.35),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(cand.role.icon, color: roleColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${cand.name} • Sv.${cand.level}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cand.role.shortTitle,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: roleColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cand.bio,
                      style: TextStyle(
                          fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cand.role.perkDescription,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: app.positive),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Maaş: ${Formatters.formatShort(cand.monthlySalary)}/ay',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 11, color: cs.onSurfaceVariant),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: canHire
                              ? () {
                                  final res = manager.hireExecutive(cand.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(res.message)),
                                  );
                                }
                              : null,
                          child: Text(
                              'Transfer Et (${Formatters.formatShort(cand.hiringCost)})'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            if (pool.hiredExecutives.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'KADRODAKİ YÖNETİCİLER',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ...pool.hiredExecutives.map((exec) {
                final roleColor =
                    app.adaptiveAccent(exec.role.themeColor, brightness);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.surfaceCard(context, radius: 14),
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
                              exec.assignedBusinessId != null
                                  ? 'Görevde (${exec.assignedBusinessId})'
                                  : 'Boşta — İşletme detayından atayın',
                              style: TextStyle(
                                  fontSize: 11, color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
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

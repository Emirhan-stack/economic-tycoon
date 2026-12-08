import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../utils/formatters.dart';

class ExecutiveBoardModal extends StatelessWidget {
  const ExecutiveBoardModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final pool = manager.executivePool;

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
                  const Icon(Icons.groups_rounded,
                      color: Colors.amberAccent, size: 26),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Yönetim Kurulu & Headhunting',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'CMO, CFO, COO ve CEO transfer et, işletmelere ata',
                          style: TextStyle(fontSize: 11, color: Colors.white60),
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
              const Text(
                'TRANSFER HAVUZU',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54),
              ),
              const SizedBox(height: 8),
              ...pool.availableCandidates.map((cand) {
                final canHire = manager.playerCash >= cand.hiringCost;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: cand.role.themeColor.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(cand.role.icon, color: cand.role.themeColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${cand.name} • Sv.${cand.level}',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            cand.role.shortTitle,
                            style: TextStyle(
                                fontSize: 11, color: cand.role.themeColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cand.bio,
                        style: const TextStyle(
                            fontSize: 11.5, color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cand.role.perkDescription,
                        style: const TextStyle(
                            fontSize: 11, color: Colors.greenAccent),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            'Maaş: ${Formatters.formatShort(cand.monthlySalary)}/ay',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.white60),
                          ),
                          const Spacer(),
                          ElevatedButton(
                            onPressed: canHire
                                ? () {
                                    final res =
                                        manager.hireExecutive(cand.id);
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
                const Text(
                  'KADRODAKİ YÖNETİCİLER',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white54),
                ),
                const SizedBox(height: 8),
                ...pool.hiredExecutives.map((exec) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(14),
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
                                exec.assignedBusinessId != null
                                    ? 'Görevde (${exec.assignedBusinessId})'
                                    : 'Boşta — İşletme detayından atayın',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.white60),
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
          ),
        );
      },
    );
  }
}

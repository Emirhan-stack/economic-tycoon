import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/bank_loan_models.dart';
import '../utils/formatters.dart';

class BankLoanModal extends StatelessWidget {
  const BankLoanModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final bank = manager.bankState;
        final rating = bank.rating;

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
                  Icon(rating.icon, color: rating.color, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Merkez Bankası & Kredi Masası',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Findeks Notu: ${bank.creditScore} (${rating.title})',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: rating.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('TOPLAM BORÇ',
                              style: TextStyle(
                                  fontSize: 10, color: Colors.white54)),
                          Text(
                            Formatters.formatShort(bank.totalOutstandingDebt),
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('AYLIK TAKSİT',
                              style: TextStyle(
                                  fontSize: 10, color: Colors.white54)),
                          Text(
                            Formatters.formatShort(
                                bank.totalMonthlyDebtObligation),
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.orangeAccent),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'KREDİ PAKETLERİ',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54),
              ),
              const SizedBox(height: 8),
              ...LoanPackageTier.predefinedTiers.map((pkg) {
                final eligible = bank.creditScore >= pkg.minRequiredCreditScore;
                final quickAmount = pkg.maxBorrowAmount * 0.25;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: pkg.themeColor.withOpacity(0.35)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(pkg.icon, color: pkg.themeColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              pkg.title,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            'Min: ${pkg.minRequiredCreditScore}',
                            style: TextStyle(
                              fontSize: 11,
                              color: eligible
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pkg.subtitle,
                        style: const TextStyle(
                            fontSize: 11.5, color: Colors.white60),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            '${pkg.termMonths} Ay • %${(pkg.baseMonthlyInterestRate * 100).toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 11.5, color: Colors.white70),
                          ),
                          const Spacer(),
                          ElevatedButton(
                            onPressed: eligible
                                ? () {
                                    final res = manager.borrowLoan(
                                        pkg, quickAmount);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(res.message)),
                                    );
                                  }
                                : null,
                            child: Text(
                                '${Formatters.formatShort(quickAmount)} Çek'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              if (bank.activeLoans.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'AKTİF KREDİLER',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white54),
                ),
                const SizedBox(height: 8),
                ...bank.activeLoans.map((loan) {
                  final canPayOff =
                      manager.playerCash >= loan.remainingPrincipal;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(loan.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              Text(
                                'Kalan: ${Formatters.formatShort(loan.remainingPrincipal)} (${loan.remainingMonths} ay)',
                                style: const TextStyle(
                                    fontSize: 11.5, color: Colors.white60),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: canPayOff
                              ? () => manager.payOffLoanEarly(loan.id)
                              : null,
                          child: const Text('Erken Kapat'),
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

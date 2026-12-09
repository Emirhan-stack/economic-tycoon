import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/bank_loan_models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class BankLoanModal extends StatefulWidget {
  const BankLoanModal({super.key});

  @override
  State<BankLoanModal> createState() => _BankLoanModalState();
}

class _BankLoanModalState extends State<BankLoanModal> {
  final Map<String, double> _selectedAmounts = {};

  double _amountFor(LoanPackageTier pkg) =>
      _selectedAmounts[pkg.id] ?? (pkg.maxBorrowAmount * 0.25);

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final brightness = Theme.of(context).brightness;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final bank = manager.bankState;
        final rating = bank.rating;
        final ratingColor = app.adaptiveAccent(rating.color, brightness);

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
          children: [
            Row(
              children: [
                Icon(rating.icon, color: ratingColor, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Merkez Bankası & Kredi Masası',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        'Findeks Notu: ${bank.creditScore} (${rating.title})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: ratingColor,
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
              decoration: AppTheme.surfaceCard(context, radius: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TOPLAM BORÇ',
                            style: TextStyle(
                                fontSize: 10, color: cs.onSurfaceVariant)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            Formatters.formatShort(bank.totalOutstandingDebt),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('AYLIK TAKSİT',
                            style: TextStyle(
                                fontSize: 10, color: cs.onSurfaceVariant)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            Formatters.formatShort(
                                bank.totalMonthlyDebtObligation),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: app.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'KREDİ PAKETLERİ',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...LoanPackageTier.predefinedTiers.map((pkg) {
              final eligible = bank.creditScore >= pkg.minRequiredCreditScore;
              final minAmt = pkg.maxBorrowAmount * 0.05;
              final chosenAmt = _amountFor(pkg).clamp(minAmt, pkg.maxBorrowAmount);
              final effRate = math.max(
                0.004,
                pkg.baseMonthlyInterestRate *
                    (1.0 - rating.interestDiscountPercent),
              );
              final totalRepay =
                  chosenAmt + (chosenAmt * effRate * pkg.termMonths);
              final monthlyInstallment = totalRepay / pkg.termMonths;
              final pkgColor =
                  app.adaptiveAccent(pkg.themeColor, brightness);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(
                  context,
                  radius: 16,
                  borderColor: pkgColor.withValues(alpha: 0.35),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(pkg.icon, color: pkgColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            pkg.title,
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
                          'Min: ${pkg.minRequiredCreditScore}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: eligible ? app.positive : app.negative,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pkg.subtitle,
                      style:
                          TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Seçilen: ${Formatters.formatShort(chosenAmt)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          'Taksit: ${Formatters.formatShort(monthlyInstallment)}/ay',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: app.warning,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: chosenAmt,
                      min: minAmt,
                      max: pkg.maxBorrowAmount,
                      divisions: 19,
                      activeColor: eligible ? cs.primary : cs.outline,
                      onChanged: eligible
                          ? (val) =>
                              setState(() => _selectedAmounts[pkg.id] = val)
                          : null,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${pkg.termMonths} Ay • %${(effRate * 100).toStringAsFixed(2)}/ay',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 11, color: cs.onSurfaceVariant),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: eligible
                              ? () {
                                  final res =
                                      manager.borrowLoan(pkg, chosenAmt);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(res.message)),
                                  );
                                }
                              : null,
                          child:
                              Text('${Formatters.formatShort(chosenAmt)} Çek'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            if (bank.activeLoans.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'AKTİF KREDİLER',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ...bank.activeLoans.map((loan) {
                final canPayOff = manager.playerCash >= loan.remainingPrincipal;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.surfaceCard(context, radius: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loan.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              'Kalan: ${Formatters.formatShort(loan.remainingPrincipal)} (${loan.remainingMonths} ay)',
                              style: TextStyle(
                                  fontSize: 11.5, color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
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
        );
      },
    );
  }
}

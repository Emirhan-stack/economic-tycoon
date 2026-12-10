import 'dart:async';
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
  Timer? _cooldownTicker;

  @override
  void initState() {
    super.initState();
    _cooldownTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final rem = context.read<EconomyManager>().bankState.cooldownRemainingSeconds;
      if (rem > 0) setState(() {});
    });
  }

  @override
  void dispose() {
    _cooldownTicker?.cancel();
    super.dispose();
  }

  double _amountFor(LoanPackageTier pkg, double effectiveMax) {
    final raw = _selectedAmounts[pkg.id] ?? (effectiveMax * 0.25);
    final minAmt = math.min(effectiveMax, pkg.maxBorrowAmount * 0.02);
    return raw.clamp(minAmt, effectiveMax);
  }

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

        final netWorth = manager.totalNetWorth;
        final hourlyIncome = manager.effectivePassiveIncomePerHour;
        final debtCeiling = bank.maxDebtCeiling(netWorth);
        final remDebtCap = bank.remainingDebtCapacity(netWorth);
        final maxInstallment =
            bank.maxMonthlyInstallmentCapacity(hourlyIncome, netWorth);
        final remInstallment =
            bank.remainingMonthlyInstallmentCapacity(hourlyIncome, netWorth);
        final debtRatio = debtCeiling > 0
            ? (bank.totalOutstandingDebt / debtCeiling).clamp(0.0, 1.0)
            : 0.0;
        final cooldownSec = bank.cooldownRemainingSeconds;
        final hasDefaulted = bank.hasDefaultedLoan;
        final atLoanCountLimit = bank.activeLoans.length >= bank.maxActiveLoans;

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
                        'Findeks: ${bank.creditScore} (${rating.title})',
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
            const SizedBox(height: 12),

            // Kredi Limit & Uygunluk Özeti
            Container(
              padding: const EdgeInsets.all(13),
              decoration: AppTheme.surfaceCard(context, radius: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('KALAN KREDİ LİMİTİ',
                                style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: cs.onSurfaceVariant)),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                Formatters.formatShort(remDebtCap),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: remDebtCap > 0
                                      ? app.positive
                                      : app.negative,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('TOPLAM BORÇ / TAVAN',
                                style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: cs.onSurfaceVariant)),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${Formatters.formatShort(bank.totalOutstandingDebt)} / ${Formatters.formatShort(debtCeiling)}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: debtRatio,
                      minHeight: 5,
                      backgroundColor: cs.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation(
                        debtRatio > 0.85 ? app.negative : cs.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Aktif Kredi: ${bank.activeLoans.length}/${bank.maxActiveLoans}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: atLoanCountLimit
                                ? app.warning
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          'Taksit Gücü: ${Formatters.formatShort(bank.totalMonthlyDebtObligation)}/${Formatters.formatShort(maxInstallment)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (hasDefaulted || cooldownSec > 0 || atLoanCountLimit) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: (hasDefaulted ? app.negative : app.warning)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (hasDefaulted ? app.negative : app.warning)
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasDefaulted
                          ? Icons.warning_amber_rounded
                          : Icons.hourglass_bottom_rounded,
                      size: 16,
                      color: hasDefaulted ? app.negative : app.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasDefaulted
                            ? 'Gecikmiş kredi taksitiniz var. Önce mevcut krediyi kapatın.'
                            : (atLoanCountLimit
                                ? 'Aktif kredi sınırına (${bank.maxActiveLoans}) ulaştınız.'
                                : 'Yeni kredi başvurusu için $cooldownSec saniye bekleyin.'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: hasDefaulted ? app.negative : app.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),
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
              final scoreOk = bank.creditScore >= pkg.minRequiredCreditScore;
              final effectiveMax = math.max(
                1000.0,
                math.min(pkg.maxBorrowAmount, remDebtCap),
              );
              final minAmt =
                  math.min(effectiveMax, pkg.maxBorrowAmount * 0.02);
              final chosenAmt = _amountFor(pkg, effectiveMax);
              final monthlyInstallment =
                  bank.estimateMonthlyInstallment(pkg, chosenAmt);
              final fitsDebt = chosenAmt <= remDebtCap + 1.0 && remDebtCap > 0;
              final fitsInstallment = monthlyInstallment <= remInstallment + 1.0;

              final canBorrow = scoreOk &&
                  !hasDefaulted &&
                  cooldownSec == 0 &&
                  !atLoanCountLimit &&
                  fitsDebt &&
                  fitsInstallment;

              final effRate = math.max(
                0.004,
                pkg.baseMonthlyInterestRate *
                    (1.0 - rating.interestDiscountPercent),
              );
              final pkgColor =
                  app.adaptiveAccent(pkg.themeColor, brightness);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(13),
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
                              fontSize: 14,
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
                            color: scoreOk ? app.positive : app.negative,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pkg.subtitle,
                      style:
                          TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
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
                            color: fitsInstallment ? app.warning : app.negative,
                          ),
                        ),
                      ],
                    ),
                    if (effectiveMax > minAmt)
                      Slider(
                        value: chosenAmt,
                        min: minAmt,
                        max: effectiveMax,
                        divisions: 19,
                        activeColor: scoreOk ? cs.primary : cs.outline,
                        onChanged: scoreOk && remDebtCap > 0
                            ? (val) =>
                                setState(() => _selectedAmounts[pkg.id] = val)
                            : null,
                      )
                    else
                      const SizedBox(height: 8),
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
                          onPressed: canBorrow
                              ? () {
                                  final res =
                                      manager.borrowLoan(pkg, chosenAmt);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(res.message)),
                                  );
                                }
                              : null,
                          child: Text(
                            !scoreOk
                                ? 'Findeks Yetersiz'
                                : (!fitsInstallment
                                    ? 'Gelir Yetersiz'
                                    : '${Formatters.formatShort(chosenAmt)} Çek'),
                          ),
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
                  decoration: AppTheme.surfaceCard(
                    context,
                    radius: 14,
                    borderColor: loan.isDefaulted
                        ? app.negative.withValues(alpha: 0.6)
                        : cs.outlineVariant,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    loan.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ),
                                if (loan.isDefaulted) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    'GECİKMİŞ',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: app.negative,
                                    ),
                                  ),
                                ],
                              ],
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

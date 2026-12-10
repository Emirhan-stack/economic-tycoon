import 'dart:math' as math;
import 'package:flutter/material.dart';

class CreditScoreRating {
  final int score;
  final String title;
  final Color color;
  final IconData icon;
  final double interestDiscountPercent;

  const CreditScoreRating({
    required this.score,
    required this.title,
    required this.color,
    required this.icon,
    required this.interestDiscountPercent,
  });

  static CreditScoreRating forScore(int score) {
    if (score < 700) {
      return CreditScoreRating(
        score: score,
        title: 'Çok Riskli',
        color: Colors.red,
        icon: Icons.warning_amber_rounded,
        interestDiscountPercent: 0.0,
      );
    } else if (score < 1100) {
      return CreditScoreRating(
        score: score,
        title: 'Orta Riskli',
        color: Colors.orange,
        icon: Icons.shield_rounded,
        interestDiscountPercent: 0.05,
      );
    } else if (score < 1450) {
      return CreditScoreRating(
        score: score,
        title: 'İyi (Standart)',
        color: Colors.amber,
        icon: Icons.verified_user_rounded,
        interestDiscountPercent: 0.15,
      );
    } else if (score < 1700) {
      return CreditScoreRating(
        score: score,
        title: 'Çok İyi (Kurumsal)',
        color: Colors.green,
        icon: Icons.stars_rounded,
        interestDiscountPercent: 0.25,
      );
    } else {
      return CreditScoreRating(
        score: score,
        title: 'VIP / Elit Kraliyet',
        color: Colors.purpleAccent,
        icon: Icons.workspace_premium_rounded,
        interestDiscountPercent: 0.40,
      );
    }
  }
}

class LoanPackageTier {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color themeColor;
  final double maxBorrowAmount;
  final double baseMonthlyInterestRate;
  final int minRequiredCreditScore;
  final int termMonths;

  const LoanPackageTier({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.themeColor,
    required this.maxBorrowAmount,
    required this.baseMonthlyInterestRate,
    required this.minRequiredCreditScore,
    required this.termMonths,
  });

  static const List<LoanPackageTier> predefinedTiers = [
    LoanPackageTier(
      id: 'tier_kobi',
      title: 'Esnaf & KOBİ Can Suyu',
      subtitle: 'Hızlı nakit, küçük işletmeler ve ilk ekipman yatırımları için.',
      icon: Icons.storefront_rounded,
      themeColor: Colors.blue,
      maxBorrowAmount: 5000000.0,
      baseMonthlyInterestRate: 0.022,
      minRequiredCreditScore: 600,
      termMonths: 12,
    ),
    LoanPackageTier(
      id: 'tier_fleet',
      title: 'Ticari Filo & Taşıt Finansmanı',
      subtitle: 'Showroom vitrinini doldurmak ve kelepir araçları kapmak için.',
      icon: Icons.directions_car_rounded,
      themeColor: Colors.purpleAccent,
      maxBorrowAmount: 50000000.0,
      baseMonthlyInterestRate: 0.016,
      minRequiredCreditScore: 1100,
      termMonths: 18,
    ),
    LoanPackageTier(
      id: 'tier_holding',
      title: 'Holding Proje Finansmanı',
      subtitle: 'Fabrikalar, santraller ve gökdelen inşaatları için mega kaynak.',
      icon: Icons.apartment_rounded,
      themeColor: Colors.orange,
      maxBorrowAmount: 1000000000.0,
      baseMonthlyInterestRate: 0.012,
      minRequiredCreditScore: 1450,
      termMonths: 24,
    ),
    LoanPackageTier(
      id: 'tier_syndicated',
      title: 'Uluslararası Sendikasyon Kredisi',
      subtitle: 'Zürih & Londra konsorsiyumu. Sadece milyarder titanlara özel.',
      icon: Icons.public_rounded,
      themeColor: Colors.amber,
      maxBorrowAmount: 20000000000.0,
      baseMonthlyInterestRate: 0.0075,
      minRequiredCreditScore: 1650,
      termMonths: 36,
    ),
  ];
}

class ActiveLoan {
  final String id;
  final String packageId;
  final String title;
  final double originalPrincipal;
  double remainingPrincipal;
  final double monthlyInterestRate;
  final double monthlyInstallment;
  final int totalMonths;
  int remainingMonths;
  bool isDefaulted;
  int missedPaymentsCount;

  ActiveLoan({
    String? id,
    required this.packageId,
    required this.title,
    required this.originalPrincipal,
    required this.remainingPrincipal,
    required this.monthlyInterestRate,
    required this.monthlyInstallment,
    required this.totalMonths,
    required this.remainingMonths,
    this.isDefaulted = false,
    this.missedPaymentsCount = 0,
  }) : id = id ?? '${DateTime.now().microsecondsSinceEpoch}_${packageId.hashCode}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'packageId': packageId,
        'title': title,
        'originalPrincipal': originalPrincipal,
        'remainingPrincipal': remainingPrincipal,
        'monthlyInterestRate': monthlyInterestRate,
        'monthlyInstallment': monthlyInstallment,
        'totalMonths': totalMonths,
        'remainingMonths': remainingMonths,
        'isDefaulted': isDefaulted,
        'missedPaymentsCount': missedPaymentsCount,
      };

  factory ActiveLoan.fromJson(Map<String, dynamic> json) => ActiveLoan(
        id: json['id'] as String?,
        packageId: json['packageId'] as String? ?? 'tier_kobi',
        title: json['title'] as String? ?? 'Kredi',
        originalPrincipal:
            (json['originalPrincipal'] as num?)?.toDouble() ?? 0.0,
        remainingPrincipal:
            (json['remainingPrincipal'] as num?)?.toDouble() ?? 0.0,
        monthlyInterestRate:
            (json['monthlyInterestRate'] as num?)?.toDouble() ?? 0.02,
        monthlyInstallment:
            (json['monthlyInstallment'] as num?)?.toDouble() ?? 0.0,
        totalMonths: (json['totalMonths'] as num?)?.toInt() ?? 12,
        remainingMonths: (json['remainingMonths'] as num?)?.toInt() ?? 12,
        isDefaulted: json['isDefaulted'] as bool? ?? false,
        missedPaymentsCount:
            (json['missedPaymentsCount'] as num?)?.toInt() ?? 0,
      );
}

class BankSystemState {
  BankSystemState();

  static const Duration loanCooldownDuration = Duration(minutes: 3);

  /// Oyuna dengeli Findeks başlangıcı: başlangıçta sadece KOBİ kredisi açıktır.
  int creditScore = 900;
  List<ActiveLoan> activeLoans = [];
  double totalBorrowHistory = 0.0;
  int successfulLoansCount = 0;
  int totalDefaultEvents = 0;
  DateTime? lastLoanTakenAt;

  double get totalMonthlyDebtObligation =>
      activeLoans.fold(0.0, (s, l) => s + l.monthlyInstallment);

  double get totalOutstandingDebt =>
      activeLoans.fold(0.0, (s, l) => s + l.remainingPrincipal);

  CreditScoreRating get rating => CreditScoreRating.forScore(creditScore);

  /// 1. Aktif kredi adedi limiti: standart 2, Findeks 1500+ için 3.
  int get maxActiveLoans => creditScore >= 1500 ? 3 : 2;

  /// 4. Temerrüt ve bekleme süresi kontrolleri.
  bool get hasDefaultedLoan => activeLoans.any((l) => l.isDefaulted);

  int get cooldownRemainingSeconds {
    if (lastLoanTakenAt == null) return 0;
    final elapsed = DateTime.now().difference(lastLoanTakenAt!).inSeconds;
    return math.max(0, loanCooldownDuration.inSeconds - elapsed);
  }

  /// 2. Toplam borç tavanı: başlangıç tabanı ₺250K veya net servet x 1.5 / 2.2.
  double maxDebtCeiling(double netWorth) {
    final factor = creditScore >= 1450 ? 2.2 : 1.5;
    return math.max(250000.0, netWorth * factor);
  }

  double remainingDebtCapacity(double netWorth) {
    return math.max(0.0, maxDebtCeiling(netWorth) - totalOutstandingDebt);
  }

  /// 3. Aylık taksit ödeme gücü: aylık (12s x 30 gün) işletme cirosunun %45'i + taban/servet payı.
  double maxMonthlyInstallmentCapacity(
      double hourlyPassiveIncome, double netWorth) {
    final monthlyBusinessIncome = hourlyPassiveIncome * 12.0 * 30.0;
    final baseAllowance = math.max(30000.0, netWorth * 0.08);
    return baseAllowance + (monthlyBusinessIncome * 0.45);
  }

  double remainingMonthlyInstallmentCapacity(
      double hourlyPassiveIncome, double netWorth) {
    return math.max(
      0.0,
      maxMonthlyInstallmentCapacity(hourlyPassiveIncome, netWorth) -
          totalMonthlyDebtObligation,
    );
  }

  double estimateMonthlyInstallment(LoanPackageTier package, double amount) {
    final discount = rating.interestDiscountPercent;
    final effectiveRate =
        math.max(0.004, package.baseMonthlyInterestRate * (1.0 - discount));
    final months = package.termMonths.toDouble();
    final totalRepayment = amount + (amount * effectiveRate * months);
    return totalRepayment / months;
  }

  ({bool success, String message, ActiveLoan? activeLoan}) borrow({
    required LoanPackageTier package,
    required double amount,
    double playerNetWorth = 0.0,
    double hourlyPassiveIncome = 0.0,
  }) {
    if (hasDefaultedLoan) {
      return (
        success: false,
        message: 'Gecikmiş kredi taksitiniz varken yeni kredi çekemezsiniz.',
        activeLoan: null,
      );
    }

    final cooldownSec = cooldownRemainingSeconds;
    if (cooldownSec > 0) {
      return (
        success: false,
        message:
            'Yeni kredi başvurusu için $cooldownSec saniye beklemelisiniz.',
        activeLoan: null,
      );
    }

    if (activeLoans.length >= maxActiveLoans) {
      return (
        success: false,
        message:
            'En fazla $maxActiveLoans aktif krediniz olabilir. Önce mevcut bir krediyi kapatın.',
        activeLoan: null,
      );
    }

    if (creditScore < package.minRequiredCreditScore) {
      return (
        success: false,
        message:
            'Findeks kredi notunuz yetersiz! Gerekli: ${package.minRequiredCreditScore}',
        activeLoan: null,
      );
    }

    if (amount <= 0 || amount > package.maxBorrowAmount) {
      return (success: false, message: 'Geçersiz kredi tutarı.', activeLoan: null);
    }

    final remDebt = remainingDebtCapacity(playerNetWorth);
    if (amount > remDebt + 1.0) {
      return (
        success: false,
        message:
            'Servet bazlı kredi limitiniz aşıldı. Kalan limit: ₺${remDebt.round()}',
        activeLoan: null,
      );
    }

    final discount = rating.interestDiscountPercent;
    final effectiveRate =
        math.max(0.004, package.baseMonthlyInterestRate * (1.0 - discount));

    final months = package.termMonths.toDouble();
    final totalInterest = amount * effectiveRate * months;
    final totalRepayment = amount + totalInterest;
    final installment = totalRepayment / months;

    final remInstallment =
        remainingMonthlyInstallmentCapacity(hourlyPassiveIncome, playerNetWorth);
    if (installment > remInstallment + 1.0) {
      return (
        success: false,
        message:
            'Aylık gelir/taksit gücünüz bu taksiti karşılamıyor. İşletme kurarak veya borç azaltarak limit açın.',
        activeLoan: null,
      );
    }

    final newLoan = ActiveLoan(
      packageId: package.id,
      title: package.title,
      originalPrincipal: amount,
      remainingPrincipal: amount,
      monthlyInterestRate: effectiveRate,
      monthlyInstallment: installment,
      totalMonths: package.termMonths,
      remainingMonths: package.termMonths,
    );

    activeLoans.add(newLoan);
    totalBorrowHistory += amount;
    lastLoanTakenAt = DateTime.now();

    return (
      success: true,
      message: '₺${amount.round()} tutarında ${package.title} hesabınıza aktarıldı!',
      activeLoan: newLoan,
    );
  }

  ({double totalPaid, List<ActiveLoan> defaultedLoans, double updatedCash})
      processMonthlyInstallments(double playerCash) {
    if (activeLoans.isEmpty) {
      return (totalPaid: 0.0, defaultedLoans: [], updatedCash: playerCash);
    }

    double cash = playerCash;
    double totalDeducted = 0.0;
    final defaulted = <ActiveLoan>[];
    final updated = <ActiveLoan>[];

    for (final loan in activeLoans) {
      final installment = loan.monthlyInstallment;
      if (cash >= installment) {
        cash -= installment;
        totalDeducted += installment;
        final principalPortion = loan.originalPrincipal / loan.totalMonths;
        loan.remainingPrincipal =
            math.max(0.0, loan.remainingPrincipal - principalPortion);
        loan.remainingMonths -= 1;
        loan.isDefaulted = false;
        loan.missedPaymentsCount = 0;
        creditScore = math.min(1900, creditScore + 10);

        if (loan.remainingMonths <= 0 || loan.remainingPrincipal <= 0) {
          successfulLoansCount += 1;
          creditScore = math.min(1900, creditScore + 30);
        } else {
          updated.add(loan);
        }
      } else {
        loan.isDefaulted = true;
        loan.missedPaymentsCount += 1;
        totalDefaultEvents += 1;
        creditScore = math.max(300, creditScore - 40);
        defaulted.add(loan);
        updated.add(loan);
      }
    }

    activeLoans = updated;
    return (
      totalPaid: totalDeducted,
      defaultedLoans: defaulted,
      updatedCash: cash,
    );
  }

  ({bool success, String message, double updatedCash}) payOffLoanEarly(
    String loanId,
    double playerCash,
  ) {
    final idx = activeLoans.indexWhere((l) => l.id == loanId);
    if (idx == -1) {
      return (success: false, message: 'Kredi bulunamadı.', updatedCash: playerCash);
    }
    final loan = activeLoans[idx];
    final payoffAmount = loan.remainingPrincipal;
    if (playerCash < payoffAmount) {
      return (
        success: false,
        message: 'Erken kapama için yetersiz bakiye.',
        updatedCash: playerCash,
      );
    }

    final newCash = playerCash - payoffAmount;
    activeLoans.removeAt(idx);
    successfulLoansCount += 1;
    creditScore = math.min(1900, creditScore + 45);
    return (
      success: true,
      message: '${loan.title} erken kapatıldı! +45 Findeks puanı kazandınız.',
      updatedCash: newCash,
    );
  }

  Map<String, dynamic> toJson() => {
        'creditScore': creditScore,
        'activeLoans': activeLoans.map((l) => l.toJson()).toList(),
        'totalBorrowHistory': totalBorrowHistory,
        'successfulLoansCount': successfulLoansCount,
        'totalDefaultEvents': totalDefaultEvents,
        'lastLoanTakenAt': lastLoanTakenAt?.toIso8601String(),
      };

  factory BankSystemState.fromJson(Map<String, dynamic> json) {
    final state = BankSystemState();
    state.creditScore = (json['creditScore'] as num?)?.toInt() ?? 900;
    state.totalBorrowHistory =
        (json['totalBorrowHistory'] as num?)?.toDouble() ?? 0.0;
    state.successfulLoansCount =
        (json['successfulLoansCount'] as num?)?.toInt() ?? 0;
    state.totalDefaultEvents =
        (json['totalDefaultEvents'] as num?)?.toInt() ?? 0;
    if (json['lastLoanTakenAt'] is String) {
      state.lastLoanTakenAt =
          DateTime.tryParse(json['lastLoanTakenAt'] as String);
    }
    final list = json['activeLoans'] as List?;
    if (list != null) {
      state.activeLoans = list
          .whereType<Map<String, dynamic>>()
          .map(ActiveLoan.fromJson)
          .toList();
    }
    return state;
  }
}

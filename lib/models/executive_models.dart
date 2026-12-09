import 'dart:math';
import 'package:flutter/material.dart';

enum ExecutiveRole {
  cmo('cmo'),
  cfo('cfo'),
  operations('operations'),
  ceo('ceo');

  final String rawValue;
  const ExecutiveRole(this.rawValue);

  static ExecutiveRole fromRaw(String? raw) {
    for (final r in ExecutiveRole.values) {
      if (r.rawValue == raw) return r;
    }
    return ExecutiveRole.cmo;
  }

  String get title {
    switch (this) {
      case ExecutiveRole.cmo:
        return 'Satış & Pazarlama Müdürü (CMO)';
      case ExecutiveRole.cfo:
        return 'Mali İşler Direktörü (CFO)';
      case ExecutiveRole.operations:
        return 'Lobi & Operasyon Müdürü (COO)';
      case ExecutiveRole.ceo:
        return 'Vizyoner Genel Müdür (CEO)';
    }
  }

  String get shortTitle {
    switch (this) {
      case ExecutiveRole.cmo:
        return 'Satış Müdürü';
      case ExecutiveRole.cfo:
        return 'Finans Müdürü';
      case ExecutiveRole.operations:
        return 'Operasyon Müdürü';
      case ExecutiveRole.ceo:
        return 'Genel Müdür';
    }
  }

  IconData get icon {
    switch (this) {
      case ExecutiveRole.cmo:
        return Icons.campaign_rounded;
      case ExecutiveRole.cfo:
        return Icons.pie_chart_rounded;
      case ExecutiveRole.operations:
        return Icons.settings_suggest_rounded;
      case ExecutiveRole.ceo:
        return Icons.workspace_premium_rounded;
    }
  }

  Color get themeColor {
    switch (this) {
      case ExecutiveRole.cmo:
        return Colors.orange;
      case ExecutiveRole.cfo:
        return Colors.blue;
      case ExecutiveRole.operations:
        return Colors.purpleAccent;
      case ExecutiveRole.ceo:
        return Colors.amber;
    }
  }

  String get perkDescription {
    switch (this) {
      case ExecutiveRole.cmo:
        return 'İşletmenin saatlik net cirosuna +%35 - +%75 ekstra gelir bonusu sağlar.';
      case ExecutiveRole.cfo:
        return 'Tüm şube seviye atlama ve ekipman satın alma maliyetlerini %20 - %40 düşürür.';
      case ExecutiveRole.operations:
        return 'Lokasyon taşıma bedellerini %50 düşürür ve inşaat/tadilat sürelerini yarıya indirir.';
      case ExecutiveRole.ceo:
        return 'Hem ciroya +%30 bonus katar hem de tüm giderleri %20 oranında kısar.';
    }
  }
}

class Executive {
  final String id;
  final String name;
  final ExecutiveRole role;
  final String bio;
  int level;
  int experiencePoints;
  final double hiringCost;
  final double monthlySalary;
  String? assignedBusinessId;

  Executive({
    String? id,
    required this.name,
    required this.role,
    required this.bio,
    this.level = 1,
    this.experiencePoints = 0,
    required this.hiringCost,
    required this.monthlySalary,
    this.assignedBusinessId,
  }) : id = id ?? '${DateTime.now().microsecondsSinceEpoch}_${name.hashCode}';

  double get revenueMultiplierBonus {
    final baseBonus = role == ExecutiveRole.cmo
        ? 0.35
        : (role == ExecutiveRole.ceo ? 0.30 : 0.0);
    if (baseBonus == 0.0) return 0.0;
    return baseBonus + (level - 1) * 0.10;
  }

  double get costDiscountPercent {
    final baseDiscount = role == ExecutiveRole.cfo
        ? 0.20
        : (role == ExecutiveRole.ceo ? 0.15 : 0.0);
    if (baseDiscount == 0.0) return 0.0;
    return min(0.50, baseDiscount + (level - 1) * 0.05);
  }

  double get speedAndLocationDiscount {
    if (role != ExecutiveRole.operations) return 0.0;
    return min(0.60, 0.40 + (level - 1) * 0.05);
  }

  bool addExperience({int points = 20}) {
    experiencePoints += points;
    final requiredXP = level * 60;
    if (experiencePoints >= requiredXP && level < 5) {
      level += 1;
      experiencePoints = 0;
      return true;
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role.rawValue,
        'bio': bio,
        'level': level,
        'experiencePoints': experiencePoints,
        'hiringCost': hiringCost,
        'monthlySalary': monthlySalary,
        'assignedBusinessId': assignedBusinessId,
      };

  factory Executive.fromJson(Map<String, dynamic> json) => Executive(
        id: json['id'] as String?,
        name: json['name'] as String? ?? 'Yönetici',
        role: ExecutiveRole.fromRaw(json['role'] as String?),
        bio: json['bio'] as String? ?? '',
        level: (json['level'] as num?)?.toInt() ?? 1,
        experiencePoints: (json['experiencePoints'] as num?)?.toInt() ?? 0,
        hiringCost: (json['hiringCost'] as num?)?.toDouble() ?? 150000.0,
        monthlySalary: (json['monthlySalary'] as num?)?.toDouble() ?? 30000.0,
        assignedBusinessId: json['assignedBusinessId'] as String?,
      );
}

class ExecutivePool {
  static const int refreshSeconds = 7200;

  List<Executive> hiredExecutives = [];
  List<Executive> availableCandidates = [];
  DateTime scoutRefreshTimestamp =
      DateTime.now().add(const Duration(seconds: refreshSeconds));

  ExecutivePool({
    List<Executive>? hired,
    List<Executive>? candidates,
    DateTime? refreshTimestamp,
  }) {
    hiredExecutives = hired ?? [];
    availableCandidates = candidates ?? generateRandomCandidates();
    scoutRefreshTimestamp = refreshTimestamp ??
        DateTime.now().add(const Duration(seconds: refreshSeconds));
  }

  double get totalMonthlySalaries =>
      hiredExecutives.fold(0.0, (s, e) => s + e.monthlySalary);

  static List<Executive> generateRandomCandidates({int count = 4}) {
    final rng = Random();
    const firstNames = [
      'Selin', 'Kerem', 'Canan', 'Bora', 'Defne', 'Arda', 'Zeynep', 'Mert',
      'Ece', 'Barış', 'Pelin', 'Onur', 'Melis', 'Tolga', 'Aylin', 'Burak',
      'Kaan', 'Deniz'
    ];
    const lastNames = [
      'Yılmaz', 'Demir', 'Özkan', 'Tekin', 'Kaya', 'Arslan', 'Karahan', 'Bulut',
      'Koç', 'Şahin', 'Çelik', 'Güler', 'Aksoy', 'Doğan', 'Aydın', 'Yıldız'
    ];

    final roles = List<ExecutiveRole>.from(ExecutiveRole.values)..shuffle(rng);
    final candidates = <Executive>[];

    for (int i = 0; i < count; i++) {
      final role = roles[i % roles.length];
      final fullName =
          '${firstNames[rng.nextInt(firstNames.length)]} ${lastNames[rng.nextInt(lastNames.length)]}';

      final roll = rng.nextInt(100) + 1;
      final level = roll <= 60 ? 1 : (roll <= 90 ? 2 : 3);

      late final String bio;
      switch (role) {
        case ExecutiveRole.cmo:
          const bios = [
            'Eski Unilever Pazarlama Lideri. Tüketici talebini ve kampanya dönüşümünü patlatır.',
            'Global e-ticaret büyüme uzmanı. Sosyal medya reklamlarıyla ciroyu ikiye katlar.',
            'Viral reklam ajansı kurucusu. Tüketici algısını yöneterek satış rekorları kırdırır.',
          ];
          bio = bios[rng.nextInt(bios.length)];
          break;
        case ExecutiveRole.cfo:
          const bios = [
            'Büyük 4\'lü denetim kökenli. Gereksiz tüm harcama ve tadilat kalemlerini budar.',
            'Wall Street eski portföy analisti. Şirketin sermaye ve ekipman giderlerini optimize eder.',
            'Vergi uzmanı eski mali müşavir. Holding harcama bütçelerini kuruşu kuruşuna denetler.',
          ];
          bio = bios[rng.nextInt(bios.length)];
          break;
        case ExecutiveRole.operations:
          const bios = [
            'Belediye ve bürokrasi ilişkilerinde usta. Şantiye ve ruhsat süreçlerini ışık hızına çıkarır.',
            'Uluslararası tedarik zinciri direktörü. Tadilat ve açılış sürelerini asgari seviyeye çeker.',
            'Kriz masası ve operasyon mimarı. Şube kurulumlarını rekor hızda tamamlar.',
          ];
          bio = bios[rng.nextInt(bios.length)];
          break;
        case ExecutiveRole.ceo:
          const bios = [
            'Silikon Vadisi mezunu vizyoner lider. Hem operasyon maliyetlerini kısar hem ciroyu uçurur.',
            'Holding yönetim kurulu eski danışmanı. Çok yönlü büyüme stratejileriyle şirketi şahlandırır.',
            'Dünya çapında ödüllü tepe yönetici. Şirketin her kademesinde katma değer üretir.',
          ];
          bio = bios[rng.nextInt(bios.length)];
          break;
      }

      final baseHiring = switch (role) {
        ExecutiveRole.cmo => 150000.0,
        ExecutiveRole.cfo => 200000.0,
        ExecutiveRole.operations => 180000.0,
        ExecutiveRole.ceo => 900000.0,
      };
      final lvlMultiplier = pow(2.2, level - 1).toDouble();
      final hiringCost = (baseHiring * lvlMultiplier / 1000.0).round() * 1000.0;
      final monthlySalary = (hiringCost * 0.20 / 500.0).round() * 500.0;

      candidates.add(Executive(
        name: fullName,
        role: role,
        bio: bio,
        level: level,
        hiringCost: hiringCost,
        monthlySalary: monthlySalary,
      ));
    }
    return candidates;
  }

  bool checkAndRotateCandidates() {
    if (!DateTime.now().isBefore(scoutRefreshTimestamp)) {
      availableCandidates = generateRandomCandidates();
      scoutRefreshTimestamp =
          DateTime.now().add(const Duration(seconds: refreshSeconds));
      return true;
    }
    return false;
  }

  ({bool success, String message, double updatedCash}) forceRefresh(
    double playerCash, {
    double fee = 50000.0,
  }) {
    final isExpired = !DateTime.now().isBefore(scoutRefreshTimestamp);
    if (!isExpired && playerCash < fee) {
      return (
        success: false,
        message: 'Acil yetenek ilanı için ₺${fee.round()} nakit gerekiyor!',
        updatedCash: playerCash,
      );
    }
    final newCash = isExpired ? playerCash : playerCash - fee;
    availableCandidates = generateRandomCandidates();
    scoutRefreshTimestamp =
        DateTime.now().add(const Duration(seconds: refreshSeconds));
    return (
      success: true,
      message: isExpired
          ? 'Aday listesi yenilendi!'
          : '₺${fee.round()} karşılığında yeni aday havuzu açıldı!',
      updatedCash: newCash,
    );
  }

  ({bool success, String message, double updatedCash}) hire(
    String executiveId,
    double playerCash,
  ) {
    final idx = availableCandidates.indexWhere((e) => e.id == executiveId);
    if (idx == -1) {
      return (
        success: false,
        message: 'Aday bulunamadı.',
        updatedCash: playerCash,
      );
    }
    final cand = availableCandidates[idx];
    if (playerCash < cand.hiringCost) {
      return (
        success: false,
        message: 'Transfer bedeli için yetersiz bakiye!',
        updatedCash: playerCash,
      );
    }
    final newCash = playerCash - cand.hiringCost;
    availableCandidates.removeAt(idx);
    hiredExecutives.add(cand);
    return (
      success: true,
      message: '${cand.name} holding bünyesine katıldı!',
      updatedCash: newCash,
    );
  }

  void assign(String executiveId, String businessId) {
    for (final exec in hiredExecutives) {
      if (exec.assignedBusinessId == businessId) {
        exec.assignedBusinessId = null;
      }
      if (exec.id == executiveId) {
        exec.assignedBusinessId = businessId;
      }
    }
  }

  void unassign(String businessId) {
    for (final exec in hiredExecutives) {
      if (exec.assignedBusinessId == businessId) {
        exec.assignedBusinessId = null;
      }
    }
  }

  double processMonthlySalariesAndXP(
      double playerCash, ValueChanged<double> setCash) {
    double cash = playerCash;
    double totalSalaries = 0.0;
    for (final exec in hiredExecutives) {
      if (cash >= exec.monthlySalary) {
        cash -= exec.monthlySalary;
        totalSalaries += exec.monthlySalary;
        if (exec.assignedBusinessId != null) {
          exec.addExperience(points: 25);
        }
      }
    }
    setCash(cash);
    return totalSalaries;
  }

  Map<String, dynamic> toJson() => {
        'hiredExecutives': hiredExecutives.map((e) => e.toJson()).toList(),
        'availableCandidates':
            availableCandidates.map((e) => e.toJson()).toList(),
        'scoutRefreshTimestamp': scoutRefreshTimestamp.toIso8601String(),
      };

  factory ExecutivePool.fromJson(Map<String, dynamic> json) {
    final hired = ((json['hiredExecutives'] as List?) ?? [])
        .whereType<Map<String, dynamic>>()
        .map(Executive.fromJson)
        .toList();
    final cands = ((json['availableCandidates'] as List?) ?? [])
        .whereType<Map<String, dynamic>>()
        .map(Executive.fromJson)
        .toList();
    final ts = json['scoutRefreshTimestamp'] as String?;
    return ExecutivePool(
      hired: hired,
      candidates: cands.isEmpty ? null : cands,
      refreshTimestamp: ts != null ? DateTime.tryParse(ts) : null,
    );
  }
}

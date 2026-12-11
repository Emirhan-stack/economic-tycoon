import 'package:flutter/material.dart';

enum ActivityCategory {
  market('market'),
  business('business'),
  realEstate('real_estate'),
  bank('bank'),
  showroom('showroom'),
  reward('reward'),
  ipo('ipo');

  final String rawValue;
  const ActivityCategory(this.rawValue);

  static ActivityCategory fromRaw(String raw) {
    return ActivityCategory.values.firstWhere(
      (e) => e.rawValue == raw,
      orElse: () => ActivityCategory.market,
    );
  }

  IconData get icon {
    switch (this) {
      case ActivityCategory.market:
        return Icons.candlestick_chart_rounded;
      case ActivityCategory.business:
        return Icons.apartment_rounded;
      case ActivityCategory.realEstate:
        return Icons.real_estate_agent_rounded;
      case ActivityCategory.bank:
        return Icons.account_balance_rounded;
      case ActivityCategory.showroom:
        return Icons.directions_car_rounded;
      case ActivityCategory.reward:
        return Icons.card_giftcard_rounded;
      case ActivityCategory.ipo:
        return Icons.rocket_launch_rounded;
    }
  }
}

class ActivityLogEntry {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final bool isPositive;
  final ActivityCategory category;
  final DateTime timestamp;

  ActivityLogEntry({
    String? id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPositive,
    required this.category,
    DateTime? timestamp,
  })  : id = id ?? '${DateTime.now().microsecondsSinceEpoch}',
        timestamp = timestamp ?? DateTime.now();

  String get formattedTime {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'amount': amount,
        'isPositive': isPositive,
        'category': category.rawValue,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ActivityLogEntry.fromJson(Map<String, dynamic> json) =>
      ActivityLogEntry(
        id: json['id'] as String?,
        title: json['title'] as String? ?? 'İşlem',
        subtitle: json['subtitle'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        isPositive: json['isPositive'] as bool? ?? true,
        category:
            ActivityCategory.fromRaw(json['category'] as String? ?? 'market'),
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
      );
}

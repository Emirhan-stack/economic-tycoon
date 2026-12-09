import 'package:flutter/material.dart';

enum DailyQuestType {
  tapCount('tapCount'),
  tradeCount('tradeCount'),
  upgradeBusiness('upgradeBusiness'),
  carAction('carAction');

  final String rawValue;
  const DailyQuestType(this.rawValue);

  static DailyQuestType fromRaw(String raw) {
    return DailyQuestType.values.firstWhere(
      (e) => e.rawValue == raw,
      orElse: () => DailyQuestType.tapCount,
    );
  }
}

class DailyQuest {
  final String id;
  final String title;
  final String description;
  final DailyQuestType type;
  final int targetCount;
  int currentCount;
  final double rewardCash;
  bool isClaimed;

  DailyQuest({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.targetCount,
    this.currentCount = 0,
    required this.rewardCash,
    this.isClaimed = false,
  });

  bool get isCompleted => currentCount >= targetCount;
  double get progress =>
      targetCount <= 0 ? 1.0 : (currentCount / targetCount).clamp(0.0, 1.0);

  IconData get icon {
    switch (type) {
      case DailyQuestType.tapCount:
        return Icons.touch_app_rounded;
      case DailyQuestType.tradeCount:
        return Icons.candlestick_chart_rounded;
      case DailyQuestType.upgradeBusiness:
        return Icons.apartment_rounded;
      case DailyQuestType.carAction:
        return Icons.directions_car_rounded;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'type': type.rawValue,
        'targetCount': targetCount,
        'currentCount': currentCount,
        'rewardCash': rewardCash,
        'isClaimed': isClaimed,
      };

  factory DailyQuest.fromJson(Map<String, dynamic> json) => DailyQuest(
        id: json['id'] as String? ?? 'q',
        title: json['title'] as String? ?? 'Günlük Görev',
        description: json['description'] as String? ?? '',
        type: DailyQuestType.fromRaw(json['type'] as String? ?? 'tapCount'),
        targetCount: (json['targetCount'] as num?)?.toInt() ?? 10,
        currentCount: (json['currentCount'] as num?)?.toInt() ?? 0,
        rewardCash: (json['rewardCash'] as num?)?.toDouble() ?? 2500.0,
        isClaimed: json['isClaimed'] as bool? ?? false,
      );
}

class DailyQuestState {
  String dateKey;
  List<DailyQuest> quests;

  DailyQuestState({
    String? dateKey,
    List<DailyQuest>? quests,
  })  : dateKey = dateKey ?? todayKey(),
        quests = quests ?? defaultQuestsForToday(1.0);

  static String todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  bool ensureCurrentDay(double rewardScale) {
    final today = todayKey();
    if (dateKey != today || quests.isEmpty) {
      dateKey = today;
      quests = defaultQuestsForToday(rewardScale);
      return true;
    }
    return false;
  }

  bool recordProgress(DailyQuestType type, {int amount = 1}) {
    bool changed = false;
    for (final q in quests) {
      if (q.type == type && !q.isCompleted) {
        q.currentCount = (q.currentCount + amount).clamp(0, q.targetCount);
        changed = true;
      }
    }
    return changed;
  }

  int get claimableCount =>
      quests.where((q) => q.isCompleted && !q.isClaimed).length;

  static List<DailyQuest> defaultQuestsForToday(double rewardScale) {
    final scale = rewardScale < 1.0 ? 1.0 : rewardScale;
    final daySeed = DateTime.now().day % 3;
    return [
      DailyQuest(
        id: 'dq_tap',
        title: 'Hızlı Sermaye',
        description: 'Dokunmatik terminale ${30 + daySeed * 15} kez dokun',
        type: DailyQuestType.tapCount,
        targetCount: 30 + daySeed * 15,
        rewardCash: 3500.0 * scale,
      ),
      DailyQuest(
        id: 'dq_trade',
        title: 'Borsa Kurdu',
        description: 'Piyasada ${3 + daySeed} adet alım veya satım yap',
        type: DailyQuestType.tradeCount,
        targetCount: 3 + daySeed,
        rewardCash: 6000.0 * scale,
      ),
      DailyQuest(
        id: 'dq_biz',
        title: 'Holding Büyümesi',
        description: 'Bir işletme aç veya yükselt (${1 + (daySeed > 0 ? 1 : 0)} kez)',
        type: DailyQuestType.upgradeBusiness,
        targetCount: 1 + (daySeed > 0 ? 1 : 0),
        rewardCash: 10000.0 * scale,
      ),
    ];
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'quests': quests.map((q) => q.toJson()).toList(),
      };

  factory DailyQuestState.fromJson(Map<String, dynamic> json) {
    final rawQuests = (json['quests'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(DailyQuest.fromJson)
            .toList() ??
        [];
    return DailyQuestState(
      dateKey: json['dateKey'] as String? ?? todayKey(),
      quests: rawQuests.isNotEmpty ? rawQuests : defaultQuestsForToday(1.0),
    );
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class StreakDayReward {
  final int day;
  final double cashBonus;
  final int tapBonusPercent;
  final String title;
  final bool isVIPGrandPrize;

  const StreakDayReward({
    required this.day,
    required this.cashBonus,
    required this.tapBonusPercent,
    required this.title,
    required this.isVIPGrandPrize,
  });
}

class DailyStreakState {
  static const _keyLastClaim = 'streak_last_claim_date';
  static const _keyCount = 'streak_current_count';
  static const _keyVip = 'streak_has_vip_badge';

  int currentStreakCount = 1;
  bool hasClaimedToday = false;
  bool hasVIPBadge = false;

  static const List<StreakDayReward> rewards = [
    StreakDayReward(day: 1, cashBonus: 2500, tapBonusPercent: 5, title: 'Başlangıç Primi', isVIPGrandPrize: false),
    StreakDayReward(day: 2, cashBonus: 7500, tapBonusPercent: 10, title: 'Sadakat Fonu', isVIPGrandPrize: false),
    StreakDayReward(day: 3, cashBonus: 20000, tapBonusPercent: 15, title: 'Borsa Bonusu', isVIPGrandPrize: false),
    StreakDayReward(day: 4, cashBonus: 50000, tapBonusPercent: 20, title: 'Yatırımcı Desteği', isVIPGrandPrize: false),
    StreakDayReward(day: 5, cashBonus: 120000, tapBonusPercent: 25, title: 'Portföy Şampiyonu', isVIPGrandPrize: false),
    StreakDayReward(day: 6, cashBonus: 250000, tapBonusPercent: 35, title: 'Finans Kurdu', isVIPGrandPrize: false),
    StreakDayReward(day: 7, cashBonus: 500000, tapBonusPercent: 50, title: 'VIP Titanyum Rozet', isVIPGrandPrize: true),
  ];

  StreakDayReward get currentReward =>
      rewards[(currentStreakCount - 1).clamp(0, rewards.length - 1)];

  String _dateStr(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> checkStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final lastStr = prefs.getString(_keyLastClaim) ?? '';
    currentStreakCount = prefs.getInt(_keyCount) ?? 1;
    hasVIPBadge = prefs.getBool(_keyVip) ?? false;

    final today = _dateStr(DateTime.now());
    if (lastStr.isEmpty) {
      hasClaimedToday = false;
      currentStreakCount = 1;
    } else if (lastStr == today) {
      hasClaimedToday = true;
    } else {
      final yesterday =
          _dateStr(DateTime.now().subtract(const Duration(days: 1)));
      if (lastStr == yesterday) {
        hasClaimedToday = false;
        currentStreakCount = currentStreakCount >= 7 ? 1 : currentStreakCount + 1;
      } else {
        hasClaimedToday = false;
        currentStreakCount = 1;
      }
    }
  }

  Future<StreakDayReward?> claimToday() async {
    if (hasClaimedToday) return null;
    final reward = currentReward;
    hasClaimedToday = true;
    if (reward.isVIPGrandPrize) hasVIPBadge = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastClaim, _dateStr(DateTime.now()));
    await prefs.setInt(_keyCount, currentStreakCount);
    await prefs.setBool(_keyVip, hasVIPBadge);
    return reward;
  }
}

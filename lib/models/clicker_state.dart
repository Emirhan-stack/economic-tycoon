import 'dart:math' as math;
import 'business_models.dart';
import 'showroom_models.dart';

class IdleClickerState {
  int clickLevel;
  List<IdleBusiness> businesses;
  ShowroomState showroomState;

  IdleClickerState({
    this.clickLevel = 1,
    List<IdleBusiness>? businesses,
    ShowroomState? showroomState,
  })  : businesses = businesses ?? IdleBusiness.defaultBusinesses(),
        showroomState = showroomState ?? ShowroomState();

  static double powerForLevel(int lvl) {
    switch (lvl) {
      case 1:
        return 2.5;
      case 2:
        return 6.0;
      case 3:
        return 10.0;
      case 4:
        return 16.0;
      case 5:
        return 25.0;
      case 6:
        return 40.0;
      case 7:
        return 65.0;
      case 8:
        return 110.0;
      case 9:
        return 180.0;
      case 10:
        return 300.0;
      default:
        return 300.0 * math.pow(1.65, math.max(0, lvl - 10));
    }
  }

  static double costToUpgradeFrom(int level) {
    switch (level) {
      case 1:
        return 5000.0;
      case 2:
        return 20000.0;
      case 3:
        return 55000.0;
      case 4:
        return 140000.0;
      case 5:
        return 350000.0;
      case 6:
        return 900000.0;
      case 7:
        return 2400000.0;
      case 8:
        return 6500000.0;
      case 9:
        return 18000000.0;
      case 10:
        return 50000000.0;
      default:
        return 50000000.0 * math.pow(2.8, math.max(0, level - 10));
    }
  }

  double get cashPerClick => powerForLevel(clickLevel);
  double get previewNextCashPerClick => powerForLevel(clickLevel + 1);
  double get clickUpgradeCost => costToUpgradeFrom(clickLevel);

  double upgradeCost({int count = 1}) {
    double total = 0.0;
    for (int i = 0; i < count; i++) {
      total += costToUpgradeFrom(clickLevel + i);
    }
    return total;
  }

  ({int count, double cost}) maxAffordableUpgrades(double cash) {
    int count = 0;
    double totalCost = 0.0;
    while (count < 100) {
      final nextCost = costToUpgradeFrom(clickLevel + count);
      if (totalCost + nextCost <= cash) {
        totalCost += nextCost;
        count += 1;
      } else {
        break;
      }
    }
    return (count: count, cost: totalCost);
  }

  double get totalPassiveIncomePerHour {
    return businesses
        .where((b) => b.id != 'auto_gallery')
        .fold(0.0, (s, b) => s + b.totalIncomePerHour);
  }

  void upgradeClick({int count = 1}) {
    clickLevel += math.max(1, count);
  }

  void selectBranch(String id, String branchName) {
    for (final b in businesses) {
      if (b.id == id) {
        b.selectedBranch = branchName;
      }
    }
  }

  void buyItem(String businessId, String itemId) {
    for (final b in businesses) {
      if (b.id == businessId) {
        for (final item in b.activeItems) {
          if (item.id == itemId) {
            item.isPurchased = true;
          }
        }
      }
    }
  }

  Map<String, dynamic> toJson() => {
        'clickLevel': clickLevel,
        'businesses': businesses.map((b) => b.toJson()).toList(),
        'showroomState': showroomState.toJson(),
      };

  factory IdleClickerState.fromJson(Map<String, dynamic> json) {
    final defaultList = IdleBusiness.defaultBusinesses();
    final savedList = json['businesses'] as List?;
    if (savedList != null) {
      final byId = <String, Map<String, dynamic>>{};
      for (final item in savedList) {
        if (item is Map<String, dynamic> && item['id'] is String) {
          byId[item['id'] as String] = item;
        }
      }
      for (final b in defaultList) {
        final saved = byId[b.id];
        if (saved != null) b.applySavedJson(saved);
      }
    }

    final showroomJson = json['showroomState'] as Map<String, dynamic>?;
    return IdleClickerState(
      clickLevel: (json['clickLevel'] as num?)?.toInt() ?? 1,
      businesses: defaultList,
      showroomState: showroomJson != null
          ? ShowroomState.fromJson(showroomJson)
          : ShowroomState(),
    );
  }
}

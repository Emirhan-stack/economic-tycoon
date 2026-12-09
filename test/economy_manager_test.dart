import 'package:economic_tycoon/engines/economy_manager.dart';
import 'package:economic_tycoon/models/asset_type.dart';
import 'package:economic_tycoon/models/bank_loan_models.dart';
import 'package:economic_tycoon/models/daily_quest_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Theme mode and haptic preference persist across updates', () async {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    expect(manager.themeMode, ThemeMode.system);
    expect(manager.hapticEnabled, isTrue);

    await manager.setThemeMode(ThemeMode.light);
    await manager.setHapticEnabled(false);

    expect(manager.themeMode, ThemeMode.light);
    expect(manager.hapticEnabled, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('economic_tycoon_theme_mode'), 'light');
    expect(prefs.getBool('economic_tycoon_haptic_enabled'), isFalse);
  });

  test('Tap, market buy/sell, limit orders and activity log work cleanly', () {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    final tapRes = manager.tapToEarn();
    expect(tapRes.amount, greaterThan(0));
    expect(manager.totalTapsCount, 1);
    expect(manager.totalTapEarnings, closeTo(tapRes.amount, 0.001));

    final tapQuest = manager.dailyQuestState.quests
        .firstWhere((q) => q.type == DailyQuestType.tapCount);
    expect(tapQuest.currentCount, 1);

    manager.playerCash = 100000.0;
    manager.buyAsset(AssetType.currency, 10.0);
    expect(manager.portfolio[AssetType.currency], 10.0);
    expect(manager.totalTradesCount, 1);
    expect(manager.activityLog, isNotEmpty);

    final orderRes = manager.placeLimitOrder(
      asset: AssetType.currency,
      isBuy: false,
      targetPrice: 9999.0,
      quantity: 5.0,
    );
    expect(orderRes.success, isTrue);
    expect(manager.limitOrders.length, 1);

    manager.cancelLimitOrder(manager.limitOrders.first.id);
    expect(manager.limitOrders, isEmpty);

    manager.sellAsset(AssetType.currency, 10.0);
    expect(manager.portfolio[AssetType.currency], 0.0);
    expect(manager.totalTradesCount, 2);
  });

  test('Bank loan borrow, payoff and IPO progression behave accurately', () {
    final manager = EconomyManager();
    addTearDown(manager.dispose);

    final pkg = LoanPackageTier.predefinedTiers.first;
    final loanRes = manager.borrowLoan(pkg, 100000.0);
    expect(loanRes.success, isTrue);
    expect(manager.bankState.activeLoans.length, 1);
    expect(manager.playerCash, closeTo(100000.0, 0.01));

    manager.playerCash += 50000.0;
    final payoffRes =
        manager.payOffLoanEarly(manager.bankState.activeLoans.first.id);
    expect(payoffRes.success, isTrue);
    expect(manager.bankState.activeLoans, isEmpty);

    // Below IPO threshold should fail
    expect(manager.canPerformIpo, isFalse);
    expect(manager.performIpo().success, isFalse);

    // Above IPO threshold should succeed and boost multiplier
    manager.playerCash = manager.nextIpoRequirement + 1000.0;
    manager.updateNetWorth();
    expect(manager.canPerformIpo, isTrue);

    final ipoRes = manager.performIpo();
    expect(ipoRes.success, isTrue);
    expect(manager.ipoCount, 1);
    expect(manager.ipoMultiplier, closeTo(1.35, 0.001));
  });
}

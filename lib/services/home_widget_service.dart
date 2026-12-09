import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../utils/formatters.dart';

/// Syncs key financial metrics to the Android home screen widget via home_widget.
/// Safely no-ops on platforms or test environments without native widget bindings.
class HomeWidgetService {
  static const String androidWidgetName = 'TycoonHomeWidgetProvider';

  static Future<void> syncSnapshot({
    required String holdingName,
    required double cash,
    required double netWorth,
    required double hourlyIncome,
    required String marketTrendName,
  }) async {
    if (kIsWeb) return;
    try {
      final now = DateTime.now();
      final updatedAt =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      await Future.wait([
        HomeWidget.saveWidgetData<String>('holding_name', holdingName),
        HomeWidget.saveWidgetData<String>(
            'cash_text', Formatters.formatShort(cash)),
        HomeWidget.saveWidgetData<String>(
            'net_worth_text', Formatters.formatShort(netWorth)),
        HomeWidget.saveWidgetData<String>('hourly_income_text',
            '₺${Formatters.formatIncome(hourlyIncome)}/sa'),
        HomeWidget.saveWidgetData<String>('trend_text', marketTrendName),
        HomeWidget.saveWidgetData<String>('updated_at', updatedAt),
      ]);

      await HomeWidget.updateWidget(androidName: androidWidgetName);
    } catch (_) {
      // Safe no-op in tests or unsupported platforms
    }
  }
}

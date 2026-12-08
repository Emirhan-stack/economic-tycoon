import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat _currency0 = NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '₺',
    decimalDigits: 0,
  );

  static final NumberFormat _currency2 = NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '₺',
    decimalDigits: 2,
  );

  static String formatCurrency(double value) {
    return _currency0.format(value);
  }

  static String formatPrice(double value) {
    if (value < 1000) {
      return _currency2.format(value);
    }
    return _currency0.format(value);
  }

  static String formatShort(double value) {
    final absVal = value.abs();
    final prefix = value < 0 ? '-' : '';
    if (absVal >= 1e9) {
      return '${prefix}₺${(absVal / 1e9).toStringAsFixed(1)} Milyar';
    } else if (absVal >= 1e6) {
      return '${prefix}₺${(absVal / 1e6).toStringAsFixed(1)} Milyon';
    } else if (absVal >= 50000) {
      return '${prefix}₺${(absVal / 1e3).toStringAsFixed(0)}K';
    } else {
      return _currency0.format(value);
    }
  }

  static String formatBadgeAmount(double value) {
    if (value < 100) {
      return _currency2.format(value);
    }
    return _currency0.format(value);
  }

  static String formatIncome(double value) {
    if (value >= 1e9) {
      return '${(value / 1e9).toStringAsFixed(2)} Mr';
    } else if (value >= 1e6) {
      return '${(value / 1e6).toStringAsFixed(2)} Mn';
    } else if (value >= 10000) {
      return '${(value / 1e3).toStringAsFixed(1)}K';
    } else if (value % 1 == 0) {
      return NumberFormat('#,##0', 'tr_TR').format(value);
    } else {
      return NumberFormat('#,##0.##', 'tr_TR').format(value);
    }
  }

  static String formatQuantity(double val) {
    if ((val - val.roundToDouble()).abs() < 0.0001) {
      return '${val.round()} Adet';
    }
    return val.toStringAsFixed(2);
  }
}

import 'package:flutter/material.dart';

enum MarketSessionStatus {
  regular,
  afterHours;

  String get displayName {
    switch (this) {
      case MarketSessionStatus.regular:
        return 'Seans Açık';
      case MarketSessionStatus.afterHours:
        return 'Akşam Seansı';
    }
  }

  IconData get icon {
    switch (this) {
      case MarketSessionStatus.regular:
        return Icons.wb_sunny_rounded;
      case MarketSessionStatus.afterHours:
        return Icons.nights_stay_rounded;
    }
  }
}

class GameTimeState {
  int year;
  int month;
  int day;
  int hour;
  int minute;

  GameTimeState({
    this.year = 1,
    this.month = 1,
    this.day = 1,
    this.hour = 9,
    this.minute = 0,
  });

  static const List<String> _months = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  String get monthName => _months[(month - 1).clamp(0, 11)];

  String get formattedHour =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String get fullDisplayString => 'Gün $day • $formattedHour ($monthName, $year. Yıl)';

  MarketSessionStatus get sessionStatus =>
      (hour >= 9 && hour < 18) ? MarketSessionStatus.regular : MarketSessionStatus.afterHours;

  ({bool didHourChange, bool didDayChange, bool didMonthChange, int hoursPassed})
      advance({int minutes = 15}) {
    bool hourChanged = false;
    bool dayChanged = false;
    bool monthChanged = false;
    int hoursPassed = 0;

    minute += minutes;
    while (minute >= 60) {
      minute -= 60;
      hour += 1;
      hoursPassed += 1;
      hourChanged = true;

      if (hour >= 24) {
        hour = 0;
        day += 1;
        dayChanged = true;

        if (day > 30) {
          day = 1;
          month += 1;
          monthChanged = true;

          if (month > 12) {
            month = 1;
            year += 1;
          }
        }
      }
    }

    return (
      didHourChange: hourChanged,
      didDayChange: dayChanged,
      didMonthChange: monthChanged,
      hoursPassed: hoursPassed,
    );
  }

  Map<String, dynamic> toJson() => {
        'year': year,
        'month': month,
        'day': day,
        'hour': hour,
        'minute': minute,
      };

  factory GameTimeState.fromJson(Map<String, dynamic> json) => GameTimeState(
        year: (json['year'] as num?)?.toInt() ?? 1,
        month: (json['month'] as num?)?.toInt() ?? 1,
        day: (json['day'] as num?)?.toInt() ?? 1,
        hour: (json['hour'] as num?)?.toInt() ?? 9,
        minute: (json['minute'] as num?)?.toInt() ?? 0,
      );
}

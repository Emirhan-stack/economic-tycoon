import 'dart:math';
import 'package:flutter/material.dart';
import 'asset_type.dart';

enum MarketTrend {
  bull,
  bear,
  stagnation,
  neutral;

  String get displayName {
    switch (this) {
      case MarketTrend.bull:
        return 'Boğa Piyasası (Yükseliş Trendi)';
      case MarketTrend.bear:
        return 'Ayı Piyasası (Düşüş Trendi)';
      case MarketTrend.stagnation:
        return 'Stagflasyon (Durgunluk)';
      case MarketTrend.neutral:
        return 'Dengeli Piyasa (Yatay Seyir)';
    }
  }

  IconData get icon {
    switch (this) {
      case MarketTrend.bull:
        return Icons.trending_up_rounded;
      case MarketTrend.bear:
        return Icons.trending_down_rounded;
      case MarketTrend.stagnation:
        return Icons.bar_chart_rounded;
      case MarketTrend.neutral:
        return Icons.drag_handle_rounded;
    }
  }

  Color get color {
    switch (this) {
      case MarketTrend.bull:
        return const Color(0xFF22C55E);
      case MarketTrend.bear:
        return const Color(0xFFEF4444);
      case MarketTrend.stagnation:
        return const Color(0xFFF59E0B);
      case MarketTrend.neutral:
        return const Color(0xFF38BDF8);
    }
  }

  double impact(AssetType asset) {
    switch (this) {
      case MarketTrend.bull:
        switch (asset.category) {
          case AssetCategory.stock:
            return asset == AssetType.stock ? 0.018 : 0.014;
          case AssetCategory.fund:
            return 0.005;
          case AssetCategory.currency:
            return -0.0025;
          case null:
            return 0.0015;
        }
      case MarketTrend.bear:
        switch (asset.category) {
          case AssetCategory.stock:
            return asset == AssetType.stockDefense ? -0.006 : -0.016;
          case AssetCategory.fund:
            return -0.004;
          case AssetCategory.currency:
            return asset == AssetType.gold ? 0.0024 : 0.0018;
          case null:
            return -0.0003;
        }
      case MarketTrend.stagnation:
        switch (asset.category) {
          case AssetCategory.stock:
            return -0.008;
          case AssetCategory.fund:
            return -0.001;
          case AssetCategory.currency:
            return 0.0012;
          case null:
            return 0.0025;
        }
      case MarketTrend.neutral:
        return 0.0;
    }
  }

  static int randomDurationTicks(Random rng) => 15 + rng.nextInt(31);

  MarketTrend nextRandomTrend(Random rng) {
    final others = MarketTrend.values.where((t) => t != this).toList();
    return others[rng.nextInt(others.length)];
  }
}

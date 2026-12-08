import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum AssetCategory {
  currency,
  stock,
  fund;

  String get title {
    switch (this) {
      case AssetCategory.currency:
        return 'Döviz';
      case AssetCategory.stock:
        return 'Hisseler';
      case AssetCategory.fund:
        return 'Fonlar';
    }
  }

  IconData get icon {
    switch (this) {
      case AssetCategory.currency:
        return CupertinoIcons.money_dollar_circle_fill;
      case AssetCategory.stock:
        return Icons.show_chart_rounded;
      case AssetCategory.fund:
        return Icons.shield_rounded;
    }
  }
}

enum AssetType {
  currency('currency'),
  eur('eur'),
  gold('gold'),
  stock('stock'),
  stockDefense('stock_defense'),
  stockAviation('stock_aviation'),
  stockBank('stock_bank'),
  stockEnergy('stock_energy'),
  fund('fund'),
  fundTech('fund_tech'),
  fundDividend('fund_dividend'),
  realEstate('real_estate');

  final String rawValue;
  const AssetType(this.rawValue);

  static AssetType? fromRaw(String raw) {
    for (final item in AssetType.values) {
      if (item.rawValue == raw) return item;
    }
    return null;
  }

  AssetCategory? get category {
    switch (this) {
      case AssetType.currency:
      case AssetType.eur:
      case AssetType.gold:
        return AssetCategory.currency;
      case AssetType.stock:
      case AssetType.stockDefense:
      case AssetType.stockAviation:
      case AssetType.stockBank:
      case AssetType.stockEnergy:
        return AssetCategory.stock;
      case AssetType.fund:
      case AssetType.fundTech:
      case AssetType.fundDividend:
        return AssetCategory.fund;
      case AssetType.realEstate:
        return null;
    }
  }

  String get displayName {
    switch (this) {
      case AssetType.currency:
        return 'Dolar (USD/TRY)';
      case AssetType.eur:
        return 'Euro (EUR/TRY)';
      case AssetType.gold:
        return 'Gram Altın (XAU/TRY)';
      case AssetType.stock:
        return 'NovaTech (BIST/Yapay Zeka)';
      case AssetType.stockDefense:
        return 'AselTek (Savunma Sanayi)';
      case AssetType.stockAviation:
        return 'SkyTurk (Hava Yolları)';
      case AssetType.stockBank:
        return 'AkFinans (Bankacılık & Holding)';
      case AssetType.stockEnergy:
        return 'EnerjiSA (Yeşil Enerji)';
      case AssetType.fund:
        return 'BIST 30 Endeks Fonu';
      case AssetType.fundTech:
        return 'Silikon Vadisi Teknoloji Fonu';
      case AssetType.fundDividend:
        return 'Temettü 25 Pasif Gelir Fonu';
      case AssetType.realEstate:
        return 'Gayrimenkul / Emlak';
    }
  }

  IconData get icon {
    switch (this) {
      case AssetType.currency:
        return CupertinoIcons.money_dollar_circle_fill;
      case AssetType.eur:
        return CupertinoIcons.money_euro_circle_fill;
      case AssetType.gold:
        return Icons.auto_awesome_rounded;
      case AssetType.stock:
        return Icons.memory_rounded;
      case AssetType.stockDefense:
        return Icons.shield_rounded;
      case AssetType.stockAviation:
        return Icons.airplanemode_active_rounded;
      case AssetType.stockBank:
        return Icons.account_balance_rounded;
      case AssetType.stockEnergy:
        return Icons.bolt_rounded;
      case AssetType.fund:
        return Icons.pie_chart_rounded;
      case AssetType.fundTech:
        return Icons.public_rounded;
      case AssetType.fundDividend:
        return Icons.credit_card_rounded;
      case AssetType.realEstate:
        return Icons.apartment_rounded;
    }
  }

  double get minimumPrice {
    switch (this) {
      case AssetType.currency:
      case AssetType.eur:
        return 1.00;
      case AssetType.gold:
        return 100.00;
      case AssetType.stock:
      case AssetType.stockDefense:
      case AssetType.stockAviation:
        return 1.00;
      case AssetType.stockBank:
      case AssetType.stockEnergy:
        return 0.50;
      case AssetType.fund:
      case AssetType.fundDividend:
        return 5.00;
      case AssetType.fundTech:
        return 10.00;
      case AssetType.realEstate:
        return 1000.00;
    }
  }

  double get initialPrice {
    switch (this) {
      case AssetType.currency:
        return 34.50;
      case AssetType.eur:
        return 37.80;
      case AssetType.gold:
        return 2950.00;
      case AssetType.stock:
        return 145.00;
      case AssetType.stockDefense:
        return 85.00;
      case AssetType.stockAviation:
        return 290.00;
      case AssetType.stockBank:
        return 62.00;
      case AssetType.stockEnergy:
        return 52.00;
      case AssetType.fund:
        return 45.00;
      case AssetType.fundTech:
        return 78.00;
      case AssetType.fundDividend:
        return 32.00;
      case AssetType.realEstate:
        return 2500000.00;
    }
  }

  double get baseVolatility {
    switch (this) {
      case AssetType.currency:
      case AssetType.eur:
        return 0.003;
      case AssetType.gold:
        return 0.004;
      case AssetType.stock:
        return 0.007;
      case AssetType.stockDefense:
      case AssetType.stockBank:
      case AssetType.stockEnergy:
        return 0.004;
      case AssetType.stockAviation:
        return 0.005;
      case AssetType.fund:
      case AssetType.fundDividend:
        return 0.002;
      case AssetType.fundTech:
        return 0.003;
      case AssetType.realEstate:
        return 0.0008;
    }
  }

  double get longTermTrend {
    switch (this) {
      case AssetType.currency:
      case AssetType.eur:
        return 0.0002;
      case AssetType.gold:
        return 0.0003;
      case AssetType.stock:
        return 0.0005;
      case AssetType.stockDefense:
      case AssetType.stockAviation:
        return 0.0004;
      case AssetType.stockBank:
      case AssetType.stockEnergy:
      case AssetType.fundTech:
        return 0.00035;
      case AssetType.fund:
        return 0.00025;
      case AssetType.fundDividend:
        return 0.0002;
      case AssetType.realEstate:
        return 0.0006;
    }
  }

  double get marketLiquidityMultiplier {
    switch (this) {
      case AssetType.currency:
      case AssetType.eur:
        return 50000.0;
      case AssetType.gold:
        return 30000.0;
      case AssetType.stock:
        return 4000.0;
      case AssetType.stockDefense:
        return 6000.0;
      case AssetType.stockAviation:
      case AssetType.stockEnergy:
        return 5000.0;
      case AssetType.stockBank:
        return 8000.0;
      case AssetType.fund:
        return 20000.0;
      case AssetType.fundTech:
        return 15000.0;
      case AssetType.fundDividend:
        return 25000.0;
      case AssetType.realEstate:
        return 500000.0;
    }
  }

  double get liquiditySensitivity {
    switch (this) {
      case AssetType.currency:
      case AssetType.eur:
      case AssetType.gold:
        return 0.02;
      case AssetType.stock:
      case AssetType.stockDefense:
      case AssetType.stockAviation:
      case AssetType.stockBank:
      case AssetType.stockEnergy:
        return 0.65;
      case AssetType.fund:
      case AssetType.fundTech:
      case AssetType.fundDividend:
        return 0.05;
      case AssetType.realEstate:
        return 0.01;
    }
  }

  double get spreadPercentage {
    switch (this) {
      case AssetType.currency:
      case AssetType.eur:
        return 0.003;
      case AssetType.gold:
        return 0.005;
      case AssetType.stock:
      case AssetType.stockDefense:
      case AssetType.stockAviation:
      case AssetType.stockBank:
      case AssetType.stockEnergy:
        return 0.004;
      case AssetType.fund:
      case AssetType.fundTech:
      case AssetType.fundDividend:
        return 0.002;
      case AssetType.realEstate:
        return 0.010;
    }
  }

  double buyPrice(double marketPrice) =>
      marketPrice * (1.0 + (spreadPercentage / 2.0));

  double sellPrice(double marketPrice) =>
      marketPrice * (1.0 - (spreadPercentage / 2.0));
}

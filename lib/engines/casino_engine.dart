import 'dart:math';
import 'package:flutter/material.dart';

enum SlotSymbol {
  diamond,
  seven,
  moneyBag,
  trendUp,
  crash;

  IconData get icon {
    switch (this) {
      case SlotSymbol.diamond:
        return Icons.diamond_rounded;
      case SlotSymbol.seven:
        return Icons.looks_one_rounded;
      case SlotSymbol.moneyBag:
        return Icons.payments_rounded;
      case SlotSymbol.trendUp:
        return Icons.trending_up_rounded;
      case SlotSymbol.crash:
        return Icons.trending_down_rounded;
    }
  }

  Color get color {
    switch (this) {
      case SlotSymbol.diamond:
        return Colors.cyanAccent;
      case SlotSymbol.seven:
        return Colors.amber;
      case SlotSymbol.moneyBag:
        return const Color(0xFF22C55E);
      case SlotSymbol.trendUp:
        return Colors.lightBlueAccent;
      case SlotSymbol.crash:
        return const Color(0xFFEF4444);
    }
  }

  String get label {
    switch (this) {
      case SlotSymbol.diamond:
        return '💎';
      case SlotSymbol.seven:
        return '7️⃣';
      case SlotSymbol.moneyBag:
        return '💰';
      case SlotSymbol.trendUp:
        return '📈';
      case SlotSymbol.crash:
        return '📉';
    }
  }

  int get weight {
    switch (this) {
      case SlotSymbol.diamond:
        return 5;
      case SlotSymbol.seven:
        return 10;
      case SlotSymbol.moneyBag:
        return 20;
      case SlotSymbol.trendUp:
        return 25;
      case SlotSymbol.crash:
        return 40;
    }
  }
}

class SlotSpinResult {
  final List<SlotSymbol> symbols;
  final double payoutMultiplier;
  final double netProfit;
  final String message;
  final bool isJackpot;

  const SlotSpinResult({
    required this.symbols,
    required this.payoutMultiplier,
    required this.netProfit,
    required this.message,
    required this.isJackpot,
  });
}

enum MarketBetSide {
  bull('Yükseliş (Boğa)'),
  bear('Düşüş (Ayı)');

  final String label;
  const MarketBetSide(this.label);
}

class CoinFlipResult {
  final MarketBetSide chosenSide;
  final MarketBetSide winningSide;
  final bool won;
  final double multiplier;
  final double netProfit;

  const CoinFlipResult({
    required this.chosenSide,
    required this.winningSide,
    required this.won,
    required this.multiplier,
    required this.netProfit,
  });
}

class CasinoEngine {
  final Random _rng = Random();

  SlotSymbol _pickWeightedSymbol() {
    final pool = <SlotSymbol>[];
    for (final s in SlotSymbol.values) {
      for (int i = 0; i < s.weight; i++) {
        pool.add(s);
      }
    }
    return pool[_rng.nextInt(pool.length)];
  }

  SlotSpinResult spinSlot(double betAmount) {
    if (betAmount <= 0) {
      return const SlotSpinResult(
        symbols: [SlotSymbol.crash, SlotSymbol.crash, SlotSymbol.crash],
        payoutMultiplier: 0,
        netProfit: 0,
        message: 'Geçersiz bahis',
        isJackpot: false,
      );
    }

    final s1 = _pickWeightedSymbol();
    final s2 = _pickWeightedSymbol();
    final s3 = _pickWeightedSymbol();

    double multiplier = 0.0;
    String message = 'Kazanç Sağlanamadı. Tekrar Deneyin.';
    bool isJackpot = false;

    if (s1 == s2 && s2 == s3) {
      switch (s1) {
        case SlotSymbol.diamond:
          multiplier = 50.0;
          message = 'BÜYÜK İKRAMİYE! 3x Elmas ile x50 Kazanç Sağlandı.';
          isJackpot = true;
          break;
        case SlotSymbol.seven:
          multiplier = 25.0;
          message = 'ŞANSLI SERİ! 3x Yedi ile x25 Kazanç Sağlandı.';
          isJackpot = true;
          break;
        case SlotSymbol.moneyBag:
          multiplier = 10.0;
          message = 'YÜKSEK LİKİDİTE! x10 Kazanç Hesaba Aktarıldı.';
          break;
        case SlotSymbol.trendUp:
          multiplier = 5.0;
          message = 'PİYASA RALLİSİ! x5 Kazanç Elde Edildi.';
          break;
        case SlotSymbol.crash:
          multiplier = 0.0;
          message = 'TAM PİYASA ÇÖKÜŞÜ! Bahis Kaybedildi.';
          break;
      }
    } else if ((s1 == s2 || s2 == s3 || s1 == s3) &&
        s1 != SlotSymbol.crash &&
        s2 != SlotSymbol.crash &&
        s3 != SlotSymbol.crash) {
      multiplier = 2.0;
      message = 'Çift Eşleşme! x2 Amorti Kazancı Sağlandı.';
    }

    final totalReturn = betAmount * multiplier;
    return SlotSpinResult(
      symbols: [s1, s2, s3],
      payoutMultiplier: multiplier,
      netProfit: totalReturn - betAmount,
      message: message,
      isJackpot: isJackpot,
    );
  }

  CoinFlipResult playMarketFlip(double betAmount, MarketBetSide choice) {
    final won = _rng.nextDouble() * 100.0 < 48.0;
    final winningSide = won
        ? choice
        : (choice == MarketBetSide.bull
            ? MarketBetSide.bear
            : MarketBetSide.bull);
    final multiplier = won ? 2.0 : 0.0;
    return CoinFlipResult(
      chosenSide: choice,
      winningSide: winningSide,
      won: won,
      multiplier: multiplier,
      netProfit: (betAmount * multiplier) - betAmount,
    );
  }
}

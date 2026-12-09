import 'asset_type.dart';

class LimitOrder {
  final String id;
  final AssetType asset;
  final bool isBuy;
  final double targetPrice;
  final double quantity;
  final DateTime createdAt;

  LimitOrder({
    String? id,
    required this.asset,
    required this.isBuy,
    required this.targetPrice,
    required this.quantity,
    DateTime? createdAt,
  })  : id = id ?? '${DateTime.now().microsecondsSinceEpoch}_${asset.rawValue}',
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'asset': asset.rawValue,
        'isBuy': isBuy,
        'targetPrice': targetPrice,
        'quantity': quantity,
        'createdAt': createdAt.toIso8601String(),
      };

  factory LimitOrder.fromJson(Map<String, dynamic> json) {
    final asset = AssetType.fromRaw(json['asset'] as String? ?? '') ??
        AssetType.currency;
    return LimitOrder(
      id: json['id'] as String?,
      asset: asset,
      isBuy: json['isBuy'] as bool? ?? true,
      targetPrice: (json['targetPrice'] as num?)?.toDouble() ?? asset.initialPrice,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

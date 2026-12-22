import 'package:flutter/material.dart';
import 'package:budget_master/core/resources/color_manager.dart';

class AssetModel {
  final String id;
  final String name;
  final String assetType; // Gold, Silver, Cash, Stocks, Crypto, Real Estate, Other
  final double quantity;
  final String unit; // g, oz, shares, units, item
  final double unitPrice;
  final DateTime acquiredDate;
  final String? note;
  final int colorIndex;

  static const List<String> assetTypes = [
    'Gold',
    'Silver',
    'Cash',
    'Stocks',
    'Crypto',
    'Real Estate',
    'Vehicle',
    'Other',
  ];

  static const Map<String, String> defaultUnits = {
    'Gold': 'g',
    'Silver': 'g',
    'Cash': 'unit',
    'Stocks': 'shares',
    'Crypto': 'coins',
    'Real Estate': 'property',
    'Vehicle': 'item',
    'Other': 'item',
  };

  const AssetModel({
    required this.id,
    required this.name,
    this.assetType = 'Gold',
    this.quantity = 1.0,
    this.unit = 'g',
    required this.unitPrice,
    required this.acquiredDate,
    this.note,
    this.colorIndex = 7, // Amber/Gold default
  });

  double get totalValue => quantity * unitPrice;

  Color get color => ColorManager.categoryColorAt(colorIndex);

  IconData get icon {
    switch (assetType) {
      case 'Gold':
        return Icons.workspace_premium_rounded;
      case 'Silver':
        return Icons.diamond_outlined;
      case 'Cash':
        return Icons.payments_outlined;
      case 'Stocks':
        return Icons.candlestick_chart_rounded;
      case 'Crypto':
        return Icons.currency_bitcoin_rounded;
      case 'Real Estate':
        return Icons.apartment_rounded;
      case 'Vehicle':
        return Icons.directions_car_rounded;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  AssetModel copyWith({
    String? id,
    String? name,
    String? assetType,
    double? quantity,
    String? unit,
    double? unitPrice,
    DateTime? acquiredDate,
    String? note,
    int? colorIndex,
  }) {
    return AssetModel(
      id: id ?? this.id,
      name: name ?? this.name,
      assetType: assetType ?? this.assetType,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      acquiredDate: acquiredDate ?? this.acquiredDate,
      note: note ?? this.note,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'assetType': assetType,
        'quantity': quantity,
        'unit': unit,
        'unitPrice': unitPrice,
        'acquiredDate': acquiredDate.toIso8601String(),
        'note': note,
        'colorIndex': colorIndex,
      };

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Asset',
      assetType: json['assetType'] ?? 'Other',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: json['unit'] ?? 'item',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      acquiredDate: json['acquiredDate'] != null
          ? (DateTime.tryParse(json['acquiredDate']) ?? DateTime.now())
          : DateTime.now(),
      note: json['note'],
      colorIndex: (json['colorIndex'] as int?) ?? 7,
    );
  }
}

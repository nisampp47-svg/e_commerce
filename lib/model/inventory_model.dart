class InventoryModel {
  final String id;
  final String productId;
  final String? variantId;
  final int stockQuantity;
  final int reservedQuantity;
  final String location;
  final DateTime? updatedAt;

  const InventoryModel({
    required this.id,
    required this.productId,
    this.variantId,
    required this.stockQuantity,
    this.reservedQuantity = 0,
    this.location = 'Main Warehouse',
    this.updatedAt,
  });

  int get availableQuantity => (stockQuantity - reservedQuantity).clamp(0, stockQuantity);
  bool get isInStock => availableQuantity > 0;

  factory InventoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryModel(
      id: (json['id'] ?? '') as String,
      productId: (json['product_id'] ?? json['productId'] ?? '') as String,
      variantId: json['variant_id'] as String?,
      stockQuantity: (json['stock_quantity'] ?? json['stock'] as num?)?.toInt() ?? 0,
      reservedQuantity: (json['reserved_quantity'] as num?)?.toInt() ?? 0,
      location: (json['location'] ?? 'Main Warehouse') as String,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'variant_id': variantId,
        'stock_quantity': stockQuantity,
        'reserved_quantity': reservedQuantity,
        'location': location,
        'updated_at': updatedAt?.toIso8601String(),
      };
}

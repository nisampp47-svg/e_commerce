class ProductVariantModel {
  final String id;
  final String productId;
  final String sku;
  final double price;
  final double? discountPrice;
  final int stock;
  final String? color;
  final String? size;
  final String? material;
  final String? imageUrl;

  const ProductVariantModel({
    required this.id,
    required this.productId,
    required this.sku,
    required this.price,
    this.discountPrice,
    required this.stock,
    this.color,
    this.size,
    this.material,
    this.imageUrl,
  });

  double get effectivePrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    return ProductVariantModel(
      id: (json['id'] ?? '') as String,
      productId: (json['product_id'] ?? json['productId'] ?? '') as String,
      sku: (json['sku'] ?? '') as String,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (json['discount_price'] as num?)?.toDouble(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      color: json['color'] as String?,
      size: json['size'] as String?,
      material: json['material'] as String?,
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'sku': sku,
        'price': price,
        'discount_price': discountPrice,
        'stock': stock,
        'color': color,
        'size': size,
        'material': material,
        'image_url': imageUrl,
      };
}

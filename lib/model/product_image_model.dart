class ProductImageModel {
  final String id;
  final String productId;
  final String imageUrl;
  final int displayOrder;
  final bool isPrimary;
  final String? altText;

  const ProductImageModel({
    required this.id,
    required this.productId,
    required this.imageUrl,
    this.displayOrder = 0,
    this.isPrimary = false,
    this.altText,
  });

  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    return ProductImageModel(
      id: (json['id'] ?? '') as String,
      productId: (json['product_id'] ?? json['productId'] ?? '') as String,
      imageUrl: (json['image_url'] ?? json['imageUrl'] ?? json['image'] ?? '') as String,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      isPrimary: json['is_primary'] as bool? ?? false,
      altText: json['alt_text'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'image_url': imageUrl,
        'display_order': displayOrder,
        'is_primary': isPrimary,
        'alt_text': altText,
      };
}

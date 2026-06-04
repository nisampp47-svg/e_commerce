import 'brand_model.dart';
import 'category_model.dart';
import 'inventory_model.dart';
import 'product_image_model.dart';
import 'product_variant_model.dart';

class ProductModel {
  final String id;
  final String name;
  final String? description;
  final String? brandId;
  final String? brandName;
  final BrandModel? brand;
  final String categoryId;
  final String? categoryTitle;
  final CategoryModel? category;
  final double price;
  final double? discountPrice;
  final String? material;
  final double rating;
  final bool isActive;
  final bool isRecommended;
  final DateTime? createdAt;
  final String image;
  final List<ProductImageModel> images;
  final List<ProductVariantModel> variants;
  final InventoryModel? inventory;

  const ProductModel({
    required this.id,
    required this.name,
    this.description,
    this.brandId,
    this.brandName,
    this.brand,
    required this.categoryId,
    this.categoryTitle,
    this.category,
    required this.price,
    this.discountPrice,
    this.material,
    required this.rating,
    this.isActive = true,
    required this.isRecommended,
    this.createdAt,
    required this.image,
    this.images = const [],
    this.variants = const [],
    this.inventory,
  });

  /// Effective price considering discount_price or lowest variant price
  double get effectivePrice {
    if (discountPrice != null && discountPrice! > 0) {
      return discountPrice!;
    }
    return price;
  }

  /// Whether the product has a valid discount
  bool get hasDiscount => discountPrice != null && discountPrice! < price && discountPrice! > 0;

  /// Percentage discount if applicable
  int get discountPercentage {
    if (!hasDiscount) return 0;
    return (((price - discountPrice!) / price) * 100).round();
  }

  /// Calculates total available stock from inventory or sum of variants stock
  int get totalStock {
    if (inventory != null) {
      return inventory!.availableQuantity;
    }
    if (variants.isNotEmpty) {
      return variants.fold(0, (sum, v) => sum + v.stock);
    }
    return 10; // Default fallback stock
  }

  /// List of all image URLs (primary image + gallery images)
  List<String> get galleryImages {
    final list = <String>[];
    if (image.isNotEmpty) list.add(image);
    for (final img in images) {
      if (img.imageUrl.isNotEmpty && !list.contains(img.imageUrl)) {
        list.add(img.imageUrl);
      }
    }
    for (final v in variants) {
      if (v.imageUrl != null && v.imageUrl!.isNotEmpty && !list.contains(v.imageUrl)) {
        list.add(v.imageUrl!);
      }
    }
    return list;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Parse variants
    final variantsList = (json['product_variants'] as List? ?? json['variants'] as List? ?? [])
        .map((v) => ProductVariantModel.fromJson(v as Map<String, dynamic>))
        .toList();

    // Parse gallery images
    final imagesList = (json['product_images'] as List? ?? json['images'] as List? ?? [])
        .map((img) => ProductImageModel.fromJson(img as Map<String, dynamic>))
        .toList();

    // Parse brand object or name
    BrandModel? brandObj;
    if (json['brands'] != null && json['brands'] is Map<String, dynamic>) {
      brandObj = BrandModel.fromJson(json['brands'] as Map<String, dynamic>);
    }

    // Parse category object or title
    CategoryModel? categoryObj;
    if (json['categories'] != null && json['categories'] is Map<String, dynamic>) {
      categoryObj = CategoryModel.fromJson(json['categories'] as Map<String, dynamic>);
    }

    // Parse inventory object
    InventoryModel? inventoryObj;
    if (json['inventory'] != null && json['inventory'] is List && (json['inventory'] as List).isNotEmpty) {
      inventoryObj = InventoryModel.fromJson((json['inventory'] as List).first as Map<String, dynamic>);
    } else if (json['inventory'] != null && json['inventory'] is Map<String, dynamic>) {
      inventoryObj = InventoryModel.fromJson(json['inventory'] as Map<String, dynamic>);
    }

    double basePrice = (json['price'] as num?)?.toDouble() ?? 0.0;
    double? discount = (json['discount_price'] as num?)?.toDouble();

    if (basePrice == 0.0 && variantsList.isNotEmpty) {
      basePrice = variantsList.map((v) => v.price).reduce((a, b) => a < b ? a : b);
    }

    final mainImageUrl = (json['image_url'] ?? json['image'] ?? '') as String;

    return ProductModel(
      id: (json['id'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      description: json['description'] as String?,
      brandId: (json['brand_id'] ?? brandObj?.id) as String?,
      brandName: (brandObj?.name ?? json['brand_name'] ?? json['brands']?['name']) as String?,
      brand: brandObj,
      categoryId: (json['category_id'] ?? json['categoryId'] ?? categoryObj?.categoryId ?? '') as String,
      categoryTitle: (categoryObj?.categoryTitle ?? json['categories']?['title'] ?? json['category_title']) as String?,
      category: categoryObj,
      price: basePrice,
      discountPrice: discount,
      material: json['material'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] as bool? ?? true,
      isRecommended: json['is_recommended'] as bool? ?? false,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      image: mainImageUrl.isNotEmpty
          ? mainImageUrl
          : (imagesList.isNotEmpty ? imagesList.first.imageUrl : ''),
      images: imagesList,
      variants: variantsList,
      inventory: inventoryObj,
    );
  }

  factory ProductModel.fromSupabaseRelation(Map<String, dynamic> json) {
    return ProductModel.fromJson(json);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'brand_id': brandId,
        'brand_name': brandName,
        'category_id': categoryId,
        'category_title': categoryTitle,
        'price': price,
        'discount_price': discountPrice,
        'material': material,
        'rating': rating,
        'is_active': isActive,
        'is_recommended': isRecommended,
        'created_at': createdAt?.toIso8601String(),
        'image_url': image,
        'images': images.map((img) => img.toJson()).toList(),
        'variants': variants.map((v) => v.toJson()).toList(),
        if (inventory != null) 'inventory': inventory!.toJson(),
      };
}

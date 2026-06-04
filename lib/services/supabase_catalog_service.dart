import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/brand_model.dart';
import '../model/category_model.dart';
import '../model/inventory_model.dart';
import '../model/product_image_model.dart';
import '../model/product_model.dart';

class SupabaseCatalogService {
  SupabaseClient get _client => Supabase.instance.client;

  static const String _productSelectQuery = '''
    *,
    categories ( id, title, icon_name ),
    brands ( id, name, logo_url ),
    product_images ( id, product_id, image_url, display_order, is_primary, alt_text ),
    product_variants ( id, product_id, sku, price, discount_price, stock, color, size, material, image_url ),
    inventory ( id, product_id, variant_id, stock_quantity, reserved_quantity, location )
  ''';

  /// Fetches all categories directly from Supabase `categories` table.
  Future<List<CategoryModel>> getCategoriesFromSupabase() async {
    final response = await _client
        .from('categories')
        .select()
        .order('title', ascending: true);

    return (response as List)
        .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetches all brands directly from Supabase `brands` table.
  Future<List<BrandModel>> getBrandsFromSupabase() async {
    final response = await _client
        .from('brands')
        .select()
        .order('name', ascending: true);

    return (response as List)
        .map((json) => BrandModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetches all products with full 6-table relations directly from Supabase.
  Future<List<ProductModel>> getProductsFromSupabase() async {
    final response = await _client.from('products').select(_productSelectQuery);

    return (response as List)
        .map((json) => ProductModel.fromSupabaseRelation(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetches products filtered by category ID from Supabase.
  Future<List<ProductModel>> getProductsByCategoryFromSupabase(String categoryId) async {
    if (categoryId == 'all') {
      return getProductsFromSupabase();
    }
    final response = await _client
        .from('products')
        .select(_productSelectQuery)
        .eq('category_id', categoryId);

    return (response as List)
        .map((json) => ProductModel.fromSupabaseRelation(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetches products filtered by brand ID from Supabase.
  Future<List<ProductModel>> getProductsByBrandFromSupabase(String brandId) async {
    final response = await _client
        .from('products')
        .select(_productSelectQuery)
        .eq('brand_id', brandId);

    return (response as List)
        .map((json) => ProductModel.fromSupabaseRelation(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetches images for a product directly from Supabase `product_images` table.
  Future<List<ProductImageModel>> getProductImagesFromSupabase(String productId) async {
    final response = await _client
        .from('product_images')
        .select()
        .eq('product_id', productId)
        .order('display_order', ascending: true);

    return (response as List)
        .map((json) => ProductImageModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetches inventory entry for a product directly from Supabase `inventory` table.
  Future<InventoryModel?> getInventoryFromSupabase(String productId) async {
    final response = await _client
        .from('inventory')
        .select()
        .eq('product_id', productId)
        .limit(1);

    final list = response as List;
    if (list.isNotEmpty) {
      return InventoryModel.fromJson(list.first as Map<String, dynamic>);
    }
    return null;
  }

  /// Inserts or updates a complete product and its child records in Supabase database tables.
  Future<void> saveProductToSupabase(ProductModel product) async {
    // 1. Insert/Update into `products` table
    await _client.from('products').upsert({
      'id': product.id,
      'name': product.name,
      'description': product.description,
      'brand_id': product.brandId,
      'category_id': product.categoryId,
      'price': product.price,
      'discount_price': product.discountPrice,
      'material': product.material,
      'rating': product.rating,
      'is_active': product.isActive,
      'is_recommended': product.isRecommended,
      'image_url': product.image,
    });

    // 2. Insert/Update into `product_images` table
    for (final img in product.images) {
      await _client.from('product_images').upsert({
        'id': img.id,
        'product_id': product.id,
        'image_url': img.imageUrl,
        'display_order': img.displayOrder,
        'is_primary': img.isPrimary,
        'alt_text': img.altText,
      });
    }

    // 3. Insert/Update into `product_variants` table
    for (final v in product.variants) {
      await _client.from('product_variants').upsert({
        'id': v.id,
        'product_id': product.id,
        'sku': v.sku,
        'price': v.price,
        'discount_price': v.discountPrice,
        'stock': v.stock,
        'color': v.color,
        'size': v.size,
        'material': v.material,
        'image_url': v.imageUrl,
      });
    }

    // 4. Insert/Update into `inventory` table
    if (product.inventory != null) {
      await _client.from('inventory').upsert({
        'id': product.inventory!.id,
        'product_id': product.id,
        'variant_id': product.inventory!.variantId,
        'stock_quantity': product.inventory!.stockQuantity,
        'reserved_quantity': product.inventory!.reservedQuantity,
        'location': product.inventory!.location,
      });
    }
  }

  /// Updates stock quantity directly in Supabase `inventory` table.
  Future<void> updateInventoryInSupabase(String productId, int newQuantity) async {
    final existingInv = await getInventoryFromSupabase(productId);
    if (existingInv != null) {
      await _client.from('inventory').update({
        'stock_quantity': newQuantity,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', existingInv.id);
    } else {
      await _client.from('inventory').insert({
        'product_id': productId,
        'stock_quantity': newQuantity,
        'reserved_quantity': 0,
        'location': 'Main Warehouse',
      });
    }
  }

  /// Deletes a product from Supabase `products` table (Cascade deletes images, variants, inventory).
  Future<void> deleteProductFromSupabase(String productId) async {
    await _client.from('products').delete().eq('id', productId);
  }
}

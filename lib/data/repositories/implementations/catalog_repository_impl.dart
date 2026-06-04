import 'package:flutter/foundation.dart';
import '../../../model/brand_model.dart';
import '../../../model/category_model.dart';
import '../../../model/inventory_model.dart';
import '../../../model/product_image_model.dart';
import '../../../model/product_model.dart';
import '../../../services/supabase_catalog_service.dart';
import '../interfaces/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  final SupabaseCatalogService _supabaseCatalogService = SupabaseCatalogService();

  @override
  Future<void> seedDatabase() async {
    // Seeding is managed directly via Supabase SQL script `supabase_schema.sql`
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      return await _supabaseCatalogService.getCategoriesFromSupabase();
    } catch (e) {
      debugPrint('Supabase getCategories error: $e');
      return [];
    }
  }

  @override
  Future<List<BrandModel>> getBrands() async {
    try {
      return await _supabaseCatalogService.getBrandsFromSupabase();
    } catch (e) {
      debugPrint('Supabase getBrands error: $e');
      return [];
    }
  }

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      return await _supabaseCatalogService.getProductsFromSupabase();
    } catch (e) {
      debugPrint('Supabase getProducts error: $e');
      return [];
    }
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
    if (categoryId == 'all') {
      return getProducts();
    }

    try {
      return await _supabaseCatalogService.getProductsByCategoryFromSupabase(categoryId);
    } catch (e) {
      debugPrint('Supabase getProductsByCategory error: $e');
      return [];
    }
  }

  @override
  Future<List<ProductModel>> getProductsByBrand(String brandId) async {
    try {
      return await _supabaseCatalogService.getProductsByBrandFromSupabase(brandId);
    } catch (e) {
      debugPrint('Supabase getProductsByBrand error: $e');
      return [];
    }
  }

  @override
  Future<List<ProductImageModel>> getProductImages(String productId) async {
    try {
      return await _supabaseCatalogService.getProductImagesFromSupabase(productId);
    } catch (e) {
      debugPrint('Supabase getProductImages error: $e');
      return [];
    }
  }

  @override
  Future<InventoryModel?> getInventory(String productId) async {
    try {
      return await _supabaseCatalogService.getInventoryFromSupabase(productId);
    } catch (e) {
      debugPrint('Supabase getInventory error: $e');
      return null;
    }
  }

  @override
  Future<void> saveProduct(ProductModel product) async {
    await _supabaseCatalogService.saveProductToSupabase(product);
  }

  @override
  Future<void> updateInventory(String productId, int newStock) async {
    await _supabaseCatalogService.updateInventoryInSupabase(productId, newStock);
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _supabaseCatalogService.deleteProductFromSupabase(productId);
  }
}

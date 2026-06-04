import '../../../model/brand_model.dart';
import '../../../model/category_model.dart';
import '../../../model/inventory_model.dart';
import '../../../model/product_image_model.dart';
import '../../../model/product_model.dart';

abstract class CatalogRepository {
  Future<List<CategoryModel>> getCategories();
  Future<List<BrandModel>> getBrands();
  Future<List<ProductModel>> getProducts();
  Future<List<ProductModel>> getProductsByCategory(String categoryId);
  Future<List<ProductModel>> getProductsByBrand(String brandId);
  Future<List<ProductImageModel>> getProductImages(String productId);
  Future<InventoryModel?> getInventory(String productId);

  // Supabase Database Management & Mutations
  Future<void> saveProduct(ProductModel product);
  Future<void> updateInventory(String productId, int newStock);
  Future<void> deleteProduct(String productId);
  Future<void> seedDatabase();
}

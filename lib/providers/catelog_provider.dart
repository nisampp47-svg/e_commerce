import 'package:flutter/material.dart';
import '../core/service_locator.dart';
import '../data/repositories/interfaces/catalog_repository.dart';
import '../model/brand_model.dart';
import '../model/category_model.dart';
import '../model/product_model.dart';

class CatalogProvider extends ChangeNotifier {
  final CatalogRepository _repository = getIt<CatalogRepository>();

  List<CategoryModel> _categories = [];
  List<BrandModel> _brands = [];
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  String _selectedCategoryId = 'all';
  String? _selectedBrandId;
  bool _isLoading = false;

  List<CategoryModel> get categories => _categories;
  List<BrandModel> get brands => _brands;
  List<ProductModel> get allProducts => _products;
  List<ProductModel> get products => _filteredProducts;
  List<ProductModel> get recommendedProducts =>
      _filteredProducts.where((p) => p.isRecommended).toList();
  String get selectedCategoryId => _selectedCategoryId;
  String? get selectedBrandId => _selectedBrandId;
  bool get isLoading => _isLoading;

  Future<void> loadCatalog() async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repository.getCategories(),
        _repository.getProducts(),
        _repository.getBrands(),
      ]);
      _categories = results[0] as List<CategoryModel>;
      _products = results[1] as List<ProductModel>;
      _brands = results[2] as List<BrandModel>;
      _filteredProducts = _products;
    } catch (e) {
      debugPrint('Error loading catalog: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadCategories() async {
    try {
      _categories = await _repository.getCategories();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading categories: $e');
    }
  }

  Future<void> loadBrands() async {
    try {
      _brands = await _repository.getBrands();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading brands: $e');
    }
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      _products = await _repository.getProducts();
      _filteredProducts = _products;
    } catch (e) {
      debugPrint('Error loading products: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> filterByCategory(String categoryId) async {
    _selectedCategoryId = categoryId;
    _selectedBrandId = null;
    _isLoading = true;
    notifyListeners();
    try {
      _filteredProducts = await _repository.getProductsByCategory(categoryId);
    } catch (e) {
      debugPrint('Error filtering products: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> filterByBrand(String brandId) async {
    _selectedBrandId = brandId;
    _isLoading = true;
    notifyListeners();
    try {
      _filteredProducts = await _repository.getProductsByBrand(brandId);
    } catch (e) {
      debugPrint('Error filtering products by brand: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Saves a product directly into Supabase database tables
  Future<void> saveProductToSupabase(ProductModel product) async {
    try {
      await _repository.saveProduct(product);
      await loadProducts();
    } catch (e) {
      debugPrint('Error saving product to Supabase: $e');
      rethrow;
    }
  }

  /// Updates inventory stock count directly in Supabase database tables
  Future<void> updateInventoryInSupabase(String productId, int newStock) async {
    try {
      await _repository.updateInventory(productId, newStock);
      await loadProducts();
    } catch (e) {
      debugPrint('Error updating inventory in Supabase: $e');
      rethrow;
    }
  }

  /// Deletes a product directly from Supabase database tables
  Future<void> deleteProductFromSupabase(String productId) async {
    try {
      await _repository.deleteProduct(productId);
      await loadProducts();
    } catch (e) {
      debugPrint('Error deleting product from Supabase: $e');
      rethrow;
    }
  }
}

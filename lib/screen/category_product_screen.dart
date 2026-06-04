import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:e_commerce/providers/catelog_provider.dart';
import 'package:e_commerce/widget/product_grid_view.dart';

class CategoryProductsScreen extends StatelessWidget {
  final String categoryId;
  final String title;

  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final filteredProducts = categoryId == "all"
        ? catalog.allProducts
        : catalog.allProducts.where((p) => p.categoryId == categoryId).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SingleChildScrollView(
        child: ProductGridView(products: filteredProducts),
      ),
    );
  }
}

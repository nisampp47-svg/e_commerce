import 'package:e_commerce/core/app_constants.dart';
import 'package:e_commerce/main.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:e_commerce/model/category_model.dart';
import 'package:e_commerce/widget/category_icons.dart';
import 'package:e_commerce/widget/home_banner.dart';
import 'package:e_commerce/widget/populer_item_card.dart';
import 'package:e_commerce/widget/product_card.dart';
import 'package:e_commerce/widget/search_bar.dart';
import 'package:e_commerce/widget/product_grid_view.dart';
import 'package:e_commerce/providers/search_provider.dart';
import 'package:e_commerce/providers/catelog_provider.dart';
import 'package:e_commerce/model/product_model.dart';

class MyHomeScreen extends StatefulWidget {
  const MyHomeScreen({super.key});

  @override
  State<MyHomeScreen> createState() => _MyHomeScreenState();
}

class _MyHomeScreenState extends State<MyHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogProvider>().loadCatalog();
    });
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    VoidCallback? onSeeAll,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppPadding.horizontalPadding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (onSeeAll != null)
            TextButton(onPressed: onSeeAll, child: const Text("See All")),
        ],
      ),
    );
  }

  Widget _buildThemeToggle() {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        final isDark = mode == ThemeMode.dark;
        return IconButton(
          icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          onPressed: () {
            themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final searchProvider = context.watch<SearchProvider>();
    final catalogProvider = context.watch<CatalogProvider>();
    final isSearching = searchProvider.query.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Location",
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on,
                    size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 4),
                const Text(
                  "New York, USA",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        actions: [
          _buildThemeToggle(),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: catalogProvider.isLoading && catalogProvider.products.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: AppPadding.screenPadding,
                    child: MySearchBar(
                      key: PageStorageKey('home_search'),
                      icon: Icons.tune,
                    ),
                  ),

                  if (isSearching)
                    _buildSearchResults(searchProvider, theme)
                  else
                    _buildHomeContent(context, theme, catalogProvider),
                ],
              ),
            ),
    );
  }

  Widget _buildSearchResults(SearchProvider provider, ThemeData theme) {
    if (provider.results.isEmpty && !provider.isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 64),
          child: Column(
            children: [
              Icon(Icons.search_off,
                  size: 64, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              Text('No matches for "${provider.query}"',
                  style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search Results',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ProductGridView(
            products: provider.results,
            searchQuery: provider.query,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHomeContent(BuildContext context, ThemeData theme, CatalogProvider catalog) {
    final categories = [
      const CategoryModel(categoryId: 'all', categoryTitle: 'All', icon: Icons.grid_view_rounded),
      ...catalog.categories,
    ];
    final selectedCategoryId = catalog.selectedCategoryId;
    final recommendedProducts = catalog.recommendedProducts;
    final filteredProducts = catalog.products;

    String sectionTitle = "Recommended for You";
    if (selectedCategoryId != "all") {
      final foundCat = categories.firstWhere(
        (c) => c.categoryId == selectedCategoryId,
        orElse: () => categories.first,
      );
      sectionTitle = "Results for ${foundCat.categoryTitle}";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeBanner(),
        const SizedBox(height: AppPadding.large),

        _buildSectionHeader(
          context,
          title: "Categories",
          onSeeAll: () => context.pushNamed('catalog'),
        ),

        const SizedBox(height: AppPadding.small),

        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppPadding.medium),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return CategoryIcons(
                category: category,
                isSelected: selectedCategoryId == category.categoryId,
                onTap: () => catalog.filterByCategory(category.categoryId),
              );
            },
          ),
        ),

        const SizedBox(height: AppPadding.large),

        _buildSectionHeader(context, title: sectionTitle),

        const SizedBox(height: AppPadding.medium),

        SizedBox(
          height: 300,
          child: ListView.builder(
            key: ValueKey('recommended_$selectedCategoryId'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppPadding.medium),
            itemCount: recommendedProducts.length,
            itemBuilder: (context, index) {
              final product = recommendedProducts[index];
              return Padding(
                padding: const EdgeInsets.only(right: AppPadding.medium),
                child: SizedBox(
                  width: 180,
                  child: ProductListCard(
                    product: product,
                    onTap: () => context.pushNamed(
                      'product_detail',
                      pathParameters: {'id': product.id},
                      extra: product,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: AppPadding.large),

        _buildSectionHeader(context, title: "Popular Items"),

        ListView.builder(
          key: ValueKey('popular_$selectedCategoryId'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: AppPadding.screenPadding,
          itemCount: filteredProducts.length.clamp(0, 4),
          itemBuilder: (context, index) {
            final product = filteredProducts[index];
            return PopularItemCard(
              product: product,
              onTap: () => context.pushNamed(
                'product_detail',
                pathParameters: {'id': product.id},
                extra: product,
              ),
            );
          },
        ),
      ],
    );
  }
}

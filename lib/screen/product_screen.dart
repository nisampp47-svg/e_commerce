import 'package:e_commerce/core/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce/model/product_model.dart';
import 'package:e_commerce/model/product_variant_model.dart';
import 'package:e_commerce/widget/expantable_text.dart';
import 'package:e_commerce/providers/cart_provider.dart';
import 'package:e_commerce/services/supabase_images.dart';

class ProductHeroScreen extends StatefulWidget {
  final ProductModel product;

  const ProductHeroScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductHeroScreen> createState() => _ProductHeroScreenState();
}

class _ProductHeroScreenState extends State<ProductHeroScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  int _selectedImageIndex = 0;
  ProductVariantModel? _selectedVariant;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeIn);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    if (widget.product.variants.isNotEmpty) {
      _selectedVariant = widget.product.variants.first;
    }

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    final gallery = product.galleryImages;
    final activeImage = (gallery.isNotEmpty && _selectedImageIndex < gallery.length)
        ? gallery[_selectedImageIndex]
        : product.image;

    final currentPrice = _selectedVariant?.effectivePrice ?? product.effectivePrice;
    final originalPrice = _selectedVariant?.price ?? product.price;
    final hasDiscount = _selectedVariant?.hasDiscount ?? product.hasDiscount;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: size.height * 0.45,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'product_image_${product.id}',
                    child: SupabaseImage(
                      imageName: activeImage,
                      width: size.width,
                      height: size.height * 0.45,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (hasDiscount)
                    Positioned(
                      top: 100,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 4),
                          ],
                        ),
                        child: Text(
                          '${product.discountPercentage}% OFF',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.7),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.7),
                  child: IconButton(
                    icon: const Icon(Icons.favorite_border),
                    onPressed: () {},
                  ),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(AppPadding.large),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Gallery Thumbnails
                      if (gallery.length > 1) ...[
                        SizedBox(
                          height: 70,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: gallery.length,
                            itemBuilder: (context, index) {
                              final isSelected = index == _selectedImageIndex;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedImageIndex = index;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected
                                          ? theme.colorScheme.primary
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SupabaseImage(
                                      imageName: gallery[index],
                                      width: 66,
                                      height: 66,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppPadding.medium),
                      ],

                      // Brand Chip & Category
                      Row(
                        children: [
                          if (product.brandName != null && product.brandName!.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                product.brandName!,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (product.categoryTitle != null)
                            Text(
                              product.categoryTitle!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Title & Rating & Price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.star, size: 18, color: Colors.amber),
                                    const SizedBox(width: 4),
                                    Text(
                                      product.rating.toStringAsFixed(1),
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "(128 Reviews)",
                                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "₹${currentPrice.toStringAsFixed(0)}",
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (hasDiscount)
                                Text(
                                  "₹${originalPrice.toStringAsFixed(0)}",
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppPadding.large),

                      // Stock / Inventory Status
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: product.totalStock > 0
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: product.totalStock > 0 ? Colors.green : Colors.red,
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              product.totalStock > 0 ? Icons.check_circle : Icons.error,
                              size: 16,
                              color: product.totalStock > 0 ? Colors.green : Colors.red,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              product.totalStock > 0
                                  ? "In Stock: ${product.totalStock} units available"
                                  : "Out of Stock",
                              style: TextStyle(
                                color: product.totalStock > 0 ? Colors.green.shade800 : Colors.red.shade800,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppPadding.large),

                      // Product Variants (Colors & Sizes)
                      if (product.variants.isNotEmpty) ...[
                        Text(
                          "Variants",
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: AppPadding.small),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: product.variants.map((variant) {
                            final isSelected = _selectedVariant?.id == variant.id;
                            final labelParts = <String>[];
                            if (variant.color != null) labelParts.add(variant.color!);
                            if (variant.size != null) labelParts.add(variant.size!);
                            final label = labelParts.isNotEmpty ? labelParts.join(" / ") : variant.sku;

                            return ChoiceChip(
                              label: Text(label),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedVariant = variant;
                                    if (variant.imageUrl != null && variant.imageUrl!.isNotEmpty) {
                                      final idx = gallery.indexOf(variant.imageUrl!);
                                      if (idx >= 0) _selectedImageIndex = idx;
                                    }
                                  });
                                }
                              },
                              selectedColor: theme.colorScheme.primaryContainer,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? theme.colorScheme.onPrimaryContainer
                                    : theme.colorScheme.onSurface,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: AppPadding.large),
                      ],

                      // Description Section
                      Text("Description", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppPadding.small),
                      ExpandableText(
                        text: product.description ??
                            "Experience premium comfort with this beautifully handcrafted piece. "
                                "Designed with high-density foam cushions and a solid wood frame, "
                                "this furniture item brings elegance and durability to your living space.",
                      ),
                      const SizedBox(height: AppPadding.large),

                      // Specifications Section
                      Text("Specifications", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppPadding.small),
                      _buildSpecRow("Brand", product.brandName ?? "LUXE Furniture"),
                      _buildSpecRow("Material", product.material ?? "Solid Wood & Premium Fabric"),
                      _buildSpecRow("Category", product.categoryTitle ?? product.categoryId),
                      _buildSpecRow("Warranty", "1 Year Manufacturer Warranty"),
                      const SizedBox(height: AppPadding.large),

                      // Size Guide Section
                      Text("Size Guide", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppPadding.small),
                      const Text("Standard size fits most living spaces seamlessly. Ergonomically designed for maximum seating comfort."),
                      const SizedBox(height: AppPadding.large),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppPadding.medium),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumBorderRadius),
                ),
                child: const Text("Buy Now"),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton(
                onPressed: product.totalStock == 0
                    ? null
                    : () async {
                        final cart = Provider.of<CartProvider>(context, listen: false);
                        await cart.addToCart(product);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${product.name} added to cart')),
                        );
                      },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumBorderRadius),
                ),
                child: Text(product.totalStock == 0 ? "Out of Stock" : "Add to Cart"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

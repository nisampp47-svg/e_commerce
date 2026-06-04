import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../providers/catelog_provider.dart';
import '../core/app_constants.dart';

class MySearchBar extends StatefulWidget {
  final IconData? icon;
  final VoidCallback? onIconTap;

  const MySearchBar({super.key, required this.icon, this.onIconTap});

  @override
  State<MySearchBar> createState() => _MySearchBarState();
}

class _MySearchBarState extends State<MySearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<SearchProvider>().query;
    _controller = TextEditingController(text: initialQuery);
    
    if (initialQuery.isNotEmpty) {
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: initialQuery.length),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final providerQuery = context.watch<SearchProvider>().query;
    if (_controller.text != providerQuery) {
      _controller.text = providerQuery;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: providerQuery.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isLoading = context.select<SearchProvider, bool>((p) => p.isLoading);
    final hasQuery = context.select<SearchProvider, bool>((p) => p.query.isNotEmpty);

    return SizedBox(
      height: 56,
      child: Row(
        children: [
          /// 🔍 Search Field
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: AppRadius.largeBorderRadius,
                boxShadow: isDark ? [] : AppShadows.light,
              ),
              child: TextField(
                controller: _controller,
                textAlignVertical: TextAlignVertical.center,
                style: theme.textTheme.bodyLarge,
                onChanged: (value) {
                  final catalogProducts = context.read<CatalogProvider>().allProducts;
                  context.read<SearchProvider>().onSearchChanged(value, catalogProducts);
                },
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded, 
                    color: theme.colorScheme.primary,
                    size: 22,
                  ),
                  hintText: "Search furniture, brands...",
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  suffixIcon: isLoading
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        )
                      : hasQuery
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 20),
                              onPressed: () {
                                _controller.clear();
                                context.read<SearchProvider>().clearSearch();
                                FocusScope.of(context).unfocus();
                              },
                            )
                          : null,
                ),
              ),
            ),
          ),

          if (widget.icon != null) ...[
            const SizedBox(width: 12),
            /// 🔔 Action Button
            GestureDetector(
              onTap: widget.onIconTap,
              child: Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: AppRadius.largeBorderRadius,
                  boxShadow: isDark ? [] : AppShadows.light,
                ),
                child: Icon(widget.icon, color: theme.colorScheme.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

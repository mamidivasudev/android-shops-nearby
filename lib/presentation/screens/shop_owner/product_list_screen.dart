import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../routes/app_router.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../../../domain/entities/product_entity.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  String _searchQuery = '';
  String? _selectedCategory;

  static const _categories = [
    ('all', 'All'),
    ('grocery', 'Grocery'),
    ('fruits', 'Fruits'),
    ('vegetables', 'Vegetables'),
    ('medical', 'Medical'),
    ('bakery', 'Bakery'),
    ('hardware', 'Hardware'),
    ('electronics', 'Electronics'),
    ('general', 'General Store'),
  ];

  @override
  Widget build(BuildContext context) {
    final shopAsync = ref.watch(ownerShopProvider);

    return Scaffold(
      appBar: const GradientAppBar(
        title: 'Product Catalogue',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.ownerProductForm),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Product', style: TextStyle(fontFamily: 'Outfit', color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
      ),
      body: shopAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => AppErrorWidget(
          message: err.toString(),
          onRetry: () => ref.invalidate(ownerShopProvider),
        ),
        data: (shop) {
          final productsAsync = ref.watch(ownerProductsProvider(shop.id));

          return Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Search products by name...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    filled: true,
                    fillColor: Theme.of(context).cardTheme.color ?? Colors.grey.withOpacity(0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Category Filter Scroll
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _categories.length,
                  itemBuilder: (ctx, idx) {
                    final cat = _categories[idx];
                    final isSelected = (_selectedCategory == null && cat.$1 == 'all') ||
                        (_selectedCategory == cat.$1);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = cat.$1 == 'all' ? null : cat.$1;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            cat.$2,
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Products list
              Expanded(
                child: productsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => AppErrorWidget(
                    message: err.toString(),
                    onRetry: () => ref.invalidate(ownerProductsProvider(shop.id)),
                  ),
                  data: (products) {
                    // Filter locally
                    var filtered = products.where((p) {
                      final matchQuery = p.name.toLowerCase().contains(_searchQuery);
                      final matchCat = _selectedCategory == null || p.categoryId == _selectedCategory;
                      return matchQuery && matchCat;
                    }).toList();

                    if (filtered.isEmpty) {
                      return EmptyStateWidget(
                        icon: Icons.inventory_2_outlined,
                        title: 'No products found',
                        subtitle: _searchQuery.isNotEmpty
                            ? 'Try search term with different spelling'
                            : 'Start by adding your first product using the button below!',
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(ownerProductsProvider(shop.id));
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                        itemCount: filtered.length,
                        itemBuilder: (ctx, idx) {
                          final product = filtered[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => context.push(
                                AppRoutes.ownerProductForm,
                                extra: product,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    // Product Image
                                    Container(
                                      width: 70,
                                      height: 70,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(12),
                                              child: Image.network(
                                                product.imageUrl!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => const Icon(
                                                  Icons.image_not_supported_rounded,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                            )
                                          : const Icon(
                                              Icons.inventory_2_rounded,
                                              color: AppColors.primary,
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.name,
                                            style: const TextStyle(
                                              fontFamily: 'Outfit',
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${AppHelpers.formatCurrency(product.price)} / ${product.unit}',
                                            style: const TextStyle(
                                              fontFamily: 'Outfit',
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.secondary,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: product.stockQuantity > 0
                                                      ? AppColors.success.withOpacity(0.12)
                                                      : AppColors.error.withOpacity(0.12),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  product.stockQuantity > 0
                                                      ? 'Stock: ${product.stockQuantity}'
                                                      : 'Out of Stock',
                                                  style: TextStyle(
                                                    fontFamily: 'Outfit',
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                    color: product.stockQuantity > 0
                                                        ? AppColors.success
                                                        : AppColors.error,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              if (!product.isAvailable)
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.warning.withOpacity(0.12),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: const Text(
                                                    'Hidden',
                                                    style: TextStyle(
                                                      fontFamily: 'Outfit',
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppColors.warning,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Edit Icon
                                    IconButton(
                                      icon: const Icon(Icons.edit_rounded, color: AppColors.primary),
                                      onPressed: () => context.push(
                                        AppRoutes.ownerProductForm,
                                        extra: product,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

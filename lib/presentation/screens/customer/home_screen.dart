import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../domain/entities/shop_entity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../../../routes/app_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final location = ref.watch(locationProvider);
    final radius = ref.watch(selectedRadiusProvider);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, ${user?.name.split(' ').first ?? 'there'} 👋',
                                  style: const TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Find shops near you',
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 13,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                // Cart badge
                                Stack(
                                  children: [
                                    IconButton(
                                      onPressed: () => context.push(AppRoutes.cart),
                                      icon: const Icon(Icons.shopping_cart_rounded,
                                          color: Colors.white),
                                    ),
                                    if (cart.itemCount > 0)
                                      Positioned(
                                        right: 6,
                                        top: 6,
                                        child: Container(
                                          width: 16,
                                          height: 16,
                                          decoration: const BoxDecoration(
                                            color: AppColors.accent,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${cart.itemCount}',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: () => context.push(AppRoutes.profile),
                                    icon: const Icon(Icons.person_rounded,
                                        color: Colors.white, size: 20),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Search bar
                        GestureDetector(
                          onTap: () {},
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.3)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.search_rounded,
                                    color: Colors.white70, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Search shops or products...',
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => context.push(AppRoutes.orderList),
                icon: const Icon(Icons.receipt_long_rounded, color: Colors.white),
                tooltip: 'My Orders',
              ),
            ],
          ),

          // Radius Filters
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          color: AppColors.primary, size: 16),
                      const SizedBox(width: 4),
                      location.when(
                        data: (pos) => Text(
                          '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}',
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        loading: () => const Text('Getting location...',
                            style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 12,
                                color: AppColors.textSecondary)),
                        error: (_, __) => const Text('Location unavailable',
                            style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 12,
                                color: AppColors.error)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: AppConstants.radiusOptions.map((r) {
                        final selected = radius == r;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => ref
                                .read(selectedRadiusProvider.notifier)
                                .state = r,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${r.toInt()} km',
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Quick Actions
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _quickAction(
                    context,
                    icon: Icons.camera_alt_rounded,
                    label: 'Photo List',
                    color: AppColors.secondary,
                    onTap: () => context.push(AppRoutes.imageRequest),
                  ),
                  const SizedBox(width: 12),
                  _quickAction(
                    context,
                    icon: Icons.receipt_long_rounded,
                    label: 'My Orders',
                    color: AppColors.primary,
                    onTap: () => context.push(AppRoutes.orderList),
                  ),
                  const SizedBox(width: 12),
                  _quickAction(
                    context,
                    icon: Icons.map_rounded,
                    label: 'Map View',
                    color: AppColors.warning,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),

          // Nearby Shops
          SliverToBoxAdapter(
            child: const SectionHeader(title: 'Nearby Shops'),
          ),

          // Shop list
          location.when(
            loading: () => SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, __) => const ShopCardShimmer(),
                childCount: 5,
              ),
            ),
            error: (e, _) => SliverFillRemaining(
              child: AppErrorWidget(
                message: e.toString(),
                onRetry: () => ref.invalidate(locationProvider),
              ),
            ),
            data: (pos) {
              final shopsAsync = ref.watch(
                nearbyShopsProvider(
                  NearbyShopsParams(pos.latitude, pos.longitude, radius),
                ),
              );
              return shopsAsync.when(
                loading: () => SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const ShopCardShimmer(),
                    childCount: 5,
                  ),
                ),
                error: (e, _) => SliverFillRemaining(
                  child: AppErrorWidget(message: e.toString()),
                ),
                data: (shops) => shops.isEmpty
                    ? SliverFillRemaining(
                        child: EmptyStateWidget(
                          icon: Icons.store_outlined,
                          title: 'No shops nearby',
                          subtitle:
                              'Try increasing the search radius or check back later',
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _ShopCard(shop: shops[i])
                              .animate(delay: (i * 50).ms)
                              .fadeIn()
                              .slideX(begin: 0.1),
                          childCount: shops.length,
                        ),
                      ),
              );
            },
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.imageRequest),
        backgroundColor: AppColors.secondary,
        icon: const Icon(Icons.document_scanner_rounded, color: Colors.white),
        label: const Text(
          'Scan List',
          style: TextStyle(
            fontFamily: 'Outfit',
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _quickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  final ShopEntity shop;
  const _ShopCard({required this.shop});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/shop/${shop.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Shop image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: shop.photoUrl != null
                  ? CachedNetworkImage(
                      imageUrl: shop.photoUrl!,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => const ShimmerBox(width: 80, height: 80),
                    )
                  : Container(
                      width: 80,
                      height: 80,
                      color: AppColors.primary.withOpacity(0.1),
                      child: const Icon(Icons.store_rounded,
                          color: AppColors.primary, size: 36),
                    ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          shop.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      StatusChip(
                        label: shop.isOpen ? 'Open' : 'Closed',
                        color: shop.isOpen ? AppColors.open : AppColors.closed,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    shop.address,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Rating
                      const Icon(Icons.star_rounded,
                          color: AppColors.warning, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        shop.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        ' (${shop.reviewCount})',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.location_on_rounded,
                          color: AppColors.primary, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        AppHelpers.formatDistance(shop.distanceKm ?? 0),
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  if (shop.homeDeliveryEnabled) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.delivery_dining_rounded,
                            color: AppColors.secondary, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          shop.deliveryCharge > 0
                              ? 'Delivery ₹${shop.deliveryCharge.toInt()}'
                              : 'Free Delivery',
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 11,
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

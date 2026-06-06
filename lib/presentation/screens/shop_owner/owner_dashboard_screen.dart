import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../../../routes/app_router.dart';

class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final shopAsync = ref.watch(ownerShopProvider);
    final pendingOrdersAsync = ref.watch(ownerOrdersProvider('REQUEST_SENT'));
    final allOrdersAsync = ref.watch(ownerOrdersProvider(null));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.heroGradient),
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
                                const Text('Dashboard',
                                    style: TextStyle(
                                        fontFamily: 'Outfit',
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white)),
                                Text('Welcome, ${user?.name.split(' ').first ?? ''}',
                                    style: const TextStyle(
                                        fontFamily: 'Outfit',
                                        color: Colors.white70,
                                        fontSize: 13)),
                              ],
                            ),
                            CircleAvatar(
                              radius: 20,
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
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => context.push(AppRoutes.ownerIncomingRequests),
                icon: pendingOrdersAsync.when(
                  data: (orders) => Badge(
                    isLabelVisible: orders.isNotEmpty,
                    label: Text('${orders.length}'),
                    child: const Icon(Icons.notifications_rounded, color: Colors.white),
                  ),
                  loading: () => const Icon(Icons.notifications_rounded, color: Colors.white),
                  error: (_, __) => const Icon(Icons.notifications_rounded, color: Colors.white),
                ),
              ),
            ],
          ),

          // Stats Cards
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: allOrdersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const SizedBox.shrink(),
                data: (orders) {
                  final pending = orders.where((o) =>
                      o.status == OrderStatus.requestSent ||
                      o.status == OrderStatus.shopReviewing).length;
                  final delivered = orders.where((o) =>
                      o.status == OrderStatus.delivered).length;
                  final revenue = orders
                      .where((o) => o.status == OrderStatus.delivered)
                      .fold<double>(0, (s, o) => s + o.grandTotal);

                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              title: 'Total Orders',
                              value: '${orders.length}',
                              icon: Icons.receipt_long_rounded,
                              color: AppColors.primary,
                            ).animate().fadeIn().slideY(begin: 0.3),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              title: 'Pending',
                              value: '$pending',
                              icon: Icons.pending_actions_rounded,
                              color: AppColors.warning,
                            ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              title: 'Delivered',
                              value: '$delivered',
                              icon: Icons.done_all_rounded,
                              color: AppColors.success,
                            ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              title: 'Revenue',
                              value: AppHelpers.formatCurrency(revenue),
                              icon: Icons.currency_rupee_rounded,
                              color: AppColors.secondary,
                            ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.3),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Quick Actions
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quick Actions',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _ActionButton(
                        icon: Icons.add_box_rounded,
                        label: 'Add Product',
                        color: AppColors.primary,
                        onTap: () => context.push(AppRoutes.ownerProductForm),
                      ),
                      const SizedBox(width: 10),
                      _ActionButton(
                        icon: Icons.inventory_2_rounded,
                        label: 'Products',
                        color: AppColors.secondary,
                        onTap: () => context.push(AppRoutes.ownerProducts),
                      ),
                      const SizedBox(width: 10),
                      _ActionButton(
                        icon: Icons.inbox_rounded,
                        label: 'Requests',
                        color: AppColors.warning,
                        onTap: () =>
                            context.push(AppRoutes.ownerIncomingRequests),
                      ),
                      const SizedBox(width: 10),
                      _ActionButton(
                        icon: Icons.manage_history_rounded,
                        label: 'Orders',
                        color: AppColors.info,
                        onTap: () =>
                            context.push(AppRoutes.ownerOrderManagement),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Shop Info
          SliverToBoxAdapter(
            child: shopAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (shop) => Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.store_rounded,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(shop.name,
                                style: const TextStyle(
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16)),
                            Text(shop.address,
                                style: const TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 12,
                                    color: AppColors.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      Switch(
                        value: shop.isOpen,
                        activeColor: AppColors.success,
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Recent Orders
          const SliverToBoxAdapter(
            child: SectionHeader(title: 'Recent Orders'),
          ),
          allOrdersAsync.when(
            loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator())),
            error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
            data: (orders) {
              final recent = orders.take(5).toList();
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _RecentOrderTile(order: recent[i]),
                  childCount: recent.length,
                ),
              );
            },
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              )),
          const SizedBox(height: 2),
          Text(title,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 12,
                color: AppColors.textSecondary,
              )),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentOrderTile extends StatelessWidget {
  final order;
  const _RecentOrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () =>
          context.push('/owner/requests/${order.id}'),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.receipt_rounded,
            color: AppColors.primary, size: 20),
      ),
      title: Text(order.id.substring(0, 8).toUpperCase(),
          style: const TextStyle(
              fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(order.status.label,
          style: const TextStyle(
              fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary)),
      trailing: Text(AppHelpers.timeAgo(order.createdAt),
          style: const TextStyle(
              fontFamily: 'Outfit', fontSize: 11, color: AppColors.textHint)),
    );
  }
}

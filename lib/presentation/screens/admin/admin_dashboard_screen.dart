import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/network/dio_client.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../../../routes/app_router.dart';

// Admin stats provider
final adminStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final res = await DioClient.instance.get('/admin/stats');
  return res.data as Map<String, dynamic>;
});

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.heroGradient),
                child: const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Admin Panel',
                            style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        Text('System overview',
                            style: TextStyle(
                                fontFamily: 'Outfit',
                                color: Colors.white70,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Stats
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: statsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const SizedBox.shrink(),
                data: (stats) => Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _AdminStatCard(
                          title: 'Total Shops',
                          value: '${stats['totalShops'] ?? 0}',
                          icon: Icons.store_rounded,
                          color: AppColors.primary,
                        ).animate().fadeIn().slideY(begin: 0.3)),
                        const SizedBox(width: 12),
                        Expanded(child: _AdminStatCard(
                          title: 'Customers',
                          value: '${stats['totalCustomers'] ?? 0}',
                          icon: Icons.people_rounded,
                          color: AppColors.secondary,
                        ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.3)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _AdminStatCard(
                          title: 'Total Orders',
                          value: '${stats['totalOrders'] ?? 0}',
                          icon: Icons.receipt_long_rounded,
                          color: AppColors.warning,
                        ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3)),
                        const SizedBox(width: 12),
                        Expanded(child: _AdminStatCard(
                          title: 'Revenue',
                          value: AppHelpers.formatCurrency(
                              (stats['totalRevenue'] as num?)?.toDouble() ?? 0),
                          icon: Icons.currency_rupee_rounded,
                          color: AppColors.success,
                        ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.3)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Navigation Cards
          const SliverToBoxAdapter(
            child: SectionHeader(title: 'Manage'),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildListDelegate([
                _NavCard(
                  icon: Icons.store_rounded,
                  title: 'Shops',
                  subtitle: 'Manage shop registrations',
                  color: AppColors.primary,
                  onTap: () => context.push(AppRoutes.adminShops),
                ),
                _NavCard(
                  icon: Icons.people_rounded,
                  title: 'Users',
                  subtitle: 'Manage customers & owners',
                  color: AppColors.secondary,
                  onTap: () => context.push(AppRoutes.adminUsers),
                ),
                _NavCard(
                  icon: Icons.receipt_long_rounded,
                  title: 'Orders',
                  subtitle: 'View all platform orders',
                  color: AppColors.warning,
                  onTap: () => context.push(AppRoutes.adminOrders),
                ),
                _NavCard(
                  icon: Icons.bar_chart_rounded,
                  title: 'Reports',
                  subtitle: 'Analytics & insights',
                  color: AppColors.info,
                  onTap: () {},
                ),
              ]),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _AdminStatCard({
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
                  color: color)),
          Text(title,
              style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(
                    fontFamily: 'Outfit', fontWeight: FontWeight.w700, fontSize: 15)),
            Text(subtitle,
                style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 11,
                    color: AppColors.textSecondary),
                maxLines: 2),
          ],
        ),
      ),
    );
  }
}

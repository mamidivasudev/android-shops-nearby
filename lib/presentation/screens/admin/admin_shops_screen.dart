import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/network/dio_client.dart';
import '../../widgets/common/common_widgets.dart';

final adminShopsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final res = await DioClient.instance.get('/admin/shops');
  return List<Map<String, dynamic>>.from(res.data);
});

class AdminShopsScreen extends ConsumerWidget {
  const AdminShopsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopsAsync = ref.watch(adminShopsProvider);

    return Scaffold(
      appBar: const GradientAppBar(title: 'Shop Management'),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(adminShopsProvider),
        child: shopsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppErrorWidget(
              message: e.toString(),
              onRetry: () => ref.invalidate(adminShopsProvider)),
          data: (shops) => shops.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.store_outlined, title: 'No shops registered')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: shops.length,
                  itemBuilder: (ctx, i) => _ShopAdminTile(
                    shop: shops[i],
                    onToggle: () async {
                      await DioClient.instance
                          .put('/admin/shops/${shops[i]['id']}/toggle-status');
                      ref.invalidate(adminShopsProvider);
                    },
                    onApprove: () async {
                      await DioClient.instance
                          .put('/admin/shops/${shops[i]['id']}/approve');
                      ref.invalidate(adminShopsProvider);
                    },
                  ),
                ),
        ),
      ),
    );
  }
}

class _ShopAdminTile extends StatelessWidget {
  final Map<String, dynamic> shop;
  final VoidCallback onToggle;
  final VoidCallback onApprove;

  const _ShopAdminTile(
      {required this.shop, required this.onToggle, required this.onApprove});

  @override
  Widget build(BuildContext context) {
    final isActive = shop['is_active'] as bool? ?? true;
    final isApproved = shop['is_approved'] as bool? ?? true;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.store_rounded, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shop['name'] ?? '',
                        style: const TextStyle(
                            fontFamily: 'Outfit', fontWeight: FontWeight.w700)),
                    Text(shop['address'] ?? '',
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
                value: isActive,
                activeColor: AppColors.success,
                onChanged: (_) => onToggle(),
              ),
            ],
          ),
          if (!isApproved) ...[
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: onApprove,
              icon: const Icon(Icons.verified_rounded, size: 16),
              label: const Text('Approve Shop'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                minimumSize: const Size(double.infinity, 40),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

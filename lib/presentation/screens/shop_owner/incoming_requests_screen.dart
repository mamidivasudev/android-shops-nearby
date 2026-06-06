import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/order_entity.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../../../routes/app_router.dart';

class IncomingRequestsScreen extends ConsumerWidget {
  const IncomingRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ownerOrdersProvider('REQUEST_SENT'));

    return Scaffold(
      appBar: const GradientAppBar(title: 'Incoming Requests'),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(ownerOrdersProvider('REQUEST_SENT')),
        child: ordersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppErrorWidget(message: e.toString()),
          data: (orders) => orders.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.inbox_outlined,
                  title: 'No new requests',
                  subtitle: 'Customer orders will appear here',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (ctx, i) => _RequestCard(order: orders[i]),
                ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final OrderEntity order;
  const _RequestCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/owner/requests/${order.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withOpacity(0.15)),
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
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.person_rounded,
                      color: AppColors.warning, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.id.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(
                            fontFamily: 'Outfit', fontWeight: FontWeight.w700),
                      ),
                      Text(AppHelpers.timeAgo(order.createdAt),
                          style: const TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const StatusChip(label: 'New', color: AppColors.warning),
              ],
            ),
            const Divider(height: 16),
            Text('${order.items.length} item(s) requested',
                style: const TextStyle(
                    fontFamily: 'Outfit', fontSize: 13, color: AppColors.textSecondary)),
            if (order.customerNote != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.note_alt_outlined,
                      size: 14, color: AppColors.textHint),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(order.customerNote!,
                        style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 12,
                            color: AppColors.textHint),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.push('/owner/requests/${order.id}'),
              icon: const Icon(Icons.rate_review_rounded, size: 16),
              label: const Text('Review Request'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

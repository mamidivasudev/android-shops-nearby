import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../domain/entities/order_entity.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/common_widgets.dart';

class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(customerOrdersProvider);

    return Scaffold(
      appBar: const GradientAppBar(title: 'My Orders'),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(customerOrdersProvider),
        child: ordersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppErrorWidget(
            message: e.toString(),
            onRetry: () => ref.invalidate(customerOrdersProvider),
          ),
          data: (orders) => orders.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders yet',
                  subtitle: 'Browse shops and place your first order',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (ctx, i) => _OrderCard(order: orders[i]),
                ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderEntity order;
  const _OrderCard({required this.order});

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.error;
      case OrderStatus.outForDelivery:
        return AppColors.info;
      case OrderStatus.accepted:
      case OrderStatus.packing:
      case OrderStatus.ready:
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/orders/${order.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.shopName,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusChip(
                  label: order.status.label,
                  color: _statusColor(order.status),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${order.items.length} items · ${order.totalAmount != null ? AppHelpers.formatCurrency(order.grandTotal) : "Pending confirmation"}',
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppHelpers.formatDate(order.createdAt),
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 12,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 12),
            // Mini timeline
            _MiniTimeline(status: order.status),
          ],
        ),
      ),
    );
  }
}

class _MiniTimeline extends StatelessWidget {
  final OrderStatus status;
  const _MiniTimeline({required this.status});

  static const _steps = [
    OrderStatus.requestSent,
    OrderStatus.accepted,
    OrderStatus.packing,
    OrderStatus.ready,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.cancelled) {
      return const StatusChip(label: 'Order Cancelled', color: AppColors.error);
    }

    final currentIndex = _steps.indexOf(status);
    return Row(
      children: _steps.asMap().entries.map((e) {
        final done = e.key <= currentIndex;
        final current = e.key == currentIndex;
        return Expanded(
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: done ? AppColors.primary : AppColors.textHint.withOpacity(0.3),
                  shape: BoxShape.circle,
                  boxShadow: current
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 6,
                            spreadRadius: 2,
                          )
                        ]
                      : [],
                ),
              ),
              if (e.key < _steps.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    color: done && e.key < currentIndex
                        ? AppColors.primary
                        : AppColors.textHint.withOpacity(0.2),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/order_entity.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/common_widgets.dart';

class OrderManagementScreen extends ConsumerStatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  ConsumerState<OrderManagementScreen> createState() =>
      _OrderManagementScreenState();
}

class _OrderManagementScreenState extends ConsumerState<OrderManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _tabs = ['All', 'Accepted', 'Packing', 'Ready', 'Delivered'];
  final _statuses = [null, 'ACCEPTED', 'PACKING', 'READY', 'DELIVERED'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Management',
            style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _statuses
            .map((s) => _OrderTab(status: s))
            .toList(),
      ),
    );
  }
}

class _OrderTab extends ConsumerWidget {
  final String? status;
  const _OrderTab({required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ownerOrdersProvider(status));

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(ownerOrdersProvider(status)),
      child: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorWidget(message: e.toString()),
        data: (orders) => orders.isEmpty
            ? const EmptyStateWidget(
                icon: Icons.receipt_long_outlined,
                title: 'No orders here',
                subtitle: 'Orders in this status will appear here',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (ctx, i) => _OrderManageCard(order: orders[i]),
              ),
      ),
    );
  }
}

class _OrderManageCard extends ConsumerWidget {
  final OrderEntity order;
  const _OrderManageCard({required this.order});

  static const _nextStatusMap = {
    OrderStatus.accepted: OrderStatus.packing,
    OrderStatus.packing: OrderStatus.ready,
    OrderStatus.ready: OrderStatus.outForDelivery,
    OrderStatus.outForDelivery: OrderStatus.delivered,
  };

  static const _nextStatusLabel = {
    OrderStatus.accepted: 'Start Packing',
    OrderStatus.packing: 'Mark Ready',
    OrderStatus.ready: 'Out for Delivery',
    OrderStatus.outForDelivery: 'Mark Delivered',
  };

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.error;
      case OrderStatus.outForDelivery:
        return AppColors.info;
      case OrderStatus.ready:
        return AppColors.secondary;
      default:
        return AppColors.warning;
    }
  }

  Future<void> _advanceStatus(WidgetRef ref, BuildContext context) async {
    final next = _nextStatusMap[order.status];
    if (next == null) return;

    try {
      final ds = ref.read(orderRemoteDatasourceProvider);
      await ds.updateOrderStatus(
          order.id, next.name.toUpperCase().replaceAll(RegExp(r'(?<=[a-z])(?=[A-Z])'), '_'));
      ref.invalidate(ownerOrdersProvider(null));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order status updated to ${next.label}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nextLabel = _nextStatusLabel[order.status];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order #${order.id.substring(0, 8).toUpperCase()}',
                  style: const TextStyle(
                      fontFamily: 'Outfit', fontWeight: FontWeight.w700)),
              StatusChip(
                  label: order.status.label,
                  color: _statusColor(order.status)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${order.items.length} items · ${order.totalAmount != null ? AppHelpers.formatCurrency(order.grandTotal) : "TBD"}',
            style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13,
                color: AppColors.textSecondary),
          ),
          Text(AppHelpers.timeAgo(order.createdAt),
              style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  color: AppColors.textHint)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                order.deliveryType == DeliveryType.homeDelivery
                    ? Icons.delivery_dining_rounded
                    : Icons.store_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                order.deliveryType == DeliveryType.homeDelivery
                    ? 'Home Delivery'
                    : 'Self Pickup',
                style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    color: AppColors.textSecondary),
              ),
            ],
          ),
          if (nextLabel != null) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _advanceStatus(ref, context),
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: Text(nextLabel),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 44)),
            ),
          ] else if (order.status == OrderStatus.delivered) ...[
            const SizedBox(height: 8),
            const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.success, size: 16),
                SizedBox(width: 6),
                Text('Completed',
                    style: TextStyle(
                        fontFamily: 'Outfit',
                        color: AppColors.success,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

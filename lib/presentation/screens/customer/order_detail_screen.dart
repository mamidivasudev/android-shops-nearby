import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../domain/entities/order_entity.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/common_widgets.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));
    final placeState = ref.watch(placeOrderProvider);

    return Scaffold(
      appBar: const GradientAppBar(title: 'Order Details'),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(orderDetailProvider(orderId)),
        child: orderAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) =>
              AppErrorWidget(message: e.toString()),
          data: (order) => SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order ID & Status
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.shopName,
                            style: const TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          StatusChip(
                            label: order.status.label,
                            color: Colors.white,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Order #${order.id.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppHelpers.formatDate(order.createdAt),
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                // Order Status Timeline
                OrderStatusTimeline(currentStatus: order.status),

                const SizedBox(height: 20),
                // Items
                Text('Order Items',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        )),
                const SizedBox(height: 12),
                ...order.items.map((item) => _ItemRow(item: item)),

                const SizedBox(height: 16),
                // Availability response (if shop reviewed)
                if (order.status != OrderStatus.requestSent &&
                    order.status != OrderStatus.shopReviewing) ...[
                  _AvailabilityCard(order: order),
                  const SizedBox(height: 16),
                ],

                // Customer action (accept/reject)
                if (order.status == OrderStatus.shopReviewing) ...[
                  _CustomerActionCard(
                    order: order,
                    onAccept: () async {
                      final ds = ref.read(orderRemoteDatasourceProvider);
                      await ds.confirmAvailability(order.id, true);
                      ref.invalidate(orderDetailProvider(orderId));
                    },
                    onReject: () async {
                      final ds = ref.read(orderRemoteDatasourceProvider);
                      await ds.confirmAvailability(order.id, false);
                      ref.invalidate(orderDetailProvider(orderId));
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Delivery info
                if (order.deliveryType == DeliveryType.homeDelivery) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.delivery_dining_rounded,
                            color: AppColors.secondary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Home Delivery',
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.w700,
                                  )),
                              if (order.deliveryAddress != null)
                                Text(order.deliveryAddress!,
                                    style: const TextStyle(
                                      fontFamily: 'Outfit',
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Total
                if (order.totalAmount != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        _totalRow('Subtotal',
                            AppHelpers.formatCurrency(order.totalAmount!)),
                        if (order.deliveryCharge != null && order.deliveryCharge! > 0)
                          _totalRow('Delivery',
                              AppHelpers.formatCurrency(order.deliveryCharge!)),
                        const Divider(),
                        _totalRow('Grand Total',
                            AppHelpers.formatCurrency(order.grandTotal),
                            isBold: true),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
                fontSize: isBold ? 16 : 14,
              )),
          Text(value,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
                fontSize: isBold ? 16 : 14,
                color: isBold ? AppColors.primary : null,
              )),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final OrderItemEntity item;
  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName,
                    style: const TextStyle(
                        fontFamily: 'Outfit', fontWeight: FontWeight.w600)),
                Text(
                    'Qty: ${item.requestedQuantity} · ${AppHelpers.formatCurrency(item.requestedPrice)}',
                    style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (item.isAvailable != null)
            StatusChip(
              label: item.isAvailable! ? 'Available' : 'Unavailable',
              color: item.isAvailable! ? AppColors.success : AppColors.error,
            ),
        ],
      ),
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  final OrderEntity order;
  const _AvailabilityCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final available = order.items.where((i) => i.isAvailable == true).toList();
    final unavailable = order.items.where((i) => i.isAvailable == false).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Shop Availability Response',
              style: TextStyle(
                fontFamily: 'Outfit',
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(height: 8),
          Text('✅ ${available.length} items available',
              style: const TextStyle(
                  fontFamily: 'Outfit', color: AppColors.success, fontSize: 13)),
          if (unavailable.isNotEmpty)
            Text('❌ ${unavailable.length} items unavailable',
                style: const TextStyle(
                    fontFamily: 'Outfit', color: AppColors.error, fontSize: 13)),
        ],
      ),
    );
  }
}

class _CustomerActionCard extends StatelessWidget {
  final OrderEntity order;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _CustomerActionCard({
    required this.order,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Shop has reviewed your order',
              style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Do you want to proceed?',
              style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 13,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success),
                  child: const Text('Accept'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                  child: const Text('Reject'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Order Status Timeline Widget
// ---------------------------------------------------------------------------

class OrderStatusTimeline extends StatelessWidget {
  final OrderStatus currentStatus;

  const OrderStatusTimeline({super.key, required this.currentStatus});

  static const _steps = [
    (OrderStatus.requestSent, Icons.send_rounded, 'Request Sent'),
    (OrderStatus.shopReviewing, Icons.store_rounded, 'Shop Reviewing'),
    (OrderStatus.accepted, Icons.check_circle_rounded, 'Accepted'),
    (OrderStatus.packing, Icons.inventory_2_rounded, 'Packing'),
    (OrderStatus.ready, Icons.done_all_rounded, 'Ready'),
    (OrderStatus.outForDelivery, Icons.delivery_dining_rounded, 'Out for Delivery'),
    (OrderStatus.delivered, Icons.home_rounded, 'Delivered'),
  ];

  @override
  Widget build(BuildContext context) {
    if (currentStatus == OrderStatus.cancelled) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel_rounded, color: AppColors.error),
            SizedBox(width: 8),
            Text('Order Cancelled',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                )),
          ],
        ),
      );
    }

    final currentIdx = _steps.indexWhere((s) => s.$1 == currentStatus);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: _steps.asMap().entries.map((entry) {
          final i = entry.key;
          final (status, icon, label) = entry.value;
          final done = i <= currentIdx;
          final current = i == currentIdx;

          return Row(
            children: [
              Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done
                          ? AppColors.primary
                          : AppColors.primary.withOpacity(0.1),
                      boxShadow: current
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.4),
                                blurRadius: 10,
                                spreadRadius: 2,
                              )
                            ]
                          : [],
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: done ? Colors.white : AppColors.textHint,
                    ),
                  ),
                  if (i < _steps.length - 1)
                    Container(
                      width: 2,
                      height: 24,
                      color: done && i < currentIdx
                          ? AppColors.primary
                          : AppColors.textHint.withOpacity(0.2),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                      bottom: i < _steps.length - 1 ? 24 : 0),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight:
                          current ? FontWeight.w700 : FontWeight.w400,
                      color: done
                          ? null
                          : AppColors.textHint,
                      fontSize: current ? 15 : 14,
                    ),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

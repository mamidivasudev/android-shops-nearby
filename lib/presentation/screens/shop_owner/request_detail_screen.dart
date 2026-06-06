import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../domain/entities/order_entity.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/common_widgets.dart';

class RequestDetailScreen extends ConsumerStatefulWidget {
  final String orderId;
  const RequestDetailScreen({super.key, required this.orderId});

  @override
  ConsumerState<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends ConsumerState<RequestDetailScreen> {
  // Map<orderItemId, {isAvailable, confirmedQty, confirmedPrice}>
  final Map<String, Map<String, dynamic>> _availability = {};
  bool _isSending = false;

  void _initAvailability(List<OrderItemEntity> items) {
    for (final item in items) {
      if (!_availability.containsKey(item.id)) {
        _availability[item.id] = {
          'is_available': true,
          'confirmed_qty': item.requestedQuantity,
          'confirmed_price': item.requestedPrice,
        };
      }
    }
  }

  Future<void> _sendConfirmation() async {
    setState(() => _isSending = true);
    try {
      final ds = ref.read(orderRemoteDatasourceProvider);
      final items = _availability.entries.map((e) => {
            'order_item_id': e.key,
            'is_available': e.value['is_available'],
            'confirmed_quantity': e.value['confirmed_qty'],
            'confirmed_price': e.value['confirmed_price'],
          }).toList();

      await ds.updateItemAvailability(widget.orderId, items);
      await ds.sendAvailabilityConfirmation(widget.orderId);

      ref.invalidate(orderDetailProvider(widget.orderId));
      ref.invalidate(ownerOrdersProvider(null));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Confirmation sent to customer!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderDetailProvider(widget.orderId));

    return Scaffold(
      appBar: const GradientAppBar(title: 'Review Request'),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorWidget(message: e.toString()),
        data: (order) {
          _initAvailability(order.items);
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order header
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.receipt_rounded, color: AppColors.primary),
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
                                  Text(AppHelpers.formatDate(order.createdAt),
                                      style: const TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 12,
                                          color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            if (order.customerNote != null)
                              Tooltip(
                                message: order.customerNote!,
                                child: const Icon(Icons.note_alt_outlined,
                                    color: AppColors.warning),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Mark Availability',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      const Text(
                        'Toggle each product, adjust quantity/price if needed',
                        style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 13,
                            color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 12),
                      ...order.items.map((item) => _ItemAvailabilityCard(
                            item: item,
                            data: _availability[item.id]!,
                            onChanged: (data) {
                              setState(() => _availability[item.id] = data);
                            },
                          )),
                    ],
                  ),
                ),
              ),
              // Bottom send button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, -4))
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Available items:',
                            style: TextStyle(fontFamily: 'Outfit')),
                        Text(
                          '${_availability.values.where((v) => v['is_available'] == true).length} / ${order.items.length}',
                          style: const TextStyle(
                              fontFamily: 'Outfit',
                              fontWeight: FontWeight.w700,
                              color: AppColors.success),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LoadingButton(
                      label: 'Send Availability to Customer',
                      isLoading: _isSending,
                      onPressed: _sendConfirmation,
                      icon: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ItemAvailabilityCard extends StatefulWidget {
  final OrderItemEntity item;
  final Map<String, dynamic> data;
  final ValueChanged<Map<String, dynamic>> onChanged;

  const _ItemAvailabilityCard({
    required this.item,
    required this.data,
    required this.onChanged,
  });

  @override
  State<_ItemAvailabilityCard> createState() => _ItemAvailabilityCardState();
}

class _ItemAvailabilityCardState extends State<_ItemAvailabilityCard> {
  late TextEditingController _qtyCtrl;
  late TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _qtyCtrl = TextEditingController(
        text: widget.data['confirmed_qty'].toString());
    _priceCtrl = TextEditingController(
        text: widget.data['confirmed_price'].toString());
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAvailable = widget.data['is_available'] as bool;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isAvailable
            ? AppColors.success.withOpacity(0.06)
            : AppColors.error.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isAvailable
              ? AppColors.success.withOpacity(0.3)
              : AppColors.error.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.item.productName,
                        style: const TextStyle(
                            fontFamily: 'Outfit', fontWeight: FontWeight.w700)),
                    Text(
                      'Requested: ${widget.item.requestedQuantity} × ${AppHelpers.formatCurrency(widget.item.requestedPrice)}',
                      style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isAvailable,
                activeColor: AppColors.success,
                onChanged: (v) {
                  final updated = {...widget.data, 'is_available': v};
                  widget.onChanged(updated);
                },
              ),
            ],
          ),
          if (isAvailable) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Confirm Qty',
                      isDense: true,
                    ),
                    onChanged: (v) {
                      final updated = {
                        ...widget.data,
                        'confirmed_qty': int.tryParse(v) ?? widget.item.requestedQuantity,
                      };
                      widget.onChanged(updated);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Confirm Price (₹)',
                      isDense: true,
                    ),
                    onChanged: (v) {
                      final updated = {
                        ...widget.data,
                        'confirmed_price': double.tryParse(v) ?? widget.item.requestedPrice,
                      };
                      widget.onChanged(updated);
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

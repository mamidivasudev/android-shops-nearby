import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/order_entity.dart';
import '../../data/datasources/remote/order_remote_datasource.dart';
import '../../core/constants/app_constants.dart';

// ---------------------------------------------------------------------------
// Datasource
// ---------------------------------------------------------------------------

final orderRemoteDatasourceProvider = Provider<OrderRemoteDatasource>((ref) {
  return OrderRemoteDatasourceImpl();
});

// ---------------------------------------------------------------------------
// Cart
// ---------------------------------------------------------------------------

class CartState {
  final List<CartItemEntity> items;
  final String? shopId;
  final String? shopName;

  const CartState({this.items = const [], this.shopId, this.shopName});

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.totalPrice);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  CartState copyWith({
    List<CartItemEntity>? items,
    String? shopId,
    String? shopName,
  }) => CartState(
        items: items ?? this.items,
        shopId: shopId ?? this.shopId,
        shopName: shopName ?? this.shopName,
      );
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(const CartState());

  void addItem(CartItemEntity item) {
    // Only allow items from same shop
    if (state.shopId != null && state.shopId != item.shopId) {
      // Clear cart and start fresh
      state = CartState(
        items: [item],
        shopId: item.shopId,
      );
      return;
    }

    final existing = state.items.indexWhere((e) => e.productId == item.productId);
    if (existing >= 0) {
      final updated = List<CartItemEntity>.from(state.items);
      updated[existing] = updated[existing].copyWith(
        quantity: updated[existing].quantity + item.quantity,
      );
      state = state.copyWith(items: updated, shopId: item.shopId);
    } else {
      state = state.copyWith(
        items: [...state.items, item],
        shopId: item.shopId,
      );
    }
  }

  void removeItem(String productId) {
    final updated = state.items.where((e) => e.productId != productId).toList();
    state = state.copyWith(items: updated);
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    final updated = state.items
        .map((e) => e.productId == productId ? e.copyWith(quantity: quantity) : e)
        .toList();
    state = state.copyWith(items: updated);
  }

  void clearCart() {
    state = const CartState();
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});

// ---------------------------------------------------------------------------
// Customer Orders
// ---------------------------------------------------------------------------

final customerOrdersProvider = FutureProvider<List<OrderEntity>>((ref) async {
  final ds = ref.read(orderRemoteDatasourceProvider);
  final models = await ds.getCustomerOrders(0, 50);
  return models.map((m) => m.toEntity()).toList();
});

final orderDetailProvider = FutureProvider.family<OrderEntity, String>((ref, orderId) async {
  final ds = ref.read(orderRemoteDatasourceProvider);
  final model = await ds.getOrderById(orderId);
  return model.toEntity();
});

// ---------------------------------------------------------------------------
// Owner Orders
// ---------------------------------------------------------------------------

final ownerOrdersProvider =
    FutureProvider.family<List<OrderEntity>, String?>((ref, status) async {
  final ds = ref.read(orderRemoteDatasourceProvider);
  final models = await ds.getOwnerOrders(status: status);
  return models.map((m) => m.toEntity()).toList();
});

// ---------------------------------------------------------------------------
// Admin Orders
// ---------------------------------------------------------------------------

final adminOrdersProvider = FutureProvider<List<OrderEntity>>((ref) async {
  final ds = ref.read(orderRemoteDatasourceProvider);
  final models = await ds.getAllOrders();
  return models.map((m) => m.toEntity()).toList();
});

// ---------------------------------------------------------------------------
// Place Order Notifier
// ---------------------------------------------------------------------------

class PlaceOrderState {
  final bool isLoading;
  final OrderEntity? order;
  final String? error;
  const PlaceOrderState({this.isLoading = false, this.order, this.error});
}

class PlaceOrderNotifier extends StateNotifier<PlaceOrderState> {
  final OrderRemoteDatasource _ds;

  PlaceOrderNotifier(this._ds) : super(const PlaceOrderState());

  Future<void> placeOrder({
    required String shopId,
    required List<CartItemEntity> cartItems,
    String? note,
    String? ocrImageUrl,
  }) async {
    state = const PlaceOrderState(isLoading: true);
    try {
      final items = cartItems
          .map((e) => {'product_id': e.productId, 'quantity': e.quantity})
          .toList();
      final model = await _ds.placeOrder({
        'shop_id': shopId,
        'items': items,
        if (note != null) 'customer_note': note,
        if (ocrImageUrl != null) 'ocr_image_url': ocrImageUrl,
      });
      state = PlaceOrderState(order: model.toEntity());
    } catch (e) {
      state = PlaceOrderState(error: e.toString());
    }
  }

  void reset() => state = const PlaceOrderState();
}

final placeOrderProvider =
    StateNotifierProvider<PlaceOrderNotifier, PlaceOrderState>((ref) {
  return PlaceOrderNotifier(ref.read(orderRemoteDatasourceProvider));
});

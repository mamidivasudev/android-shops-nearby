import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';

class CartItemEntity extends Equatable {
  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final String? imageUrl;
  final String shopId;

  const CartItemEntity({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    this.imageUrl,
    required this.shopId,
  });

  CartItemEntity copyWith({int? quantity}) => CartItemEntity(
    productId: productId,
    productName: productName,
    price: price,
    quantity: quantity ?? this.quantity,
    imageUrl: imageUrl,
    shopId: shopId,
  );

  double get totalPrice => price * quantity;

  @override
  List<Object?> get props => [productId, quantity];
}

class OrderItemEntity extends Equatable {
  final String id;
  final String productId;
  final String productName;
  final double requestedPrice;
  final double? confirmedPrice;
  final int requestedQuantity;
  final int? confirmedQuantity;
  final bool? isAvailable;
  final String? imageUrl;

  const OrderItemEntity({
    required this.id,
    required this.productId,
    required this.productName,
    required this.requestedPrice,
    this.confirmedPrice,
    required this.requestedQuantity,
    this.confirmedQuantity,
    this.isAvailable,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, productId];
}

class OrderEntity extends Equatable {
  final String id;
  final String customerId;
  final String shopId;
  final String shopName;
  final List<OrderItemEntity> items;
  final OrderStatus status;
  final DeliveryType deliveryType;
  final String? deliveryAddress;
  final double? totalAmount;
  final double? deliveryCharge;
  final String? customerNote;
  final String? ocrImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderEntity({
    required this.id,
    required this.customerId,
    required this.shopId,
    required this.shopName,
    required this.items,
    required this.status,
    required this.deliveryType,
    this.deliveryAddress,
    this.totalAmount,
    this.deliveryCharge,
    this.customerNote,
    this.ocrImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  double get grandTotal =>
      (totalAmount ?? 0.0) + (deliveryCharge ?? 0.0);

  @override
  List<Object?> get props => [id, status];
}

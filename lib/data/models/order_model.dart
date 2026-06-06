import 'package:json_annotation/json_annotation.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/order_entity.dart';

class OrderItemModel {
  final String id;
  @JsonKey(name: 'product_id')
  final String productId;
  @JsonKey(name: 'product_name')
  final String productName;
  @JsonKey(name: 'requested_price')
  final double requestedPrice;
  @JsonKey(name: 'confirmed_price')
  final double? confirmedPrice;
  @JsonKey(name: 'requested_quantity')
  final int requestedQuantity;
  @JsonKey(name: 'confirmed_quantity')
  final int? confirmedQuantity;
  @JsonKey(name: 'is_available')
  final bool? isAvailable;
  @JsonKey(name: 'image_url')
  final String? imageUrl;

  const OrderItemModel({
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

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
        id: json['id'] as String? ?? '',
        productId: json['product_id'] as String? ?? '',
        productName: json['product_name'] as String? ?? '',
        requestedPrice: (json['requested_price'] as num?)?.toDouble() ?? 0.0,
        confirmedPrice: (json['confirmed_price'] as num?)?.toDouble(),
        requestedQuantity: json['requested_quantity'] as int? ?? 1,
        confirmedQuantity: json['confirmed_quantity'] as int?,
        isAvailable: json['is_available'] as bool?,
        imageUrl: json['image_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'product_name': productName,
        'requested_price': requestedPrice,
        'confirmed_price': confirmedPrice,
        'requested_quantity': requestedQuantity,
        'confirmed_quantity': confirmedQuantity,
        'is_available': isAvailable,
        'image_url': imageUrl,
      };

  OrderItemEntity toEntity() => OrderItemEntity(
        id: id,
        productId: productId,
        productName: productName,
        requestedPrice: requestedPrice,
        confirmedPrice: confirmedPrice,
        requestedQuantity: requestedQuantity,
        confirmedQuantity: confirmedQuantity,
        isAvailable: isAvailable,
        imageUrl: imageUrl,
      );
}

class OrderModel {
  final String id;
  @JsonKey(name: 'customer_id')
  final String customerId;
  @JsonKey(name: 'shop_id')
  final String shopId;
  @JsonKey(name: 'shop_name')
  final String shopName;
  final List<OrderItemModel> items;
  final String status;
  @JsonKey(name: 'delivery_type')
  final String deliveryType;
  @JsonKey(name: 'delivery_address')
  final String? deliveryAddress;
  @JsonKey(name: 'total_amount')
  final double? totalAmount;
  @JsonKey(name: 'delivery_charge')
  final double? deliveryCharge;
  @JsonKey(name: 'customer_note')
  final String? customerNote;
  @JsonKey(name: 'ocr_image_url')
  final String? ocrImageUrl;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'updated_at')
  final String updatedAt;

  const OrderModel({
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

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as String? ?? '',
        customerId: json['customer_id'] as String? ?? '',
        shopId: json['shop_id'] as String? ?? '',
        shopName: json['shop_name'] as String? ?? '',
        items: (json['items'] as List<dynamic>?)
                ?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        status: json['status'] as String? ?? 'REQUEST_SENT',
        deliveryType: json['delivery_type'] as String? ?? 'SELF_PICKUP',
        deliveryAddress: json['delivery_address'] as String?,
        totalAmount: (json['total_amount'] as num?)?.toDouble(),
        deliveryCharge: (json['delivery_charge'] as num?)?.toDouble(),
        customerNote: json['customer_note'] as String?,
        ocrImageUrl: json['ocr_image_url'] as String?,
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer_id': customerId,
        'shop_id': shopId,
        'shop_name': shopName,
        'items': items.map((e) => e.toJson()).toList(),
        'status': status,
        'delivery_type': deliveryType,
        'delivery_address': deliveryAddress,
        'total_amount': totalAmount,
        'delivery_charge': deliveryCharge,
        'customer_note': customerNote,
        'ocr_image_url': ocrImageUrl,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  OrderEntity toEntity() => OrderEntity(
        id: id,
        customerId: customerId,
        shopId: shopId,
        shopName: shopName,
        items: items.map((e) => e.toEntity()).toList(),
        status: OrderStatusExtension.fromString(status),
        deliveryType: deliveryType == 'HOME_DELIVERY'
            ? DeliveryType.homeDelivery
            : DeliveryType.selfPickup,
        deliveryAddress: deliveryAddress,
        totalAmount: totalAmount,
        deliveryCharge: deliveryCharge,
        customerNote: customerNote,
        ocrImageUrl: ocrImageUrl,
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
        updatedAt: DateTime.tryParse(updatedAt) ?? DateTime.now(),
      );
}

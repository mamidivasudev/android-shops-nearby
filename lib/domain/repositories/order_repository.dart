import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/constants/app_constants.dart';
import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<Either<Failure, OrderEntity>> placeOrder({
    required String shopId,
    required List<Map<String, dynamic>> items, // [{productId, quantity}]
    String? customerNote,
    String? ocrImageUrl,
  });

  Future<Either<Failure, List<OrderEntity>>> getCustomerOrders({
    int page = 0,
    int size = 20,
  });

  Future<Either<Failure, OrderEntity>> getOrderById(String orderId);

  Future<Either<Failure, OrderEntity>> confirmAvailability({
    required String orderId,
    required bool accept, // accept or reject shop's availability response
  });

  Future<Either<Failure, OrderEntity>> setDeliveryType({
    required String orderId,
    required DeliveryType deliveryType,
    String? deliveryAddress,
  });

  /// Owner operations
  Future<Either<Failure, List<OrderEntity>>> getOwnerOrders({
    OrderStatus? status,
    int page = 0,
    int size = 20,
  });

  Future<Either<Failure, OrderEntity>> updateItemAvailability({
    required String orderId,
    required List<Map<String, dynamic>> items, // [{orderItemId, isAvailable, confirmedQty, confirmedPrice}]
  });

  Future<Either<Failure, OrderEntity>> sendAvailabilityConfirmation(String orderId);

  Future<Either<Failure, OrderEntity>> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
  });

  /// Admin operations
  Future<Either<Failure, List<OrderEntity>>> getAllOrders({
    OrderStatus? status,
    String? shopId,
    String? customerId,
    int page = 0,
    int size = 20,
  });
}

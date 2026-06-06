import 'package:dartz/dartz.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/order_entity.dart';
import '../../../domain/repositories/order_repository.dart';
import '../../datasources/remote/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDatasource _remote;

  OrderRepositoryImpl({required OrderRemoteDatasource remote}) : _remote = remote;

  @override
  Future<Either<Failure, OrderEntity>> placeOrder({
    required String shopId,
    required List<Map<String, dynamic>> items,
    String? customerNote,
    String? ocrImageUrl,
  }) async {
    try {
      final result = await _remote.placeOrder({
        'shopId': shopId,
        'items': items,
        if (customerNote != null) 'customerNote': customerNote,
        if (ocrImageUrl != null) 'ocrImageUrl': ocrImageUrl,
      });
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OrderEntity>>> getCustomerOrders({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final result = await _remote.getCustomerOrders(page, size);
      return Right(result.map((e) => e.toEntity()).toList());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> getOrderById(String orderId) async {
    try {
      final result = await _remote.getOrderById(orderId);
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> confirmAvailability({
    required String orderId,
    required bool accept,
  }) async {
    try {
      final result = await _remote.confirmAvailability(orderId, accept);
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> setDeliveryType({
    required String orderId,
    required DeliveryType deliveryType,
    String? deliveryAddress,
  }) async {
    try {
      final result = await _remote.setDeliveryType(orderId, {
        'deliveryType': deliveryType.name,
        if (deliveryAddress != null) 'deliveryAddress': deliveryAddress,
      });
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OrderEntity>>> getOwnerOrders({
    OrderStatus? status,
    int page = 0,
    int size = 20,
  }) async {
    try {
      final result = await _remote.getOwnerOrders(
        status: status?.name,
        page: page,
        size: size,
      );
      return Right(result.map((e) => e.toEntity()).toList());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> updateItemAvailability({
    required String orderId,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final result = await _remote.updateItemAvailability(orderId, items);
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> sendAvailabilityConfirmation(String orderId) async {
    try {
      final result = await _remote.sendAvailabilityConfirmation(orderId);
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    try {
      final result = await _remote.updateOrderStatus(orderId, status.name);
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OrderEntity>>> getAllOrders({
    OrderStatus? status,
    String? shopId,
    String? customerId,
    int page = 0,
    int size = 20,
  }) async {
    try {
      final result = await _remote.getAllOrders(
        status: status?.name,
        shopId: shopId,
        customerId: customerId,
        page: page,
        size: size,
      );
      return Right(result.map((e) => e.toEntity()).toList());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

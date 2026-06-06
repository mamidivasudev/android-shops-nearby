import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/order_model.dart';

abstract class OrderRemoteDatasource {
  Future<OrderModel> placeOrder(Map<String, dynamic> data);
  Future<List<OrderModel>> getCustomerOrders(int page, int size);
  Future<OrderModel> getOrderById(String orderId);
  Future<OrderModel> confirmAvailability(String orderId, bool accept);
  Future<OrderModel> setDeliveryType(String orderId, Map<String, dynamic> data);
  Future<List<OrderModel>> getOwnerOrders({String? status, int page = 0, int size = 20});
  Future<OrderModel> updateItemAvailability(String orderId, List<Map<String, dynamic>> items);
  Future<OrderModel> sendAvailabilityConfirmation(String orderId);
  Future<OrderModel> updateOrderStatus(String orderId, String status);
  Future<List<OrderModel>> getAllOrders({String? status, String? shopId, String? customerId, int page = 0, int size = 20});
}

class OrderRemoteDatasourceImpl implements OrderRemoteDatasource {
  final Dio _dio = DioClient.instance;

  @override
  Future<OrderModel> placeOrder(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/orders', data: data);
      return OrderModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<List<OrderModel>> getCustomerOrders(int page, int size) async {
    try {
      final res = await _dio.get('/orders', queryParameters: {'page': page, 'size': size});
      return (res.data as List).map((e) => OrderModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<OrderModel> getOrderById(String orderId) async {
    try {
      final res = await _dio.get('/orders/$orderId');
      return OrderModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<OrderModel> confirmAvailability(String orderId, bool accept) async {
    try {
      final res = await _dio.put('/orders/$orderId/confirm', data: {'accept': accept});
      return OrderModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<OrderModel> setDeliveryType(String orderId, Map<String, dynamic> data) async {
    try {
      final res = await _dio.put('/orders/$orderId/delivery', data: data);
      return OrderModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<List<OrderModel>> getOwnerOrders({String? status, int page = 0, int size = 20}) async {
    try {
      final res = await _dio.get('/owner/orders', queryParameters: {
        if (status != null) 'status': status,
        'page': page,
        'size': size,
      });
      return (res.data as List).map((e) => OrderModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<OrderModel> updateItemAvailability(
      String orderId, List<Map<String, dynamic>> items) async {
    try {
      final res = await _dio.put('/owner/orders/$orderId/availability', data: {'items': items});
      return OrderModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<OrderModel> sendAvailabilityConfirmation(String orderId) async {
    try {
      final res = await _dio.post('/owner/orders/$orderId/confirm');
      return OrderModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<OrderModel> updateOrderStatus(String orderId, String status) async {
    try {
      final res = await _dio.put('/owner/orders/$orderId/status', data: {'status': status});
      return OrderModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<List<OrderModel>> getAllOrders(
      {String? status, String? shopId, String? customerId, int page = 0, int size = 20}) async {
    try {
      final res = await _dio.get('/admin/orders', queryParameters: {
        if (status != null) 'status': status,
        if (shopId != null) 'shopId': shopId,
        if (customerId != null) 'customerId': customerId,
        'page': page,
        'size': size,
      });
      return (res.data as List).map((e) => OrderModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }
}

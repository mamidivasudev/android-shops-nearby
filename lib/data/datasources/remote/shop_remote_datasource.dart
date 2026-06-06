import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/shop_model.dart';
import '../../models/product_model.dart';

abstract class ShopRemoteDatasource {
  Future<List<ShopModel>> getNearbyShops(double lat, double lng, double radiusKm);
  Future<ShopModel> getShopById(String shopId);
  Future<List<ProductModel>> getShopProducts(String shopId, {String? categoryId, String? search, int page = 0, int size = 20});
  Future<List<CategoryModel>> getShopCategories(String shopId);
  Future<ShopModel> registerShop(Map<String, dynamic> data);
  Future<ShopModel> updateShop(String shopId, Map<String, dynamic> data);
  Future<ProductModel> addProduct(String shopId, Map<String, dynamic> data);
  Future<ProductModel> updateProduct(String productId, Map<String, dynamic> data);
  Future<bool> deleteProduct(String productId);
  Future<List<ProductModel>> getOwnerProducts(String shopId);
  Future<ShopModel> getOwnerShop();
}

class ShopRemoteDatasourceImpl implements ShopRemoteDatasource {
  final Dio _dio = DioClient.instance;

  @override
  Future<List<ShopModel>> getNearbyShops(double lat, double lng, double radiusKm) async {
    try {
      final res = await _dio.get('/shops/nearby', queryParameters: {
        'lat': lat,
        'lng': lng,
        'radius': radiusKm,
      });
      return (res.data as List).map((e) => ShopModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<ShopModel> getShopById(String shopId) async {
    try {
      final res = await _dio.get('/shops/$shopId');
      return ShopModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<List<ProductModel>> getShopProducts(String shopId,
      {String? categoryId, String? search, int page = 0, int size = 20}) async {
    try {
      final res = await _dio.get('/shops/$shopId/products', queryParameters: {
        if (categoryId != null) 'categoryId': categoryId,
        if (search != null) 'search': search,
        'page': page,
        'size': size,
      });
      return (res.data as List).map((e) => ProductModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<List<CategoryModel>> getShopCategories(String shopId) async {
    try {
      final res = await _dio.get('/shops/$shopId/categories');
      return (res.data as List).map((e) => CategoryModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<ShopModel> registerShop(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/owner/shop', data: data);
      return ShopModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<ShopModel> updateShop(String shopId, Map<String, dynamic> data) async {
    try {
      final res = await _dio.put('/owner/shop/$shopId', data: data);
      return ShopModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<ProductModel> addProduct(String shopId, Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/owner/products', data: {...data, 'shop_id': shopId});
      return ProductModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<ProductModel> updateProduct(String productId, Map<String, dynamic> data) async {
    try {
      final res = await _dio.put('/owner/products/$productId', data: data);
      return ProductModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<bool> deleteProduct(String productId) async {
    try {
      await _dio.delete('/owner/products/$productId');
      return true;
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<List<ProductModel>> getOwnerProducts(String shopId) async {
    try {
      final res = await _dio.get('/owner/products', queryParameters: {'shopId': shopId});
      return (res.data as List).map((e) => ProductModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<ShopModel> getOwnerShop() async {
    try {
      final res = await _dio.get('/owner/shop');
      return ShopModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }
}

import 'package:dartz/dartz.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/product_entity.dart';
import '../../../domain/entities/shop_entity.dart';
import '../../../domain/repositories/shop_repository.dart';
import '../../datasources/remote/shop_remote_datasource.dart';

class ShopRepositoryImpl implements ShopRepository {
  final ShopRemoteDatasource _remote;

  ShopRepositoryImpl({required ShopRemoteDatasource remote}) : _remote = remote;

  @override
  Future<Either<Failure, List<ShopEntity>>> getNearbyShops({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    try {
      final result = await _remote.getNearbyShops(latitude, longitude, radiusKm);
      return Right(result.map((e) => e.toEntity()).toList());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ShopEntity>> getShopById(String shopId) async {
    try {
      final result = await _remote.getShopById(shopId);
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getShopProducts({
    required String shopId,
    String? categoryId,
    String? search,
    int page = 0,
    int size = 20,
  }) async {
    try {
      final result = await _remote.getShopProducts(shopId, categoryId: categoryId, search: search, page: page, size: size);
      return Right(result.map((e) => e.toEntity()).toList());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getShopCategories(String shopId) async {
    try {
      final result = await _remote.getShopCategories(shopId);
      return Right(result.map((e) => e.toEntity()).toList());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ShopEntity>> registerShop({
    required String name,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required String phone,
    required List<String> categoryIds,
    String? photoUrl,
  }) async {
    try {
      final result = await _remote.registerShop({
        'name': name,
        'description': description,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'phone': phone,
        'categoryIds': categoryIds,
        if (photoUrl != null) 'photoUrl': photoUrl,
      });
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ShopEntity>> updateShop({
    required String shopId,
    String? name,
    String? description,
    String? address,
    bool? isOpen,
    bool? homeDeliveryEnabled,
    double? deliveryCharge,
    String? photoUrl,
  }) async {
    try {
      final result = await _remote.updateShop(shopId, {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (address != null) 'address': address,
        if (isOpen != null) 'isOpen': isOpen,
        if (homeDeliveryEnabled != null) 'homeDeliveryEnabled': homeDeliveryEnabled,
        if (deliveryCharge != null) 'deliveryCharge': deliveryCharge,
        if (photoUrl != null) 'photoUrl': photoUrl,
      });
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> addProduct({
    required String shopId,
    required String name,
    required String description,
    required double price,
    required int stockQuantity,
    required String categoryId,
    String? imageUrl,
    String? unit,
  }) async {
    try {
      final result = await _remote.addProduct(shopId, {
        'name': name,
        'description': description,
        'price': price,
        'stockQuantity': stockQuantity,
        'categoryId': categoryId,
        if (imageUrl != null) 'imageUrl': imageUrl,
        if (unit != null) 'unit': unit,
      });
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    int? stockQuantity,
    bool? isAvailable,
    String? imageUrl,
  }) async {
    try {
      final result = await _remote.updateProduct(productId, {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (price != null) 'price': price,
        if (stockQuantity != null) 'stockQuantity': stockQuantity,
        if (isAvailable != null) 'isAvailable': isAvailable,
        if (imageUrl != null) 'imageUrl': imageUrl,
      });
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteProduct(String productId) async {
    try {
      final result = await _remote.deleteProduct(productId);
      return Right(result);
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getOwnerProducts(String shopId) async {
    try {
      final result = await _remote.getOwnerProducts(shopId);
      return Right(result.map((e) => e.toEntity()).toList());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ShopEntity>> getOwnerShop() async {
    try {
      final result = await _remote.getOwnerShop();
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

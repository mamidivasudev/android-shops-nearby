import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/shop_entity.dart';
import '../entities/product_entity.dart';

abstract class ShopRepository {
  Future<Either<Failure, List<ShopEntity>>> getNearbyShops({
    required double latitude,
    required double longitude,
    required double radiusKm,
  });

  Future<Either<Failure, ShopEntity>> getShopById(String shopId);

  Future<Either<Failure, List<ProductEntity>>> getShopProducts({
    required String shopId,
    String? categoryId,
    String? search,
    int page = 0,
    int size = 20,
  });

  Future<Either<Failure, List<CategoryEntity>>> getShopCategories(String shopId);

  /// Shop Owner operations
  Future<Either<Failure, ShopEntity>> registerShop({
    required String name,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required String phone,
    required List<String> categoryIds,
    String? photoUrl,
  });

  Future<Either<Failure, ShopEntity>> updateShop({
    required String shopId,
    String? name,
    String? description,
    String? address,
    bool? isOpen,
    bool? homeDeliveryEnabled,
    double? deliveryCharge,
    String? photoUrl,
  });

  Future<Either<Failure, ProductEntity>> addProduct({
    required String shopId,
    required String name,
    required String description,
    required double price,
    required int stockQuantity,
    required String categoryId,
    String? imageUrl,
    String? unit,
  });

  Future<Either<Failure, ProductEntity>> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    int? stockQuantity,
    bool? isAvailable,
    String? imageUrl,
  });

  Future<Either<Failure, bool>> deleteProduct(String productId);

  Future<Either<Failure, List<ProductEntity>>> getOwnerProducts(String shopId);

  Future<Either<Failure, ShopEntity>> getOwnerShop();
}

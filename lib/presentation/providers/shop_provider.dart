import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/location_service.dart';
import '../../data/datasources/remote/shop_remote_datasource.dart';
import '../../domain/entities/shop_entity.dart';
import '../../domain/entities/product_entity.dart';

// ---------------------------------------------------------------------------
// Location
// ---------------------------------------------------------------------------

final locationServiceProvider = Provider<LocationService>((ref) => LocationService());

final locationProvider = FutureProvider<Position>((ref) async {
  return ref.read(locationServiceProvider).getCurrentPosition();
});

// ---------------------------------------------------------------------------
// Shop datasource
// ---------------------------------------------------------------------------

final shopRemoteDatasourceProvider = Provider<ShopRemoteDatasource>((ref) {
  return ShopRemoteDatasourceImpl();
});

// ---------------------------------------------------------------------------
// Nearby shops
// ---------------------------------------------------------------------------

class NearbyShopsParams {
  final double lat;
  final double lng;
  final double radiusKm;
  const NearbyShopsParams(this.lat, this.lng, this.radiusKm);
}

final nearbyShopsProvider =
    FutureProvider.family<List<ShopEntity>, NearbyShopsParams>((ref, params) async {
  final ds = ref.read(shopRemoteDatasourceProvider);
  final models = await ds.getNearbyShops(params.lat, params.lng, params.radiusKm);
  return models.map((m) => m.toEntity()).toList();
});

// ---------------------------------------------------------------------------
// Shop detail
// ---------------------------------------------------------------------------

final shopDetailProvider = FutureProvider.family<ShopEntity, String>((ref, shopId) async {
  final ds = ref.read(shopRemoteDatasourceProvider);
  final model = await ds.getShopById(shopId);
  return model.toEntity();
});

// ---------------------------------------------------------------------------
// Shop categories
// ---------------------------------------------------------------------------

final shopCategoriesProvider =
    FutureProvider.family<List<CategoryEntity>, String>((ref, shopId) async {
  final ds = ref.read(shopRemoteDatasourceProvider);
  final models = await ds.getShopCategories(shopId);
  return models.map((m) => m.toEntity()).toList();
});

// ---------------------------------------------------------------------------
// Shop products
// ---------------------------------------------------------------------------

class ShopProductsParams {
  final String shopId;
  final String? categoryId;
  final String? search;
  const ShopProductsParams(this.shopId, {this.categoryId, this.search});

  @override
  bool operator ==(Object other) =>
      other is ShopProductsParams &&
      other.shopId == shopId &&
      other.categoryId == categoryId &&
      other.search == search;

  @override
  int get hashCode => Object.hash(shopId, categoryId, search);
}

final shopProductsProvider =
    FutureProvider.family<List<ProductEntity>, ShopProductsParams>((ref, params) async {
  final ds = ref.read(shopRemoteDatasourceProvider);
  final models = await ds.getShopProducts(
    params.shopId,
    categoryId: params.categoryId,
    search: params.search,
  );
  return models.map((m) => m.toEntity()).toList();
});

// ---------------------------------------------------------------------------
// Owner shop & products
// ---------------------------------------------------------------------------

final ownerShopProvider = FutureProvider<ShopEntity>((ref) async {
  final ds = ref.read(shopRemoteDatasourceProvider);
  final model = await ds.getOwnerShop();
  return model.toEntity();
});

final ownerProductsProvider = FutureProvider.family<List<ProductEntity>, String>(
  (ref, shopId) async {
    final ds = ref.read(shopRemoteDatasourceProvider);
    final models = await ds.getOwnerProducts(shopId);
    return models.map((m) => m.toEntity()).toList();
  },
);

// ---------------------------------------------------------------------------
// Radius filter state
// ---------------------------------------------------------------------------

final selectedRadiusProvider = StateProvider<double>((ref) => 5.0);

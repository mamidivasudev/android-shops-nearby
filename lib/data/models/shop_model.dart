import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/shop_entity.dart';
class ShopModel {
  final String id;
  @JsonKey(name: 'owner_id')
  final String ownerId;
  final String name;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  @JsonKey(name: 'photo_url')
  final String? photoUrl;
  final double rating;
  @JsonKey(name: 'review_count')
  final int reviewCount;
  @JsonKey(name: 'is_open')
  final bool isOpen;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'home_delivery_enabled')
  final bool homeDeliveryEnabled;
  @JsonKey(name: 'delivery_charge')
  final double deliveryCharge;
  @JsonKey(name: 'distance_km')
  final double? distanceKm;
  @JsonKey(name: 'category_ids')
  final List<String> categoryIds;
  final String phone;
  @JsonKey(name: 'open_time')
  final String? openTime;
  @JsonKey(name: 'close_time')
  final String? closeTime;

  const ShopModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.photoUrl,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isOpen = true,
    this.isActive = true,
    this.homeDeliveryEnabled = false,
    this.deliveryCharge = 0.0,
    this.distanceKm,
    this.categoryIds = const [],
    required this.phone,
    this.openTime,
    this.closeTime,
  });

  factory ShopModel.fromJson(Map<String, dynamic> json) => ShopModel(
        id: json['id'] as String? ?? '',
        ownerId: json['owner_id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        address: json['address'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
        photoUrl: json['photo_url'] as String?,
        rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
        reviewCount: json['review_count'] as int? ?? 0,
        isOpen: json['is_open'] as bool? ?? true,
        isActive: json['is_active'] as bool? ?? true,
        homeDeliveryEnabled: json['home_delivery_enabled'] as bool? ?? false,
        deliveryCharge: (json['delivery_charge'] as num?)?.toDouble() ?? 0.0,
        distanceKm: (json['distance_km'] as num?)?.toDouble(),
        categoryIds: (json['category_ids'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
        phone: json['phone'] as String? ?? '',
        openTime: json['open_time'] as String?,
        closeTime: json['close_time'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'owner_id': ownerId,
        'name': name,
        'description': description,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'photo_url': photoUrl,
        'rating': rating,
        'review_count': reviewCount,
        'is_open': isOpen,
        'is_active': isActive,
        'home_delivery_enabled': homeDeliveryEnabled,
        'delivery_charge': deliveryCharge,
        'distance_km': distanceKm,
        'category_ids': categoryIds,
        'phone': phone,
        'open_time': openTime,
        'close_time': closeTime,
      };

  ShopEntity toEntity() => ShopEntity(
        id: id,
        ownerId: ownerId,
        name: name,
        description: description,
        address: address,
        latitude: latitude,
        longitude: longitude,
        photoUrl: photoUrl,
        rating: rating,
        reviewCount: reviewCount,
        isOpen: isOpen,
        isActive: isActive,
        homeDeliveryEnabled: homeDeliveryEnabled,
        deliveryCharge: deliveryCharge,
        distanceKm: distanceKm,
        categoryIds: categoryIds,
        phone: phone,
        openTime: openTime,
        closeTime: closeTime,
      );
}

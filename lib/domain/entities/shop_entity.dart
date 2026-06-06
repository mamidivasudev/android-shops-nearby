import 'package:equatable/equatable.dart';

class ShopEntity extends Equatable {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final String? photoUrl;
  final double rating;
  final int reviewCount;
  final bool isOpen;
  final bool isActive;
  final bool homeDeliveryEnabled;
  final double deliveryCharge;
  final double? distanceKm;
  final List<String> categoryIds;
  final String phone;
  final String? openTime;
  final String? closeTime;

  const ShopEntity({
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

  @override
  List<Object?> get props => [id, ownerId, name, latitude, longitude];
}

import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final String? iconUrl;
  final int productCount;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.iconUrl,
    this.productCount = 0,
  });

  @override
  List<Object?> get props => [id, name];
}

class ProductEntity extends Equatable {
  final String id;
  final String shopId;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final int stockQuantity;
  final String? imageUrl;
  final bool isAvailable;
  final String unit; // e.g., kg, litre, piece

  const ProductEntity({
    required this.id,
    required this.shopId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.stockQuantity = 0,
    this.imageUrl,
    this.isAvailable = true,
    this.unit = 'piece',
  });

  @override
  List<Object?> get props => [id, shopId, name, price];
}

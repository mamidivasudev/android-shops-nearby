import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/product_entity.dart';

class CategoryModel {
  final String id;
  final String name;
  @JsonKey(name: 'icon_url')
  final String? iconUrl;
  @JsonKey(name: 'product_count')
  final int productCount;

  const CategoryModel({
    required this.id,
    required this.name,
    this.iconUrl,
    this.productCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        iconUrl: json['icon_url'] as String?,
        productCount: json['product_count'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon_url': iconUrl,
        'product_count': productCount,
      };

  CategoryEntity toEntity() => CategoryEntity(
        id: id,
        name: name,
        iconUrl: iconUrl,
        productCount: productCount,
      );
}

class ProductModel {
  final String id;
  @JsonKey(name: 'shop_id')
  final String shopId;
  @JsonKey(name: 'category_id')
  final String categoryId;
  final String name;
  final String description;
  final double price;
  @JsonKey(name: 'stock_quantity')
  final int stockQuantity;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  @JsonKey(name: 'is_available')
  final bool isAvailable;
  final String unit;

  const ProductModel({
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

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'] as String? ?? '',
        shopId: json['shop_id'] as String? ?? '',
        categoryId: json['category_id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        stockQuantity: json['stock_quantity'] as int? ?? 0,
        imageUrl: json['image_url'] as String?,
        isAvailable: json['is_available'] as bool? ?? true,
        unit: json['unit'] as String? ?? 'piece',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'shop_id': shopId,
        'category_id': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'stock_quantity': stockQuantity,
        'image_url': imageUrl,
        'is_available': isAvailable,
        'unit': unit,
      };

  ProductEntity toEntity() => ProductEntity(
        id: id,
        shopId: shopId,
        categoryId: categoryId,
        name: name,
        description: description,
        price: price,
        stockQuantity: stockQuantity,
        imageUrl: imageUrl,
        isAvailable: isAvailable,
        unit: unit,
      );
}

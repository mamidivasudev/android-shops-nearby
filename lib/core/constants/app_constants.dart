class AppConstants {
  AppConstants._();

  // --- API ---
  static const String baseUrl = 'http://10.0.2.2:8080/api'; // Android emulator localhost
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // --- Maps ---
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  static const double defaultRadius = 5.0; // km
  static const List<double> radiusOptions = [1.0, 3.0, 5.0, 10.0];
  static const double defaultMapZoom = 14.0;

  // --- App ---
  static const String appName = 'ShopNear';
  static const String appVersion = '1.0.0';

  // --- Storage Keys ---
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'app_theme';
  static const String cartBox = 'cart_box';

  // --- FCM Topics ---
  static const String orderTopic = 'order_updates';

  // --- Pagination ---
  static const int defaultPageSize = 20;

  // --- Image Size Limits ---
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB

  // --- Roles ---
  static const String roleCustomer = 'CUSTOMER';
  static const String roleShopOwner = 'SHOP_OWNER';
  static const String roleAdmin = 'ADMIN';
}

enum OrderStatus {
  requestSent,
  shopReviewing,
  accepted,
  packing,
  ready,
  outForDelivery,
  delivered,
  cancelled,
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.requestSent:
        return 'Request Sent';
      case OrderStatus.shopReviewing:
        return 'Shop Reviewing';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.packing:
        return 'Packing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.outForDelivery:
        return 'Out For Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.name.toUpperCase() == value.toUpperCase().replaceAll('_', ''),
      orElse: () => OrderStatus.requestSent,
    );
  }
}

enum DeliveryType { selfPickup, homeDelivery }

enum UserRole { customer, shopOwner, admin }

extension UserRoleExtension on UserRole {
  String get value {
    switch (this) {
      case UserRole.customer:
        return 'CUSTOMER';
      case UserRole.shopOwner:
        return 'SHOP_OWNER';
      case UserRole.admin:
        return 'ADMIN';
    }
  }

  static UserRole fromString(String v) {
    switch (v.toUpperCase()) {
      case 'SHOP_OWNER':
        return UserRole.shopOwner;
      case 'ADMIN':
        return UserRole.admin;
      default:
        return UserRole.customer;
    }
  }
}

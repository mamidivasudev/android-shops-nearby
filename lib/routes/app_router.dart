import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../presentation/providers/auth_provider.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/auth/otp_screen.dart';
import '../presentation/screens/auth/register_screen.dart';
import '../presentation/screens/auth/profile_screen.dart';
import '../presentation/screens/customer/home_screen.dart';
import '../presentation/screens/customer/shop_detail_screen.dart';
import '../presentation/screens/customer/cart_screen.dart';
import '../presentation/screens/customer/image_request_screen.dart';
import '../presentation/screens/customer/order_list_screen.dart';
import '../presentation/screens/customer/order_detail_screen.dart';
import '../presentation/screens/shop_owner/owner_dashboard_screen.dart';
import '../presentation/screens/shop_owner/product_list_screen.dart';
import '../presentation/screens/shop_owner/product_form_screen.dart';
import '../presentation/screens/shop_owner/incoming_requests_screen.dart';
import '../presentation/screens/shop_owner/request_detail_screen.dart';
import '../presentation/screens/shop_owner/order_management_screen.dart';
import '../presentation/screens/admin/admin_dashboard_screen.dart';
import '../presentation/screens/admin/admin_users_screen.dart';
import '../presentation/screens/admin/admin_shops_screen.dart';
import '../presentation/screens/admin/admin_orders_screen.dart';
import '../core/constants/app_constants.dart';

class AppRoutes {
  // Auth
  static const login = '/login';
  static const otp = '/otp';
  static const register = '/register';
  static const profile = '/profile';

  // Customer
  static const home = '/';
  static const shopDetail = '/shop/:shopId';
  static const cart = '/cart';
  static const imageRequest = '/image-request';
  static const orderList = '/orders';
  static const orderDetail = '/orders/:orderId';

  // Owner
  static const ownerDashboard = '/owner';
  static const ownerProducts = '/owner/products';
  static const ownerProductForm = '/owner/products/form';
  static const ownerIncomingRequests = '/owner/requests';
  static const ownerRequestDetail = '/owner/requests/:orderId';
  static const ownerOrderManagement = '/owner/orders';

  // Admin
  static const adminDashboard = '/admin';
  static const adminUsers = '/admin/users';
  static const adminShops = '/admin/shops';
  static const adminOrders = '/admin/orders';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.otp;

      if (!isLoggedIn && !isAuthRoute) {
        return AppRoutes.login;
      }
      if (isLoggedIn && isAuthRoute) {
        final role = authState.role;
        if (role == UserRole.shopOwner) return AppRoutes.ownerDashboard;
        if (role == UserRole.admin) return AppRoutes.adminDashboard;
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      // Auth
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, state) {
          final extra = state.extra as Map<String, String>? ?? {};
          return OtpScreen(
            mobile: extra['mobile'] ?? '',
            verificationId: extra['verificationId'] ?? '',
          );
        },
      ),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),

      // Customer
      GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: AppRoutes.shopDetail,
        builder: (_, state) => ShopDetailScreen(shopId: state.pathParameters['shopId']!),
      ),
      GoRoute(path: AppRoutes.cart, builder: (_, __) => const CartScreen()),
      GoRoute(path: AppRoutes.imageRequest, builder: (_, __) => const ImageRequestScreen()),
      GoRoute(path: AppRoutes.orderList, builder: (_, __) => const OrderListScreen()),
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (_, state) => OrderDetailScreen(orderId: state.pathParameters['orderId']!),
      ),

      // Owner
      GoRoute(path: AppRoutes.ownerDashboard, builder: (_, __) => const OwnerDashboardScreen()),
      GoRoute(path: AppRoutes.ownerProducts, builder: (_, __) => const ProductListScreen()),
      GoRoute(
        path: AppRoutes.ownerProductForm,
        builder: (_, state) => ProductFormScreen(product: state.extra as dynamic),
      ),
      GoRoute(path: AppRoutes.ownerIncomingRequests, builder: (_, __) => const IncomingRequestsScreen()),
      GoRoute(
        path: AppRoutes.ownerRequestDetail,
        builder: (_, state) => RequestDetailScreen(orderId: state.pathParameters['orderId']!),
      ),
      GoRoute(path: AppRoutes.ownerOrderManagement, builder: (_, __) => const OrderManagementScreen()),

      // Admin
      GoRoute(path: AppRoutes.adminDashboard, builder: (_, __) => const AdminDashboardScreen()),
      GoRoute(path: AppRoutes.adminUsers, builder: (_, __) => const AdminUsersScreen()),
      GoRoute(path: AppRoutes.adminShops, builder: (_, __) => const AdminShopsScreen()),
      GoRoute(path: AppRoutes.adminOrders, builder: (_, __) => const AdminOrdersScreen()),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.matchedLocation}'),
      ),
    ),
  );
});

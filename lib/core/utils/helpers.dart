import 'package:intl/intl.dart';

class AppHelpers {
  AppHelpers._();

  /// Format currency in INR
  static String formatCurrency(double amount) =>
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2)
          .format(amount);

  /// Format distance
  static String formatDistance(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(1)} km';
  }

  /// Relative time
  static String timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('d MMM').format(dt);
  }

  /// Format date
  static String formatDate(DateTime dt) =>
      DateFormat('d MMM yyyy, hh:mm a').format(dt);

  static String formatDateShort(DateTime dt) =>
      DateFormat('d MMM yyyy').format(dt);

  /// Validate email
  static bool isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

  /// Validate Indian mobile number
  static bool isValidMobile(String mobile) =>
      RegExp(r'^[6-9]\d{9}$').hasMatch(mobile);

  /// Capitalize first letter
  static String capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

  /// Truncate text
  static String truncate(String text, int maxLength) =>
      text.length <= maxLength ? text : '${text.substring(0, maxLength)}…';

  /// Get initials from name
  static String initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }
}

/// Validators for form fields
class Validators {
  Validators._();

  static String? required(String? v, [String fieldName = 'This field']) {
    if (v == null || v.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.isEmpty) return 'Email is required';
    if (!AppHelpers.isValidEmail(v)) return 'Enter a valid email';
    return null;
  }

  static String? mobile(String? v) {
    if (v == null || v.isEmpty) return 'Mobile number is required';
    if (!AppHelpers.isValidMobile(v)) return 'Enter a valid 10-digit mobile number';
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? price(String? v) {
    if (v == null || v.isEmpty) return 'Price is required';
    final n = double.tryParse(v);
    if (n == null || n <= 0) return 'Enter a valid price';
    return null;
  }
}

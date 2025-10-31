import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://your-api-url.com/api/v1';
  
  // Get stored token
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
  
  // Save token
  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  // Clear token (logout)
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
  
  // Get headers with auth token
  static Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ========== Authentication APIs ==========
  
  /// Login user
  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phone,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        // Save token if login successful
        if (data['data']['token'] != null) {
          await _saveToken(data['data']['token']);
        }
      }
      
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في الاتصال بالسيرفر',
      };
    }
  }

  /// Register new user
  static Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'phone': phone,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في الاتصال بالسيرفر',
      };
    }
  }

  /// Forget Password - Send OTP
  static Future<Map<String, dynamic>> forgetPassword({
    required String phone,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/forget-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phone,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في الاتصال بالسيرفر',
      };
    }
  }

  /// Verify OTP
  static Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phone,
          'otp': otp,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في الاتصال بالسيرفر',
      };
    }
  }

  /// Reset Password
  static Future<Map<String, dynamic>> resetPassword({
    required String phone,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phone,
          'otp': otp,
          'password': newPassword,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في الاتصال بالسيرفر',
      };
    }
  }

  // ========== Categories APIs ==========
  
  /// Get all categories
  static Future<Map<String, dynamic>> getCategories() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في تحميل الأقسام',
      };
    }
  }

  // ========== Products APIs ==========
  
  /// Get all products
  static Future<Map<String, dynamic>> getProducts({
    String? categoryId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final headers = await _getHeaders();
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (categoryId != null) 'category_id': categoryId,
      };
      
      final uri = Uri.parse('$baseUrl/products').replace(
        queryParameters: queryParams,
      );
      
      final response = await http.get(uri, headers: headers);

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في تحميل المنتجات',
      };
    }
  }

  /// Get product details
  static Future<Map<String, dynamic>> getProductDetails(String productId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/products/$productId'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في تحميل تفاصيل المنتج',
      };
    }
  }

  // ========== Services APIs ==========
  
  /// Get all services
  static Future<Map<String, dynamic>> getServices() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/services'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في تحميل الخدمات',
      };
    }
  }

  /// Get service details
  static Future<Map<String, dynamic>> getServiceDetails(String serviceId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/services/$serviceId'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في تحميل تفاصيل الخدمة',
      };
    }
  }

  /// Book a service
  static Future<Map<String, dynamic>> bookService({
    required String serviceId,
    required String name,
    required String phone,
    required String address,
    String? notes,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/services/book'),
        headers: headers,
        body: jsonEncode({
          'service_id': serviceId,
          'name': name,
          'phone': phone,
          'address': address,
          'notes': notes,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في حجز الخدمة',
      };
    }
  }

  // ========== Cart APIs (Optional) ==========
  
  /// Add to cart
  static Future<Map<String, dynamic>> addToCart({
    required String productId,
    required int quantity,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/cart/add'),
        headers: headers,
        body: jsonEncode({
          'product_id': productId,
          'quantity': quantity,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في إضافة المنتج للسلة',
      };
    }
  }

  /// Get cart items
  static Future<Map<String, dynamic>> getCart() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في تحميل السلة',
      };
    }
  }
}

// ========== Usage Example ==========
/*

// Login Example
final result = await ApiService.login(
  phone: '01234567890',
  password: 'password123',
);

if (result['success']) {
  print('Login successful!');
  // Navigate to home
} else {
  print('Error: ${result['message']}');
}

// Get Products Example
final products = await ApiService.getProducts(categoryId: '123');
if (products['success']) {
  final productsList = products['data'] as List;
  // Display products
}

// Book Service Example
final booking = await ApiService.bookService(
  serviceId: '456',
  name: 'محمد أحمد',
  phone: '01234567890',
  address: 'القاهرة, مصر',
  notes: 'ملاحظات إضافية',
);

if (booking['success']) {
  print('Service booked successfully!');
}

*/
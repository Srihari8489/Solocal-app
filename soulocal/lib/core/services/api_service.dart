import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../../models/order_model.dart';

class ApiService {
  static final http.Client _client = http.Client();

  /// Register FCM device token with the backend (Section 27)
  static Future<bool> registerDeviceToken(String fcmToken, {String deviceType = 'android'}) async {
    try {
      debugPrint('[ApiService] Registering device token: ${fcmToken.substring(0, 15)}...');
      final response = await _client.post(
        Uri.parse(ApiConstants.registerTokenUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fcmToken': fcmToken,
          'deviceType': deviceType,
          'userId': 'customer_1',
        }),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('[ApiService] FCM Token registered successfully on backend.');
        return true;
      }
      debugPrint('[ApiService] Token register returned status ${response.statusCode}: ${response.body}');
      return false;
    } catch (e) {
      debugPrint('[ApiService] Device token registration notice: $e');
      return false;
    }
  }

  /// Create order on backend (Section 30)
  static Future<bool> createOrder(OrderModel order) async {
    try {
      debugPrint('[ApiService] Syncing order ${order.orderId} with backend...');
      final response = await _client.post(
        Uri.parse(ApiConstants.ordersUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(order.toJson()),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('[ApiService] Order created on backend successfully.');
        return true;
      }
      debugPrint('[ApiService] Create order returned status ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('[ApiService] Backend order sync notice: $e');
      return false;
    }
  }

  /// Update order status on backend and trigger FCM notification (Section 24 & 30)
  static Future<bool> updateOrderStatus(String orderId, OrderStatus status, {String? note}) async {
    try {
      debugPrint('[ApiService] Updating status for #$orderId to ${status.backendKey}...');
      final response = await _client.put(
        Uri.parse(ApiConstants.orderStatusUrl(orderId)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'status': status.backendKey,
          'note': note ?? 'Status updated to ${status.displayName}',
        }),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('[ApiService] Order status updated on backend. FCM sent.');
        return true;
      }
      debugPrint('[ApiService] Status update returned status ${response.statusCode}: ${response.body}');
      return false;
    } catch (e) {
      debugPrint('[ApiService] Backend status update notice: $e');
      return false;
    }
  }

  /// Fetch order details from backend
  static Future<OrderModel?> fetchOrderDetails(String orderId) async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConstants.orderDetailsUrl(orderId)),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['order'] != null) {
          return OrderModel.fromJson(data['order'] as Map<String, dynamic>);
        }
      }
      return null;
    } catch (e) {
      debugPrint('[ApiService] Fetch order notice: $e');
      return null;
    }
  }
}


import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';


class OrderDatabase {
  static final supabase = Supabase.instance.client;

  // GET ALL ORDERS (ADMIN)
  static Future<List<Map<String, dynamic>>> getAllOrders() async {
    try {
      debugPrint('========== FETCHING ORDERS ==========');

      final response = await supabase
          .from('orders')
          .select()
          .order('created_at', ascending: false);

      debugPrint('Orders fetched: ${response.length}');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('FETCH ORDERS ERROR: $e');
      rethrow;
    }
  }

  // GET ORDER ITEMS
  static Future<List<Map<String, dynamic>>> getOrderItems(
    int orderId,
  ) async {
    try {
      final response = await supabase
          .from('order_items')
          .select()
          .eq('order_id', orderId);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('FETCH ORDER ITEMS ERROR: $e');
      rethrow;
    }
  }

  // UPDATE ORDER STATUS
  static Future<void> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    try {
      debugPrint('========== UPDATE ORDER STATUS ==========');
      debugPrint('Order ID: $orderId');
      debugPrint('New Status: $status');

      final response = await supabase
          .from('orders')
          .update({'status': status})
          .eq('id', orderId)
          .select();

      if (response.isEmpty) {
        throw Exception('No order was updated.');
      }

      debugPrint('ORDER STATUS UPDATED SUCCESSFULLY');
    } catch (e) {
      debugPrint('UPDATE ORDER STATUS ERROR: $e');
      rethrow;
    }
  }
  // GET CURRENT CUSTOMER'S ORDERS
  static Future<List<Map<String, dynamic>>> getMyOrders() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('User is not logged in.');
      }

      debugPrint('========== FETCHING MY ORDERS ==========');
      debugPrint('Customer ID: ${user.id}');

      final response = await supabase
          .from('orders')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      debugPrint('My Orders Found: ${response.length}');

      for (final order in response) {
        debugPrint(
          'Order ID: ${order['id']} | '
          'Status: ${order['status']} | '
          'Total: ${order['total_amount']}',
        );
      }

      return List<Map<String, dynamic>>.from(response);

    } catch (e) {
      debugPrint('FETCH MY ORDERS ERROR: $e');
      rethrow;
    }
  }
}

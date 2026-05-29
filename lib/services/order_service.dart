import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart' as order_model;

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'orders';

  // Create new order
  Future<void> createOrder(order_model.Order order) async {
    try {
      Map<String, dynamic> data = order.toJson();

data['status'] = 'pending';

await _firestore
    .collection(_collection)
    .doc(order.id)
    .set(data);
    } catch (e) {
      print('Error creating order: $e');
      rethrow;
    }
  }

  // Get orders for a shop owner
  Stream<List<order_model.Order>> getShopOwnerOrders(String shopOwnerId) {
    try {
      return _firestore
          .collection(_collection)
          .snapshots()
          .map((snapshot) {
        try {
          final orders = snapshot.docs
              .map((doc) {
                try {
                  return order_model.Order.fromJson(doc.data());
                } catch (e) {
                  return null;
                }
              })
              .where((order) => order != null && order.shopOwnerId == shopOwnerId)
              .cast<order_model.Order>()
              .toList();
          
          // Sort client-side
          orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
          return orders;
        } catch (e) {
          return [];
        }
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Get all orders (admin view)
  Stream<List<order_model.Order>> getAllOrders() {
    try {
      return _firestore
          .collection(_collection)
          .snapshots()
          .map((snapshot) {
        try {
          final orders = snapshot.docs
              .map((doc) => order_model.Order.fromJson(doc.data()))
              .toList();
          // Sort client-side
          orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
          return orders;
        } catch (e) {
          print('Error mapping all orders: $e');
          return [];
        }
      });
    } catch (e) {
      print('Error setting up all orders stream: $e');
      return Stream.value([]);
    }
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, order_model.OrderStatus status) async {
    try {
      await _firestore.collection(_collection).doc(orderId).update({
        'status': status.toString().split('.').last,
        'deliveryDate': status == order_model.OrderStatus.delivered ? DateTime.now() : null,
      });
    } catch (e) {
      print('Error updating order status: $e');
      rethrow;
    }
  }

  // Get single order
  Future<order_model.Order?> getOrder(String orderId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(orderId).get();
      if (doc.exists) {
        return order_model.Order.fromJson(doc.data()!);
      }
    } catch (e) {
      print('Error fetching order: $e');
    }
    return null;
  }

  // Get orders for a specific product
  Stream<List<order_model.Order>> getProductOrders(String productId) {
    return _firestore
        .collection(_collection)
        .where('productId', isEqualTo: productId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => order_model.Order.fromJson(doc.data()))
          .toList();
    });
  }

  // Get total sales by product
  Future<Map<String, dynamic>> getProductSalesData(String productId) async {
    try {
      final orders = await _firestore
          .collection(_collection)
          .where('productId', isEqualTo: productId)
          .get();

      int totalQuantity = 0;
      double totalRevenue = 0;

      for (var doc in orders.docs) {
        final order = order_model.Order.fromJson(doc.data());
        totalQuantity += order.quantity;
        totalRevenue += order.totalPrice;
      }

      return {
        'totalQuantity': totalQuantity,
        'totalRevenue': totalRevenue,
        'totalOrders': orders.docs.length,
      };
    } catch (e) {
      print('Error getting product sales data: $e');
      return {};
    }
  }
}

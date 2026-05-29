import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/order.dart' as order_model;
import '../models/user_model.dart';
import '../core/constants.dart';

class OrderService {
  static final OrderService _instance = OrderService._internal();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  factory OrderService() {
    return _instance;
  }

  OrderService._internal();

  // Batch fetch shop owner details for orders
  Future<Map<String, AppUser?>> _batchFetchShopOwners(List<String> shopOwnerIds) async {
    final uniqueIds = shopOwnerIds.toSet();
    final ownerMap = <String, AppUser?>{};
    
    try {
      for (final userId in uniqueIds) {
        final doc = await _firestore.collection('users').doc(userId).get();
        if (doc.exists) {
          ownerMap[userId] = AppUser.fromJson(doc.data()!);
        }
      }
    } catch (e) {
      print('Error batch fetching shop owners: $e');
    }
    
    return ownerMap;
  }

  // Enrich orders with shop owner details
  Future<List<order_model.Order>> _enrichOrdersWithOwnerDetails(
      List<order_model.Order> orders) async {
    final shopOwnerIds = orders.map((o) => o.shopOwnerId).toList();
    final ownerMap = await _batchFetchShopOwners(shopOwnerIds);
    
    return orders.map((order) {
      final owner = ownerMap[order.shopOwnerId];
      return order.copyWith(
        shopOwnerName: owner?.displayName,
        shopName: owner?.shopName,
        shopAddress: owner?.shopAddress,
        shopPhone: owner?.phoneNumber,
        shopEmail: owner?.email,
      );
    }).toList();
  }

  // Get all orders (admin) with enriched shop owner details
  Stream<List<order_model.Order>> getAllOrders() {
    return _firestore
        .collection(AppConstants.ordersCollection)
        .limit(100)
        .snapshots()
        .asyncMap((snapshot) async {
      final orders = snapshot.docs.map((doc) {
        final data = doc.data();
        return order_model.Order.fromJson({...data, 'id': doc.id});
      }).toList();
      
      // Sort client-side by date (newest first)
      orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      
      // Enrich orders with shop owner details
      return await _enrichOrdersWithOwnerDetails(orders);
    })
        .handleError((error) {
      print('❌ Error getting all orders: $error');
      return <order_model.Order>[];
    });
  }

  // Get shop owner's orders
  Stream<List<order_model.Order>> getShopOwnerOrders(String shopOwnerId) {
    return _firestore
        .collection(AppConstants.ordersCollection)
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs
          .map((doc) {
            final data = doc.data();
            return order_model.Order.fromJson({...data, 'id': doc.id});
          })
          .where((order) => order.shopOwnerId == shopOwnerId)
          .toList();
      
      // Sort client-side by date
      orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      return orders;
    })
        .handleError((error) {
      return <order_model.Order>[];
    });
  }

  // Create order and reduce stock
  Future<String> createOrder(order_model.Order order) async {
    try {
      // First, get the product to check current stock
      final productDoc = await _firestore
          .collection(AppConstants.productsCollection)
          .doc(order.productId)
          .get();

      if (!productDoc.exists) {
        throw Exception('Product not found');
      }

      final currentStock = productDoc['availableStock'] as int;
      final newStock = currentStock - order.quantity;

      if (newStock < 0) {
        throw Exception('Insufficient stock available');
      }

      // Create order in a transaction to ensure consistency
      final result = await _firestore.runTransaction((transaction) async {
        // Update product stock
        transaction.update(
          _firestore.collection(AppConstants.productsCollection).doc(order.productId),
          {'availableStock': newStock},
        );

        // Create order
        final docRef = _firestore.collection(AppConstants.ordersCollection).doc();
        transaction.set(docRef, {...order.toJson(), 'id': docRef.id});
        return docRef.id;
      });

      return result;
    } catch (e) {
      print('Error creating order: $e');
      rethrow;
    }
  }

  // Update order status (admin only)
  Future<void> updateOrderStatus(String orderId, order_model.OrderStatus status) async {
    try {
      final updateData = {'status': status.name};

      if (status == order_model.OrderStatus.delivered) {
        updateData['deliveryDate'] = DateTime.now().toIso8601String();
      }

      await _firestore
          .collection(AppConstants.ordersCollection)
          .doc(orderId)
          .update(updateData);
    } catch (e) {
      print('Error updating order status: $e');
      rethrow;
    }
  }

  // Cancel order and restore stock
  Future<void> cancelOrder(String orderId) async {
    try {
      // Get the order to retrieve product info and quantity
      final orderDoc = await _firestore
          .collection(AppConstants.ordersCollection)
          .doc(orderId)
          .get();

      if (!orderDoc.exists) {
        throw Exception('Order not found');
      }

      final orderData = orderDoc.data()!;
      final productId = orderData['productId'] as String;
      final quantity = orderData['quantity'] as int;
      final currentStatus = orderData['status'] as String;

      // Only restore stock if order hasn't been delivered or already cancelled
      if (currentStatus == order_model.OrderStatus.delivered.name ||
          currentStatus == order_model.OrderStatus.cancelled.name) {
        throw Exception('Cannot cancel $currentStatus orders');
      }

      // Get current product stock
      final productDoc = await _firestore
          .collection(AppConstants.productsCollection)
          .doc(productId)
          .get();

      if (!productDoc.exists) {
        throw Exception('Product not found');
      }

      final currentStock = productDoc['availableStock'] as int;
      final restoredStock = currentStock + quantity;

      // Update both order status and product stock in transaction
      await _firestore.runTransaction((transaction) async {
        transaction.update(
          _firestore.collection(AppConstants.ordersCollection).doc(orderId),
          {'status': order_model.OrderStatus.cancelled.name},
        );
        transaction.update(
          _firestore.collection(AppConstants.productsCollection).doc(productId),
          {'availableStock': restoredStock},
        );
      });
    } catch (e) {
      print('Error cancelling order: $e');
      rethrow;
    }
  }

  // Get order by ID
  Future<order_model.Order?> getOrder(String orderId) async {
    try {
      final doc = await _firestore.collection(AppConstants.ordersCollection).doc(orderId).get();
      if (doc.exists) {
        final data = doc.data()!;
        return order_model.Order.fromJson({...data, 'id': doc.id});
      }
    } catch (e) {
      print('Error getting order: $e');
    }
    return null;
  }
}

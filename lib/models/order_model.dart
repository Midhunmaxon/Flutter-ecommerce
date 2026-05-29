import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderStatus { pending, confirmed, delivered, cancelled }

class Order {
  final String id;
  final String shopOwnerId;
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final OrderStatus status;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final String? notes;

  Order({
    required this.id,
    required this.shopOwnerId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.status = OrderStatus.pending,
    required this.orderDate,
    this.deliveryDate,
    this.notes,
  });

  // Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopOwnerId': shopOwnerId,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'status': status.toString().split('.').last,
      'orderDate': orderDate,
      'deliveryDate': deliveryDate,
      'notes': notes,
    };
  }

  // Create from Firestore JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    OrderStatus statusFromString(String statusStr) {
      return OrderStatus.values.firstWhere(
        (e) => e.toString().split('.').last == statusStr,
        orElse: () => OrderStatus.pending,
      );
    }

    return Order(
      id: json['id'] ?? '',
      shopOwnerId: json['shopOwnerId'] ?? '',
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      quantity: json['quantity'] ?? 0,
      unitPrice: (json['unitPrice'] ?? 0.0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0.0).toDouble(),
      status: statusFromString(json['status'] ?? 'pending'),
      orderDate: json['orderDate'] is Timestamp
          ? (json['orderDate'] as Timestamp).toDate()
          : DateTime.now(),
      deliveryDate: json['deliveryDate'] is Timestamp
          ? (json['deliveryDate'] as Timestamp).toDate()
          : null,
      notes: json['notes'],
    );
  }

  // Copy with method
  Order copyWith({
    String? id,
    String? shopOwnerId,
    String? productId,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    OrderStatus? status,
    DateTime? orderDate,
    DateTime? deliveryDate,
    String? notes,
  }) {
    return Order(
      id: id ?? this.id,
      shopOwnerId: shopOwnerId ?? this.shopOwnerId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      notes: notes ?? this.notes,
    );
  }
}

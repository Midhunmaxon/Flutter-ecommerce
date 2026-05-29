enum OrderStatus { pending, confirmed, delivered, cancelled }

class Order {
  final String id;
  final String shopOwnerId;
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final OrderStatus status;
  final String? notes;
  
  // Shop owner details (optional, populated when fetched for admin)
  final String? shopOwnerName;
  final String? shopName;
  final String? shopAddress;
  final String? shopPhone;
  final String? shopEmail;

  Order({
    required this.id,
    required this.shopOwnerId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.orderDate,
    this.deliveryDate,
    this.status = OrderStatus.pending,
    this.notes,
    this.shopOwnerName,
    this.shopName,
    this.shopAddress,
    this.shopPhone,
    this.shopEmail,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'shopOwnerId': shopOwnerId,
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'totalPrice': totalPrice,
    'orderDate': orderDate.toIso8601String(),
    'deliveryDate': deliveryDate?.toIso8601String(),
    'status': status.name,
    'notes': notes,
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] ?? '',
    shopOwnerId: json['shopOwnerId'] ?? '',
    productId: json['productId'] ?? '',
    productName: json['productName'] ?? '',
    quantity: json['quantity'] ?? 0,
    unitPrice: (json['unitPrice'] ?? 0.0).toDouble(),
    totalPrice: (json['totalPrice'] ?? 0.0).toDouble(),
    orderDate: json['orderDate'] != null
        ? DateTime.parse(json['orderDate'])
        : DateTime.now(),
    deliveryDate: json['deliveryDate'] != null
        ? DateTime.parse(json['deliveryDate'])
        : null,
    status: OrderStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => OrderStatus.pending,
    ),
    notes: json['notes'],
    shopOwnerName: json['shopOwnerName'],
    shopName: json['shopName'],
    shopAddress: json['shopAddress'],
    shopPhone: json['shopPhone'],
    shopEmail: json['shopEmail'],
  );

  Order copyWith({
    String? id,
    String? shopOwnerId,
    String? productId,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    DateTime? orderDate,
    DateTime? deliveryDate,
    OrderStatus? status,
    String? notes,
    String? shopOwnerName,
    String? shopName,
    String? shopAddress,
    String? shopPhone,
    String? shopEmail,
  }) =>
      Order(
        id: id ?? this.id,
        shopOwnerId: shopOwnerId ?? this.shopOwnerId,
        productId: productId ?? this.productId,
        productName: productName ?? this.productName,
        quantity: quantity ?? this.quantity,
        unitPrice: unitPrice ?? this.unitPrice,
        totalPrice: totalPrice ?? this.totalPrice,
        orderDate: orderDate ?? this.orderDate,
        deliveryDate: deliveryDate ?? this.deliveryDate,
        status: status ?? this.status,
        notes: notes ?? this.notes,
        shopOwnerName: shopOwnerName ?? this.shopOwnerName,
        shopName: shopName ?? this.shopName,
        shopAddress: shopAddress ?? this.shopAddress,
        shopPhone: shopPhone ?? this.shopPhone,
        shopEmail: shopEmail ?? this.shopEmail,
      );
}

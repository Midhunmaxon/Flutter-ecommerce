class Product {
  final String id;
  final String name;
  final String description;
  final String category;
  final double wholesalePrice;
  final int availableStock;
  final int minimumOrder;
  final String imageUrl;
  final bool isAvailable;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.wholesalePrice,
    required this.availableStock,
    required this.minimumOrder,
    required this.imageUrl,
    this.isAvailable = true,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'wholesalePrice': wholesalePrice,
    'availableStock': availableStock,
    'minimumOrder': minimumOrder,
    'imageUrl': imageUrl,
    'isAvailable': isAvailable,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    description: json['description'] ?? '',
    category: json['category'] ?? '',
    wholesalePrice: (json['wholesalePrice'] ?? 0.0).toDouble(),
    availableStock: json['availableStock'] ?? 0,
    minimumOrder: json['minimumOrder'] ?? 1,
    imageUrl: json['imageUrl'] ?? '',
    isAvailable: json['isAvailable'] ?? true,
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : DateTime.now(),
  );

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    double? wholesalePrice,
    int? availableStock,
    int? minimumOrder,
    String? imageUrl,
    bool? isAvailable,
    DateTime? createdAt,
  }) =>
      Product(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        category: category ?? this.category,
        wholesalePrice: wholesalePrice ?? this.wholesalePrice,
        availableStock: availableStock ?? this.availableStock,
        minimumOrder: minimumOrder ?? this.minimumOrder,
        imageUrl: imageUrl ?? this.imageUrl,
        isAvailable: isAvailable ?? this.isAvailable,
        createdAt: createdAt ?? this.createdAt,
      );

  static List<Product> samples = [
    Product(
      id: 'p1',
      name: 'Premium Cotton T-Shirts',
      wholesalePrice: 3.50,
      imageUrl: 'https://picsum.photos/300/200?random=1',
      description: 'High-quality cotton t-shirts, bulk pack available.',
      availableStock: 500,
      category: 'Apparel',
      minimumOrder: 50,
      isAvailable: true,
    createdAt: DateTime.now(),
    ),
    Product(
      id: 'p2',
      name: 'Denim Jeans Bundle',
      wholesalePrice: 8.99,
      imageUrl: 'https://picsum.photos/300/200?random=2',
      description: 'Classic denim jeans for retail distribution.',
      availableStock: 350,
      category: 'Apparel',
      minimumOrder: 30,
      isAvailable: true,
    createdAt: DateTime.now(),
    ),
    Product(
      id: 'p3',
      name: 'Winter Hoodies Pack',
      wholesalePrice: 12.50,
      imageUrl: 'https://picsum.photos/300/200?random=3',
      description: 'Wholesale winter hoodies, assorted colors.',
      availableStock: 250,
      category: 'Apparel',
      minimumOrder: 25,
      isAvailable: true,
    createdAt: DateTime.now(),
    ),
    Product(
      id: 'p4',
      name: 'Sport Shoes Batch',
      wholesalePrice: 25.00,
      imageUrl: 'https://picsum.photos/300/200?random=4',
      description: 'Professional sport shoes for retailers.',
      availableStock: 150,
      category: 'Footwear',
      minimumOrder: 20,
      isAvailable: true,
    createdAt: DateTime.now(),
    ),
    Product(
      id: 'p5',
      name: 'Casual Sneakers Set',
      wholesalePrice: 15.75,
      imageUrl: 'https://picsum.photos/300/200?random=5',
      description: 'Casual sneakers wholesale bundle.',
      availableStock: 0,
      category: 'Footwear',
      minimumOrder: 25,
      isAvailable: false,
      createdAt: DateTime.now(),
    ),
  ];
}

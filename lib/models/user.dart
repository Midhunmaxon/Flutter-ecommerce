class User {
  final String uid;
  final String email;
  final String displayName;
  final String role; // 'admin' or 'shopOwner'
  final String shopName;
  final String shopAddress;
  final String phoneNumber;
  final DateTime createdAt;
  final bool isActive;

  User({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    required this.shopName,
    required this.shopAddress,
    required this.phoneNumber,
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'role': role,
    'shopName': shopName,
    'shopAddress': shopAddress,
    'phoneNumber': phoneNumber,
    'createdAt': createdAt.toIso8601String(),
    'isActive': isActive,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    uid: json['uid'] ?? '',
    email: json['email'] ?? '',
    displayName: json['displayName'] ?? '',
    role: json['role'] ?? '',
    shopName: json['shopName'] ?? '',
    shopAddress: json['shopAddress'] ?? '',
    phoneNumber: json['phoneNumber'] ?? '',
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : DateTime.now(),
    isActive: json['isActive'] ?? true,
  );
}

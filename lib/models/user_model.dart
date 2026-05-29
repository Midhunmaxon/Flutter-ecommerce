import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { admin, shopOwner }

class AppUser {
  final String id;
  final String email;
  final String displayName;
  final UserRole role;
  final DateTime createdAt;
  final bool isActive;
  
  // Shop owner specific fields
  final String? shopName;
  final String? shopAddress;
  final String? phoneNumber;

  AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.createdAt,
    this.isActive = true,
    this.shopName,
    this.shopAddress,
    this.phoneNumber,
  });

  // Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'role': role.toString().split('.').last,
      'createdAt': createdAt,
      'isActive': isActive,
      'shopName': shopName,
      'shopAddress': shopAddress,
      'phoneNumber': phoneNumber,
    };
  }

  // Create from Firestore JSON
  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayName'] ?? '',
      role: json['role'] == 'admin' ? UserRole.admin : UserRole.shopOwner,
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      isActive: json['isActive'] ?? true,
      shopName: json['shopName'],
      shopAddress: json['shopAddress'],
      phoneNumber: json['phoneNumber'],
    );
  }

  // Copy with method
  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    UserRole? role,
    DateTime? createdAt,
    bool? isActive,
    String? shopName,
    String? shopAddress,
    String? phoneNumber,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      shopName: shopName ?? this.shopName,
      shopAddress: shopAddress ?? this.shopAddress,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}

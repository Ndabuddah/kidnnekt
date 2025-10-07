import 'package:cloud_firestore/cloud_firestore.dart';

class SchoolModel {
  final String id;
  final String name;
  final String province;
  final String city;
  final String address;
  final String contactEmail;
  final String contactPhone;
  final String principalName;
  final String adminUserId; // The user ID of the school admin
  final List<String> staffIds; // List of approved staff member IDs
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final bool isVerified;

  SchoolModel({
    required this.id,
    required this.name,
    required this.province,
    required this.city,
    required this.address,
    required this.contactEmail,
    required this.contactPhone,
    required this.principalName,
    required this.adminUserId,
    this.staffIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.isVerified = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'province': province,
      'city': city,
      'address': address,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'principalName': principalName,
      'adminUserId': adminUserId,
      'staffIds': staffIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
      'isVerified': isVerified,
    };
  }

  factory SchoolModel.fromMap(Map<String, dynamic> map) {
    return SchoolModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      province: map['province'] ?? '',
      city: map['city'] ?? '',
      address: map['address'] ?? '',
      contactEmail: map['contactEmail'] ?? '',
      contactPhone: map['contactPhone'] ?? '',
      principalName: map['principalName'] ?? '',
      adminUserId: map['adminUserId'] ?? '',
      staffIds: List<String>.from(map['staffIds'] ?? []),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      isVerified: map['isVerified'] ?? false,
    );
  }

  SchoolModel copyWith({
    String? id,
    String? name,
    String? province,
    String? city,
    String? address,
    String? contactEmail,
    String? contactPhone,
    String? principalName,
    String? adminUserId,
    List<String>? staffIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    bool? isVerified,
  }) {
    return SchoolModel(
      id: id ?? this.id,
      name: name ?? this.name,
      province: province ?? this.province,
      city: city ?? this.city,
      address: address ?? this.address,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      principalName: principalName ?? this.principalName,
      adminUserId: adminUserId ?? this.adminUserId,
      staffIds: staffIds ?? this.staffIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
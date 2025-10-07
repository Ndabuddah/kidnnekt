import 'package:cloud_firestore/cloud_firestore.dart';
import 'grade_model.dart';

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
  
  // New fields for school profile
  final SchoolType? schoolType; // primary, secondary, or combined
  final bool isProfileComplete; // Whether school has completed setup
  final String? description; // Optional school description
  final String? website; // Optional school website
  final Map<String, dynamic>? settings; // School-specific settings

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
    this.schoolType,
    this.isProfileComplete = false,
    this.description,
    this.website,
    this.settings,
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
      'schoolType': schoolType?.name,
      'isProfileComplete': isProfileComplete,
      'description': description,
      'website': website,
      'settings': settings,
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
      schoolType: map['schoolType'] != null 
          ? SchoolType.values.firstWhere(
              (e) => e.name == map['schoolType'],
              orElse: () => SchoolType.primary,
            )
          : null,
      isProfileComplete: map['isProfileComplete'] ?? false,
      description: map['description'],
      website: map['website'],
      settings: map['settings'] != null ? Map<String, dynamic>.from(map['settings']) : null,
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
    SchoolType? schoolType,
    bool? isProfileComplete,
    String? description,
    String? website,
    Map<String, dynamic>? settings,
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
      schoolType: schoolType ?? this.schoolType,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      description: description ?? this.description,
      website: website ?? this.website,
      settings: settings ?? this.settings,
    );
  }

  // Helper methods
  bool get needsProfileSetup => !isProfileComplete || schoolType == null;
  
  String get schoolTypeDisplayName {
    switch (schoolType) {
      case SchoolType.primary:
        return 'Primary School';
      case SchoolType.secondary:
        return 'Secondary School';
      case SchoolType.combined:
        return 'Combined School';
      default:
        return 'Not Set';
    }
  }
}
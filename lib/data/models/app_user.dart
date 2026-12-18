/// Verified user role matching Firestore `users/{uid}.role`.
enum UserRole {
  customer('customer', 'Customer'),
  admin('admin', 'Admin'),
  tailor('tailor', 'Tailor');

  const UserRole(this.value, this.label);
  final String value;
  final String label;

  static UserRole fromValue(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'admin':
        return UserRole.admin;
      case 'tailor':
        return UserRole.tailor;
      default:
        return UserRole.customer;
    }
  }
}

class BodyMeasurements {
  const BodyMeasurements({
    this.bust = 36.0,
    this.waist = 29.0,
    this.hips = 39.5,
    this.shoulder = 14.5,
    this.sleeveLength = 22.0,
    this.shirtLength = 42.0,
    this.trouserLength = 39.0,
  });

  final double bust;
  final double waist;
  final double hips;
  final double shoulder;
  final double sleeveLength;
  final double shirtLength;
  final double trouserLength;

  BodyMeasurements copyWith({
    double? bust,
    double? waist,
    double? hips,
    double? shoulder,
    double? sleeveLength,
    double? shirtLength,
    double? trouserLength,
  }) {
    return BodyMeasurements(
      bust: bust ?? this.bust,
      waist: waist ?? this.waist,
      hips: hips ?? this.hips,
      shoulder: shoulder ?? this.shoulder,
      sleeveLength: sleeveLength ?? this.sleeveLength,
      shirtLength: shirtLength ?? this.shirtLength,
      trouserLength: trouserLength ?? this.trouserLength,
    );
  }

  Map<String, dynamic> toMap() => {
        'bust': bust,
        'waist': waist,
        'hips': hips,
        'shoulder': shoulder,
        'sleeveLength': sleeveLength,
        'shirtLength': shirtLength,
        'trouserLength': trouserLength,
      };

  factory BodyMeasurements.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const BodyMeasurements();
    return BodyMeasurements(
      bust: (map['bust'] as num?)?.toDouble() ?? 36.0,
      waist: (map['waist'] as num?)?.toDouble() ?? 29.0,
      hips: (map['hips'] as num?)?.toDouble() ?? 39.5,
      shoulder: (map['shoulder'] as num?)?.toDouble() ?? 14.5,
      sleeveLength: (map['sleeveLength'] as num?)?.toDouble() ?? 22.0,
      shirtLength: (map['shirtLength'] as num?)?.toDouble() ?? 42.0,
      trouserLength: (map['trouserLength'] as num?)?.toDouble() ?? 39.0,
    );
  }
}

class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.streetAddress,
    required this.city,
    required this.postalCode,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String recipientName;
  final String phone;
  final String streetAddress;
  final String city;
  final String postalCode;
  final bool isDefault;

  SavedAddress copyWith({
    String? id,
    String? label,
    String? recipientName,
    String? phone,
    String? streetAddress,
    String? city,
    String? postalCode,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      recipientName: recipientName ?? this.recipientName,
      phone: phone ?? this.phone,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'recipientName': recipientName,
        'phone': phone,
        'streetAddress': streetAddress,
        'city': city,
        'postalCode': postalCode,
        'isDefault': isDefault,
      };

  factory SavedAddress.fromMap(Map<String, dynamic> map) {
    return SavedAddress(
      id: map['id'] as String? ?? '',
      label: map['label'] as String? ?? 'Home',
      recipientName: map['recipientName'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      streetAddress: map['streetAddress'] as String? ?? '',
      city: map['city'] as String? ?? '',
      postalCode: map['postalCode'] as String? ?? '',
      isDefault: map['isDefault'] as bool? ?? false,
    );
  }
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.photoUrl = '',
    this.wishlistProductIds = const [],
    this.savedAddresses = const [],
    this.measurements = const BodyMeasurements(),
    this.notificationsEnabled = true,
    required this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String photoUrl;
  final List<String> wishlistProductIds;
  final List<SavedAddress> savedAddresses;
  final BodyMeasurements measurements;
  final bool notificationsEnabled;
  final DateTime createdAt;

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? photoUrl,
    List<String>? wishlistProductIds,
    List<SavedAddress>? savedAddresses,
    BodyMeasurements? measurements,
    bool? notificationsEnabled,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      wishlistProductIds: wishlistProductIds ?? this.wishlistProductIds,
      savedAddresses: savedAddresses ?? this.savedAddresses,
      measurements: measurements ?? this.measurements,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.value,
        'photoUrl': photoUrl,
        'wishlistProductIds': wishlistProductIds,
        'savedAddresses': savedAddresses.map((a) => a.toMap()).toList(),
        'measurements': measurements.toMap(),
        'notificationsEnabled': notificationsEnabled,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    final addressesRaw = map['savedAddresses'] as List<dynamic>? ?? const [];
    return AppUser(
      uid: uid,
      name: map['name'] as String? ?? 'Atelier Guest',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      role: UserRole.fromValue(map['role'] as String?),
      photoUrl: map['photoUrl'] as String? ?? '',
      wishlistProductIds: List<String>.from(map['wishlistProductIds'] ?? const []),
      savedAddresses: addressesRaw
          .whereType<Map<String, dynamic>>()
          .map(SavedAddress.fromMap)
          .toList(),
      measurements: BodyMeasurements.fromMap(
        map['measurements'] as Map<String, dynamic>?,
      ),
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

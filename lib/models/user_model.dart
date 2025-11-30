class User {
  final String firebaseUid;
  final String fullName;
  final String email;
  final String? createdAt;
  final String? updatedAt;

  User({
    required this.firebaseUid,
    required this.fullName,
    required this.email,
    this.createdAt,
    this.updatedAt,
  });

  // Convert User object to Map (for database insert/update)
  Map<String, dynamic> toMap() {
    return {
      'firebase_uid': firebaseUid,
      'full_name': fullName,
      'email': email,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // Create User object from Map (from database query)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      firebaseUid: map['firebase_uid'] as String,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  // Copy with method (useful for updating specific fields)
  User copyWith({
    String? firebaseUid,
    String? fullName,
    String? email,
    String? createdAt,
    String? updatedAt,
  }) {
    return User(
      firebaseUid: firebaseUid ?? this.firebaseUid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // toString method (useful for debugging)
  @override
  String toString() {
    return 'User{firebaseUid: $firebaseUid, fullName: $fullName, email: $email, createdAt: $createdAt}';
  }
}





































































/*
class User {
  final int? id;
  final String fullName;
  final String email;
  final String password;
  final String? createdAt;
  final String? updatedAt;

  User({
    this.id,
    required this.fullName,
    required this.email,
    required this.password,
    this.createdAt,
    this.updatedAt,
  });

  // Convert User object to Map (for database insert/update)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'password': password,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // Create User object from Map (from database query)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  // Copy with method (useful for updating specific fields)
  User copyWith({
    int? id,
    String? fullName,
    String? email,
    String? password,
    String? createdAt,
    String? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // toString method (useful for debugging)
  @override
  String toString() {
    return 'User{id: $id, fullName: $fullName, email: $email, createdAt: $createdAt}';
  }
}*/

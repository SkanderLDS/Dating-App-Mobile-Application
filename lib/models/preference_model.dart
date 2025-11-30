class Preference {
  final int? id;
  final String firebaseUid;
  final String? gender;
  final String? birthday;
  final String? bio;
  final String? location;
  final String? profilePhotoPath;
  final String? interests;
  final String? createdAt;
  final String? updatedAt;

  Preference({
    this.id,
    required this.firebaseUid,
    this.gender,
    this.birthday,
    this.bio,
    this.location,
    this.profilePhotoPath,
    this.interests,
    this.createdAt,
    this.updatedAt,
  });

  // Convert Preference object to Map (for database insert/update)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firebase_uid': firebaseUid,
      'gender': gender,
      'birthday': birthday,
      'bio': bio,
      'location': location,
      'profile_photo_path': profilePhotoPath,
      'interests': interests,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // Create Preference object from Map (from database query)
  factory Preference.fromMap(Map<String, dynamic> map) {
    return Preference(
      id: map['id'] as int?,
      firebaseUid: map['firebase_uid'] as String,
      gender: map['gender'] as String?,
      birthday: map['birthday'] as String?,
      bio: map['bio'] as String?,
      location: map['location'] as String?,
      profilePhotoPath: map['profile_photo_path'] as String?,
      interests: map['interests'] as String?,
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  // Copy with method (useful for updating specific fields)
  Preference copyWith({
    int? id,
    String? firebaseUid,
    String? gender,
    String? birthday,
    String? bio,
    String? location,
    String? profilePhotoPath,
    String? interests,
    String? createdAt,
    String? updatedAt,
  }) {
    return Preference(
      id: id ?? this.id,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      gender: gender ?? this.gender,
      birthday: birthday ?? this.birthday,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
      interests: interests ?? this.interests,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // toString method (useful for debugging)
  @override
  String toString() {
    return 'Preference{id: $id, firebaseUid: $firebaseUid, gender: $gender, birthday: $birthday, location: $location, interests: $interests}';
  }

  // Helper method to get interests as a list
  List<String>? getInterestsList() {
    if (interests == null || interests!.isEmpty) return null;
    return interests!.split(',').map((e) => e.trim()).toList();
  }

  // Helper method to get age from birthday
  int? getAge() {
    if (birthday == null) return null;

    try {
      final birthDate = DateTime.parse(birthday!);
      final today = DateTime.now();
      int age = today.year - birthDate.year;

      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }

      return age;
    } catch (e) {
      return null;
    }
  }

  // Helper method to format birthday for display
  String? getFormattedBirthday() {
    if (birthday == null) return null;

    try {
      final birthDate = DateTime.parse(birthday!);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];

      return '${months[birthDate.month - 1]} ${birthDate.day}, ${birthDate.year}';
    } catch (e) {
      return birthday;
    }
  }
}






























































/*
class Preference {
  final int? id;
  final int userId;
  final String? gender;
  final String? birthday;
  final String? bio;
  final String? location;
  final String? profilePhotoPath;
  final String? interests;
  final String? createdAt;
  final String? updatedAt;

  Preference({
    this.id,
    required this.userId,
    this.gender,
    this.birthday,
    this.bio,
    this.location,
    this.profilePhotoPath,
    this.interests,
    this.createdAt,
    this.updatedAt,
  });

  // Convert Preference object to Map (for database insert/update)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'gender': gender,
      'birthday': birthday,
      'bio': bio,
      'location': location,
      'profile_photo_path': profilePhotoPath,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // Create Preference object from Map (from database query)
  factory Preference.fromMap(Map<String, dynamic> map) {
    return Preference(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      gender: map['gender'] as String?,
      birthday: map['birthday'] as String?,
      bio: map['bio'] as String?,
      location: map['location'] as String?,
      profilePhotoPath: map['profile_photo_path'] as String?,
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  // Copy with method (useful for updating specific fields)
  Preference copyWith({
    int? id,
    int? userId,
    String? gender,
    String? birthday,
    String? bio,
    String? location,
    String? profilePhotoPath,
    String? createdAt,
    String? updatedAt,
  }) {
    return Preference(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      gender: gender ?? this.gender,
      birthday: birthday ?? this.birthday,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // toString method (useful for debugging)
  @override
  String toString() {
    return 'Preference{id: $id, userId: $userId, gender: $gender, birthday: $birthday, location: $location}';
  }

  // Helper method to get age from birthday
  int? getAge() {
    if (birthday == null) return null;

    try {
      final birthDate = DateTime.parse(birthday!);
      final today = DateTime.now();
      int age = today.year - birthDate.year;

      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }

      return age;
    } catch (e) {
      return null;
    }
  }

  // Helper method to format birthday for display
  String? getFormattedBirthday() {
    if (birthday == null) return null;

    try {
      final birthDate = DateTime.parse(birthday!);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];

      return '${months[birthDate.month - 1]} ${birthDate.day}, ${birthDate.year}';
    } catch (e) {
      return birthday;
    }
  }
}*/

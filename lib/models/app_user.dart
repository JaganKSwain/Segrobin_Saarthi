import 'user_role.dart';

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final UserRole role;
  final String? district;
  final String? block; // Could represent Block or Municipality name
  final String? municipality; // Not strictly needed if we treat 'block' as the sub-unit, but keeping for clarity if needed

  AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.district,
    this.block,
    this.municipality,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'role': role.toShortString(),
      'district': district,
      'block': block,
      'municipality': municipality,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      role: UserRoleExtension.fromString(map['role'] ?? 'household'),
      district: map['district'],
      block: map['block'],
      municipality: map['municipality'],
    );
  }
}

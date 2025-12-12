enum UserRole {
  household,
  blockMunicipality,
  blockDepartment,
  districtDepartment,
  stateDepartment,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.household:
        return 'Household User';
      case UserRole.blockMunicipality:
        return 'Block Municipality Member';
      case UserRole.blockDepartment:
        return 'Block Department';
      case UserRole.districtDepartment:
        return 'District Department';
      case UserRole.stateDepartment:
        return 'State Department';
    }
  }

  // Helper to convert string from Firestore back to enum
  static UserRole fromString(String role) {
    return UserRole.values.firstWhere(
      (e) => e.toString().split('.').last == role,
      orElse: () => UserRole.household,
    );
  }

  // Helper to convert enum to string for Firestore
  String toShortString() {
    return toString().split('.').last;
  }
}

/// Roles supported by the college portal.
enum UserRole {
  teacher('Teacher'),
  student('Student'),
  parent('Parent');

  const UserRole(this.label);

  final String label;

  static UserRole? fromValue(Object? value) {
    for (final UserRole role in values) {
      if (role.name == value ||
          role.label.toLowerCase() == value.toString().toLowerCase()) {
        return role;
      }
    }
    return null;
  }
}

/// The authenticated user returned by the authentication boundary.
class UserModel {
  const UserModel({required this.id, required this.email, required this.role});

  final String id;
  final String email;
  final UserRole role;

  String get displayName {
    final String localPart = email.split('@').first.trim();
    if (localPart.isEmpty) {
      return role.label;
    }

    return localPart
        .split(RegExp(r'[._-]+'))
        .where((String part) => part.isNotEmpty)
        .map(
          (String part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}

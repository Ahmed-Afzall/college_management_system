import '../models/user_model.dart';

/// Temporary authentication boundary used while Firebase Auth is disabled for
/// local development.
class AuthenticationService {
  const AuthenticationService();

  Future<UserModel> signIn({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    const String temporaryPassword = 'password123';
    const Map<UserRole, String> temporaryEmails = <UserRole, String>{
      UserRole.teacher: 'teacher@college.com',
      UserRole.student: 'student@college.com',
      UserRole.parent: 'parent@college.com',
    };

    if (temporaryEmails[role] != normalizedEmail ||
        password != temporaryPassword) {
      throw const AuthenticationException(
        'The email, password, or selected role is incorrect.',
      );
    }

    return UserModel(
      id: '${role.name}_temporary',
      email: normalizedEmail,
      role: role,
    );
  }

  Future<void> signOut() async {}
}

class AuthenticationException implements Exception {
  const AuthenticationException(this.message);

  final String message;

  @override
  String toString() => message;
}

// Future Firebase activation point: replace AuthenticationService with an
// isolated implementation that calls FirebaseAuth and reads the user's role
// from Firestore. The view and view model contracts do not need to change.

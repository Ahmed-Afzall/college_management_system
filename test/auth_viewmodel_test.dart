import 'package:flutter_test/flutter_test.dart';

import 'package:college_management_system/models/user_model.dart';
import 'package:college_management_system/services/auth_service.dart';
import 'package:college_management_system/viewmodels/auth_viewmodel.dart';

void main() {
  test('temporary authentication returns the selected role user', () async {
    const AuthenticationService service = AuthenticationService();
    const Map<UserRole, String> emails = <UserRole, String>{
      UserRole.teacher: 'teacher@college.com',
      UserRole.student: 'student@college.com',
      UserRole.parent: 'parent@college.com',
    };

    for (final MapEntry<UserRole, String> entry in emails.entries) {
      final UserModel user = await service.signIn(
        email: entry.value,
        password: 'password123',
        role: entry.key,
      );
      expect(user.role, entry.key);
      expect(user.email, entry.value);
    }
  });

  test(
    'temporary authentication rejects credentials for another role',
    () async {
      expect(
        () => const AuthenticationService().signIn(
          email: 'teacher@college.com',
          password: 'password123',
          role: UserRole.student,
        ),
        throwsA(isA<AuthenticationException>()),
      );
    },
  );

  test(
    'authentication view model returns a user for valid credentials',
    () async {
      final AuthenticationViewModel viewModel = AuthenticationViewModel(
        authenticationService: _ImmediateAuthenticationService(),
      );
      viewModel.selectRole(UserRole.teacher);

      final UserModel? user = await viewModel.signIn(
        email: 'teacher@college.edu',
        password: 'secure1',
      );

      expect(user, isNotNull);
      expect(user!.role, UserRole.teacher);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
    },
  );

  test('authentication view model exposes service failures safely', () async {
    final AuthenticationViewModel viewModel = AuthenticationViewModel(
      authenticationService: _FailingAuthenticationService(),
    );

    final UserModel? user = await viewModel.signIn(
      email: 'student@college.edu',
      password: 'secure1',
    );

    expect(user, isNull);
    expect(viewModel.errorMessage, 'Credentials could not be verified.');
    expect(viewModel.isLoading, isFalse);
  });
}

class _ImmediateAuthenticationService extends AuthenticationService {
  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
    required UserRole role,
  }) {
    return Future<UserModel>.value(
      UserModel(id: 'demo', email: email, role: role),
    );
  }
}

class _FailingAuthenticationService extends AuthenticationService {
  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
    required UserRole role,
  }) {
    return Future<UserModel>.error(
      const AuthenticationException('Credentials could not be verified.'),
    );
  }
}

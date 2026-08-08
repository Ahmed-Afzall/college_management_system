import 'package:flutter/foundation.dart';

  import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthenticationViewModel extends ChangeNotifier {
  AuthenticationViewModel({AuthenticationService? authenticationService})
    : _authenticationService =
          authenticationService ?? const AuthenticationService();

  final AuthenticationService _authenticationService;

  bool _isLoading = false;
  String? _errorMessage;
  UserRole _selectedRole = UserRole.student;
  UserModel? _currentUser;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserRole get selectedRole => _selectedRole;
  UserModel? get currentUser => _currentUser;

  void selectRole(UserRole? role) {
    if (role == null || role == _selectedRole) {
      return;
    }

    _selectedRole = role;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }

    _errorMessage = null;
    notifyListeners();
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    if (_isLoading) {
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final UserModel user = await _authenticationService.signIn(
        email: email,
        password: password,
        role: _selectedRole,
      );
      _currentUser = user;
      return user;
    } on AuthenticationException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Unable to sign in right now. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return null;
  }

  Future<void> signOut() async {
    await _authenticationService.signOut();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }
}

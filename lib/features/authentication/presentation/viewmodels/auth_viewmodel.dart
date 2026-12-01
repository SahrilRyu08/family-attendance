
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/auth_user.dart';
import '../../data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;

  AuthUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _currentUser != null;

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.login(
        email: email,
        password: password,
      );

      // Verify the token using GET /auth/me.
      _currentUser = await _repository.getCurrentUser();

      _isLoading = false;
      notifyListeners();

      return true;
    } on ApiException catch (error) {
      _repository.logout();
      _currentUser = null;
      _errorMessage = error.message;
    } catch (error) {
      _repository.logout();
      _currentUser = null;
      _errorMessage = 'An unexpected error occurred';
      debugPrint('Login error: $error');
    }

    _isLoading = false;
    notifyListeners();

    return false;
  }

  void logout() {
    _repository.logout();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}


import '../../../../core/network/api_client.dart';
import '../models/auth_response.dart';
import '../models/auth_user.dart';

class AuthRepository {
  AuthRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _apiClient.post(
      '/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );

    final response = AuthResponse.fromJson(
      Map<String, dynamic>.from(data),
    );

    _apiClient.setAccessToken(response.accessToken);

    return response;
  }

  Future<AuthUser> getCurrentUser() async {
    final data = await _apiClient.get('/auth/me');

    return AuthUser.fromJson(
      Map<String, dynamic>.from(data),
    );
  }

  void logout() {
    _apiClient.setAccessToken(null);
  }
}

class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.example.com/v1';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh-token';

  // User endpoints
  static const String userProfile = '/user/profile';
  static const String updateProfile = '/user/update-profile';

  // Home / Feed endpoints
  static const String homeFeed = '/home/feed';
  static const String matches = '/matches';
}

class AppConfig {
  // static const String baseUrl = 'http://192.168.1.95:3200/api';
  // static const String baseServerUrl = 'http://192.168.1.95:3200';

  static const String baseUrl = 'https://api.vestilo.pacosotelo.com/api';
  static const String baseServerUrl = 'https://api.vestilo.pacosotelo.com';

  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String profileEndpoint = '/auth/profile';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 10);

  // Storage keys
  static const String tokenKey = 'token';
  static const String userNameKey = 'userName';
  static const String emailKey = 'email';
  static const String phoneKey = 'phone';
  static const String userIdKey = 'userId';
  static const String rolesKey = 'roles';
  static const String currentRoleKey = 'currentRole';
}

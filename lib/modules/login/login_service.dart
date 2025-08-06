import 'package:vestilo_app/config/app_config.dart';
import 'package:vestilo_app/models/user.dart';
import 'package:vestilo_app/services/storage_service.dart';

class AuthService {
  static Future<bool> isSignedIn() async {
    final String? userId = StorageService.getString(AppConfig.userIdKey);
    final String? userToken = StorageService.getString(AppConfig.tokenKey);
    return userId != null && userToken != null;
  }

  static Future<User?> getUserData() async {
    return null;
  }

  static Future<void> signIn(String email, String password) async {
    // Implement sign-in logic here
  }
}

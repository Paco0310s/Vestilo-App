import 'package:vestilo_app/config/app_config.dart';
import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/models/http_failure.dart';
import 'package:vestilo_app/models/user.dart';
import 'package:vestilo_app/services/dio_service.dart';
import 'package:vestilo_app/services/storage_service.dart';

class AuthService {
  static Future<bool> isSignedIn() async {
    final String? userId = StorageService.getString(AppConfig.userIdKey);
    final String? userToken = StorageService.getString(AppConfig.tokenKey);
    return userId != null && userToken != null;
  }

  static Future<Either<HttpFailure, User>> getUserData() async {
    return await DioService.get<User>(AppConfig.profileEndpoint, (json) => User.fromJson(json));
  }

  static Future<Either<HttpFailure, User>> login(String emailOrPhone, String password) async {
    final Map<String, dynamic> data = {'emailOrPhone': emailOrPhone, 'password': password};
    return await DioService.post(AppConfig.loginEndpoint, data, (json) => User.fromJson(json));
  }
}

import 'package:injectable/injectable.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:http/http.dart' as http;

@module
abstract class ThirdPartyPackagesModule {

  // 🔹 Internet Connection Checker
  @lazySingleton
  InternetConnectionChecker get connectionChecker =>
      InternetConnectionChecker();

  // 🔹 HTTP Client
  @lazySingleton
  http.Client get client => http.Client();
}

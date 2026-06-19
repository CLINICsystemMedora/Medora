abstract class EndPoints {
  static String baseUrl = "https://clinic4.runasp.net";
  static String login = "$baseUrl/api/User/login";
  static String register = "$baseUrl/api/User/Register";
  static String forgotpassword = "$baseUrl/api/User/forgot-password";
  static String resetpassword = "$baseUrl/api/User/reset-password";
  static String verifyotp = "$baseUrl/api/User/verify-otp";
  static String signin_google =  "$baseUrl/api/OAuth/signin-google";
  static String doctor ="$baseUrl/api/Doctor/All";
  static String CategoryName="$baseUrl/api/Doctor/by-CategoryName/";
  static String getProfile="$baseUrl/api/User/profile";
  static String  updateProfile="$baseUrl/api/User/edit-profile";
}
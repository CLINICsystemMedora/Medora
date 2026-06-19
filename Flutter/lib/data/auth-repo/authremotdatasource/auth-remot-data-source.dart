import 'dart:io';
import '../../../model/profile_model.dart';

abstract class AuthRemotDataSource {
  Future<String> login(String email, String password);
  Future<void> register({
    required String username,
    required String email,
    required String password,
    required String nickname,
    required String phone,
    required String gender,
    required String dateOfBirth,
    required String confirmPassword,
    File? photo, // ✅
  });
  Future<String> signInWithGoogle();

  Future<void> forgotPassword(String email);
  Future<String?> getToken(); // ✅ NEW



  Future<void> verifyResetCode(String email, String otp);

  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
    required String otp
  });
  Future<ProfileModel> getProfile();
  Future<void> updateProfile({
    required String username,
    required String name,
    required String nickname,
    required String phone,
    required String gender,
    required String dateOfBirth,
    required String email,
    File? photo,
  });
}

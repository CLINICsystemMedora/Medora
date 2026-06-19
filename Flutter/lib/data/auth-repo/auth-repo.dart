import 'dart:io';
import '../../model/profile_model.dart';

abstract class AuthRepo {
  Future<void> login(String email, String password);

  Future<void> register({
    required String email,
    required String password,
    required String username,
    required String nickname,
    required String phone,
    required String gender,
    required String dateOfBirth,
    required String confirmPassword,
    File? photo, // ✅ new
  });
  Future<bool> hasValidToken();
  Future<void> logout();
  Future<String?> getToken(); // ✅ NEW

  Future<void> signInWithGoogle();

  // Step 1: send email to get reset code
  Future<void> forgotPassword(String email);

  // Step 2: verify OTP code
  Future<void> verifyResetCode(String email, String otp);

  // Step 3: reset password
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

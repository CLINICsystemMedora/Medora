import 'dart:io';
import 'package:injectable/injectable.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import '../../constant/constants.dart';
import '../../constant/sherd-perfrance/sherd-prefrance.dart';
import '../../model/profile_model.dart';
import 'auth-repo.dart';
import 'authremotdatasource/auth-remot-data-source.dart';

@Injectable(as: AuthRepo)
class AuthRepoImpl extends AuthRepo {
  final InternetConnectionChecker internetConnectionChecker;
  final AuthRemotDataSource authRemotDataSource;
  final SharedPreference sharedPreference;


  AuthRepoImpl(this.internetConnectionChecker, this.authRemotDataSource, this.sharedPreference);

  @override
  Future<void> login(String email, String password) async {
    if (await internetConnectionChecker.hasConnection) {
      final token = await authRemotDataSource.login(email, password);
      await sharedPreference.saveToken(token);
    } else {
      throw "No Internet Connection";
    }
  }
  @override
  Future<void> updateProfile({
    required String username,
    required String name,
    required String nickname,
    required String phone,
    required String gender,
    required String dateOfBirth,
    required String email,
    File? photo,
  }) async {
    if (await internetConnectionChecker.hasConnection) {
      await authRemotDataSource.updateProfile(
        name: name,
        nickname: nickname,
        phone: phone,
        gender: gender,
        dateOfBirth: dateOfBirth,
        email: email, username: username,
      );
    } else {
      throw Constants.internetErrorMessage;
    }
  }
  @override
  Future<String?> getToken() async {
    return await authRemotDataSource.getToken();
  }



  @override
  Future<void> register({
    required String email,
    required String password,
    required String username,
    required String nickname,
    required String phone,
    required String gender,
    required String dateOfBirth,
    required String confirmPassword,
    File? photo,
  }) async {
    if (await internetConnectionChecker.hasConnection) {
      await authRemotDataSource.register(
        username: username,
        email: email,
        password: password,
        nickname: nickname,
        phone: phone,
        gender: gender,
        dateOfBirth: dateOfBirth,
        confirmPassword: confirmPassword,
        photo: photo,
      );
    } else {
      throw Constants.internetErrorMessage;
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    if (await internetConnectionChecker.hasConnection) {
      await authRemotDataSource.forgotPassword(email);
    } else {
      throw Constants.internetErrorMessage;
    }
  }

  @override
  Future<void> verifyResetCode(String email, String otp) async {
    if (await internetConnectionChecker.hasConnection) {
      await authRemotDataSource.verifyResetCode(email, otp);
    } else {
      throw Constants.internetErrorMessage;
    }
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
    required String otp,
  }) async {
    if (await internetConnectionChecker.hasConnection) {
      await authRemotDataSource.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
    } else {
      throw Constants.internetErrorMessage;
    }
  }



  @override
  Future<bool> hasValidToken() async {
    final token = await sharedPreference.getToken();
    return token != null && token.isNotEmpty;
  }
  @override
  Future<void> logout() async {
    await sharedPreference.saveToken('');
  }
  @override
  Future<ProfileModel> getProfile() async {
    if (await internetConnectionChecker.hasConnection) {
      return await authRemotDataSource.getProfile();
    } else {
      throw Constants.internetErrorMessage;
    }
  }
  @override
  Future<void> signInWithGoogle() async {
    if (await internetConnectionChecker.hasConnection) {
      final token = await authRemotDataSource.signInWithGoogle();
      await sharedPreference.saveToken(token);
    } else {
      throw "No Internet Connection";
    }
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:appointment2/model/auth-response.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart';
import 'package:injectable/injectable.dart';

import '../../../constant/constants.dart';
import '../../../constant/end_points.dart';
import '../../../constant/sherd-perfrance/sherd-prefrance.dart';
import '../../../model/profile_model.dart';
import 'auth-remot-data-source.dart';

@Injectable(as: AuthRemotDataSource)
class AuthRemotDataSourceImpl extends AuthRemotDataSource {
  final SharedPreference sherdPrefrance;

  AuthRemotDataSourceImpl(this.sherdPrefrance);

  @override
  Future<String> login(String email, String password) async {
    try {
      Uri uri = Uri.parse(EndPoints.login);

      final response = await post(
        uri,
        body: jsonEncode({
          "email": email.trim(),
          "password": password.trim(),
        }),
        headers: {"Content-Type": "application/json"},
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final token = decoded["token"];

        if (token == null || token.toString().isEmpty) {
          throw "Invalid server response";
        }

        await sherdPrefrance.saveToken(token);
        return token;
      } else {
        throw decoded["message"] ??
            decoded["statusMsg"] ??
            Constants.defaultErrorMessage;
      }
    } on SocketException {
      throw "No Internet Connection";
    } on FormatException {
      throw "Invalid server response format";
    } catch (e) {
      throw e.toString();
    }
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
    Uri uri = Uri.parse(EndPoints.register);

    var request = MultipartRequest("POST", uri);

    request.headers.addAll({
      "Accept": "application/json",
    });

    request.fields.addAll({
      "Name":            username.trim(),
      "UserName":        username.trim(),
      "Email":           email.trim(),
      "Phone":           phone.trim(),
      "Password":        password.trim(),
      "ConfirmPassword": confirmPassword.trim(),
      "Nickname":        nickname.trim(),
      "DateOfBirth":     dateOfBirth.trim(),
      "Gender":          gender.toLowerCase().trim(),
    });

    if (photo != null) {
      request.files.add(
        await MultipartFile.fromPath("Photo", photo.path),
      );
    }

    var streamedResponse = await request.send();
    var response = await Response.fromStream(streamedResponse);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return;

      final decoded = jsonDecode(response.body);
      AuthResponse registerResponse = AuthResponse.fromJson(decoded);

      if (registerResponse.token != null) {
        await sherdPrefrance.saveToken(registerResponse.token!);
        return;
      } else {
        throw registerResponse.message ??
            registerResponse.statusMsg ??
            "Registration failed";
      }
    } else {
      throw response.body.isNotEmpty
          ? response.body
          : "Registration failed with status ${response.statusCode}";
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    Uri uri = Uri.parse(EndPoints.forgotpassword);

    Response response = await post(
      uri,
      body: jsonEncode({"email": email}),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    } else {
      throw response.body.isNotEmpty
          ? response.body
          : Constants.defaultErrorMessage;
    }
  }

  @override
  Future<void> verifyResetCode(String email, String otp) async {
    Uri uri = Uri.parse(EndPoints.verifyotp);

    Response response = await post(
      uri,
      body: jsonEncode({"email": email, "code": otp}),
      headers: {"Content-Type": "application/json"},
    );

    final json = jsonDecode(response.body);
    AuthResponse authResponse = AuthResponse.fromJson(json);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    } else {
      throw authResponse.message ??
          authResponse.statusMsg ??
          Constants.defaultErrorMessage;
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
    required String otp,
  }) async {
    Uri uri = Uri.parse(EndPoints.resetpassword);

    Response response = await post(
      uri,
      body: jsonEncode({
        "code":            otp,
        "confirmPassword": confirmPassword,
        "email":           email,
        "newPassword":     newPassword,
      }),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    } else {
      throw response.body.isNotEmpty
          ? response.body
          : Constants.defaultErrorMessage;
    }
  }

  @override
  Future<ProfileModel> getProfile() async {
    final token = await sherdPrefrance.getToken();

    if (token == null || token.isEmpty) throw "Unauthorized";

    Uri uri = Uri.parse(EndPoints.getProfile);

    Response response = await get(
      uri,
      headers: {
        "Content-Type":  "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body);
      return ProfileModel.fromJson(json);
    } else {
      throw response.body.isNotEmpty
          ? response.body
          : Constants.defaultErrorMessage;
    }
  }

  // ── updateProfile — fixed: no http. prefix, uses class-level sherdPrefrance ─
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
    final token = await sherdPrefrance.getToken();   // ← uses injected field

    if (token == null || token.isEmpty) throw "Unauthorized";

    final uri = Uri.parse(EndPoints.updateProfile);

    // MultipartRequest so the Photo file can be sent alongside text fields
    final request = MultipartRequest('PUT', uri);    // ← no http. prefix

    request.headers['Authorization'] = 'Bearer $token';

    // Field names match the API exactly (PascalCase, per Postman screenshot)
    request.fields['UserName']    = username;
    request.fields['Name']        = name;
    request.fields['Nickname']    = nickname;
    request.fields['PhoneNumber'] = phone;
    request.fields['Gender']      = gender;
    request.fields['DateOfBirth'] = dateOfBirth;
    request.fields['Email']       = email;

    if (photo != null) {
      request.files.add(
        await MultipartFile.fromPath('Photo', photo.path), // ← no http. prefix
      );
    }

    final streamedResponse = await request.send();
    final response = await Response.fromStream(streamedResponse); // ← no http.

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw response.body.isNotEmpty
          ? response.body
          : Constants.defaultErrorMessage;
    }
  }

  @override
  Future<String?> getToken() async {
    return await sherdPrefrance.getToken();
  }

  @override
  Future<String> signInWithGoogle() async {
    try {
      await GoogleSignIn().signOut();

      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email'],
        serverClientId:
        '560424214008-1vndrsfs8m2au765uavuob73aucvf4li.apps.googleusercontent.com',
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) throw "Google sign in cancelled";

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken:     googleAuth.idToken,
      );

      final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

      final user = userCredential.user;

      if (user == null) throw "Google login failed";

      final idToken = await user.getIdToken();

      if (idToken == null) throw "Failed to get token";

      return idToken;
    } catch (e) {
      rethrow;
    }
  }
}
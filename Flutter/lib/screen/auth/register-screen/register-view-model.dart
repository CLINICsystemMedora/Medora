import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import '../../../data/auth-repo/auth-repo.dart';

@injectable
class RegisterFillViewModel extends Cubit<RegisterState> {
  final AuthRepo authRepo;

  RegisterFillViewModel(this.authRepo) : super(RegisterInitial());

  final ImagePicker _imagePicker = ImagePicker();

  // Controllers
  final fullNameController    = TextEditingController();
  final emailController       = TextEditingController();
  final passController        = TextEditingController();
  final confirmPassController = TextEditingController();
  final nicknameController    = TextEditingController();
  final phoneController       = TextEditingController();
  final dobController         = TextEditingController();

  String? gender;
  File?   profileImage;

  String? savedName;
  String? savedEmail;
  String? savedPassword;

  bool get isLoading => state is FillProfileLoading;

  // ── Image picker ────────────────────────────────────────────────────────────
  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: source, maxWidth: 600, maxHeight: 600, imageQuality: 75,
      );
      if (picked != null) {
        profileImage = File(picked.path);
        emit(ProfileImageUpdated());
      }
    } catch (_) {
      emit(RegisterFailure("Failed to pick image"));
    }
  }

  // ── Step 1: save basic info ─────────────────────────────────────────────────
  void saveBasicInfo() {
    if (fullNameController.text.isEmpty ||
        emailController.text.isEmpty    ||
        passController.text.isEmpty     ||
        confirmPassController.text.isEmpty) {
      emit(RegisterFailure("Please fill all fields"));
      return;
    }
    if (passController.text != confirmPassController.text) {
      emit(RegisterFailure("Passwords do not match"));
      return;
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
        .hasMatch(emailController.text)) {
      emit(RegisterFailure("Please enter a valid email"));
      return;
    }
    if (passController.text.length < 6) {
      emit(RegisterFailure("Password must be at least 6 characters"));
      return;
    }

    savedName     = fullNameController.text;
    savedEmail    = emailController.text;
    savedPassword = passController.text;

    emit(RegisterSuccess());
  }

  // ── Step 2: register user ───────────────────────────────────────────────────
  Future<void> registerUser() async {
    if (nicknameController.text.isEmpty ||
        dobController.text.isEmpty      ||
        gender == null) {
      emit(FillProfileFailure("Please complete all fields"));
      return;
    }

    emit(FillProfileLoading());

    try {
      await authRepo.register(
        email:           emailController.text,
        password:        passController.text,
        confirmPassword: confirmPassController.text,
        username:        fullNameController.text,
        nickname:        nicknameController.text,
        phone:           phoneController.text,
        gender:          gender!,
        dateOfBirth:     dobController.text,
        photo:           profileImage,
      );

      emit(FillProfileSuccess());
    } catch (e) {
      // Parse API validation errors into a clean message
      emit(FillProfileFailure(_parseError(e.toString())));
    }
  }

  // ── Error parser ────────────────────────────────────────────────────────────
  /// Turns raw JSON error strings like
  /// {"type":"...","title":"One or more validation errors occurred.",
  ///  "status":400,"errors":{"Password":["Password must contain at least one number"]}}
  /// into a human-readable message.
  String _parseError(String raw) {
    try {
      // Find the first '{' in case the string has a prefix
      final start = raw.indexOf('{');
      if (start == -1) return raw;

      final json = jsonDecode(raw.substring(start)) as Map<String, dynamic>;

      // 1. errors object  {"Field": ["msg1","msg2"]}
      if (json.containsKey('errors')) {
        final errors = json['errors'] as Map<String, dynamic>;
        final messages = <String>[];
        errors.forEach((field, value) {
          if (value is List) {
            for (final msg in value) {
              messages.add(msg.toString());
            }
          }
        });
        if (messages.isNotEmpty) return messages.join('\n');
      }

      // 2. message / title fallback
      if (json.containsKey('message')) return json['message'].toString();
      if (json.containsKey('title'))   return json['title'].toString();

      return raw;
    } catch (_) {
      return raw;
    }
  }

  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return "Phone required";
    if (value.length < 10) return "Invalid phone";
    return null;
  }

  @override
  Future<void> close() {
    fullNameController.dispose();
    emailController.dispose();
    passController.dispose();
    confirmPassController.dispose();
    nicknameController.dispose();
    phoneController.dispose();
    dobController.dispose();
    return super.close();
  }
}

// ── States ───────────────────────────────────────────────────────────────────
abstract class RegisterState {}
class RegisterInitial      extends RegisterState {}
class RegisterSuccess      extends RegisterState {}
class RegisterFailure      extends RegisterState {
  final String message;
  RegisterFailure(this.message);
}
class FillProfileLoading   extends RegisterState {}
class FillProfileSuccess   extends RegisterState {}
class FillProfileFailure   extends RegisterState {
  final String message;
  FillProfileFailure(this.message);
}
class ProfileImageUpdated  extends RegisterState {}
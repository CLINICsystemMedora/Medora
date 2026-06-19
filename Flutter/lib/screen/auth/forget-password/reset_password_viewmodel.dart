// lib/screen/auth/forget-password/reset_password_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../constant/base/base-state/base-state.dart';
import '../../../constant/base/enums/base-screen-state.dart';
import '../../../data/auth-repo/auth-repo.dart';

@injectable
class ResetPasswordViewModel extends Cubit<BaseState> {
  final AuthRepo authRepo;
  ResetPasswordViewModel(this.authRepo) : super(BaseState());

  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String email = "";
  String otp = "";   // ← اضفنا الـ OTP هنا

  TextEditingController passController = TextEditingController();
  TextEditingController confirmController = TextEditingController();

  Future<void> resetPassword() async {
    if (!formKey.currentState!.validate()) return;

    try {
      emit(BaseState(state: BaseScreenState.loading));

      await authRepo.resetPassword(
        email: email,
        otp: otp,
        newPassword: passController.text,
        confirmPassword: confirmController.text,
      );

      emit(BaseState(state: BaseScreenState.success));
    } catch (e, stack) {
      print("❌ ERROR => $e");
      print(stack);
      emit(BaseState(
        state: BaseScreenState.failuer,
        errormassege: e.toString(),
      ));
    }
  }

  @override
  Future<void> close() {
    passController.dispose();
    confirmController.dispose();
    return super.close();
  }
}

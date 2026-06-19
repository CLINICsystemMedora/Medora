import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../constant/base/base-state/base-state.dart';
import '../../../constant/base/enums/base-screen-state.dart';
import '../../../data/auth-repo/auth-repo.dart';
import '../../../data/notification_service/fcm-token.dart';

@injectable
class LoginViewModel extends Cubit<BaseState> {
  final AuthRepo authRepo;

  LoginViewModel(this.authRepo) : super(BaseState());

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  /// Normal Login
  void login() async {
    if (!formKey.currentState!.validate()) return;

    emit(BaseState(state: BaseScreenState.loading));

    try {
      await authRepo.login(
        emailController.text,
        passwordController.text,
      );

      // ── Send FCM token to backend so it can push notifications ────────────
      await FcmTokenService().sendTokenToBackend();
      // ─────────────────────────────────────────────────────────────────────

      emit(BaseState(state: BaseScreenState.success));
    } catch (e) {
      emit(BaseState(
        state: BaseScreenState.failuer,
        errormassege: e.toString().replaceAll("Exception:", ""),
      ));
    }
  }

  /// Google Login


  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
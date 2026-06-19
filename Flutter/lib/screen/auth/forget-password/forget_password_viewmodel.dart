// lib/screen/auth/forget-password/forget_password_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../constant/base/base-state/base-state.dart';
import '../../../constant/base/enums/base-screen-state.dart';
import '../../../data/auth-repo/auth-repo.dart';

@injectable
class ForgetPasswordViewModel extends Cubit<BaseState> {
  final AuthRepo authRepo;
  ForgetPasswordViewModel(this.authRepo) : super(BaseState());

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();

  Future<void> sendCode() async {
    if (!formKey.currentState!.validate()) return;
    try {
      emit(BaseState(state: BaseScreenState.loading));
      await authRepo.forgotPassword(emailController.text.trim());
      emit(BaseState(state: BaseScreenState.success));
    } catch (e) {
      emit(BaseState(state: BaseScreenState.failuer, errormassege: e.toString()));
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    return super.close();
  }
}
